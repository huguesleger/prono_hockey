import html
import json
import re
from datetime import UTC, datetime
from typing import Any
from zoneinfo import ZoneInfo

from prono.features.situation import own_goalie_pulled, strength
from prono.ingest.nhl_models import (
    BoxScore,
    GameInfo,
    GoalEvent,
    GoalieLine,
    PlayByPlay,
    Player,
    ShotEvent,
    ShotKind,
    Side,
    Situation,
    SkaterLine,
    Strength,
    Team,
)

Json = dict[str, Any]

PARIS = ZoneInfo("Europe/Paris")
PERIOD_SECONDS = 1200
REGULATION_SECONDS = 3 * PERIOD_SECONDS
OUTCOME_PERIOD = {"S": "REG", "PRL": "OT", "TAB": "SO"}
STATE = {"T": "OFF", "E": "LIVE"}
GOALIE = "GB"
SURNOMBRE_STRENGTH = {"SUP1": Strength.PP, "SUP2": Strength.PP, "INF1": Strength.SH, "INF2": Strength.SH}
PHASE_GAME_TYPE = {"C": 2, "T": 3}
DATA_ATTRIBUTE = re.compile(r':data="(\{&quot;[^"]+)"')


class MagnusParseError(ValueError):
    pass


def magnus_season(competition_season: int) -> int:
    return (competition_season - 1) * 10000 + competition_season


def game_type(phase: Json) -> int:
    label = (phase.get("libelle") or "").lower()
    return 5 if "maintien" in label else PHASE_GAME_TYPE.get(phase.get("type_phase") or "C", 2)


def _team(raw: Json) -> Team:
    structure = raw.get("structure") or {}
    return Team(
        id=structure.get("id", raw["id"]),
        abbrev=raw.get("abreviation") or raw.get("libelle_court") or "",
        name=raw.get("libelle_complet") or raw.get("libelle_court") or "",
        logo_url=raw.get("logo"),
    )


def _scores(raw: Json) -> dict[int, int]:
    return {s["equipe_id"]: s["score"] for s in raw.get("score") or raw.get("scores") or []}


def parse_listing_game(raw: Json) -> GameInfo:
    scores = _scores(raw)
    finished = raw.get("etat") == "T"
    return GameInfo(
        id=raw["id"],
        season=magnus_season(raw["competition"]["saison"]),
        game_type=game_type(raw["phase"]),
        start_time_utc=datetime.strptime(raw["date_rencontre"], "%Y-%m-%d %H:%M").replace(tzinfo=PARIS).astimezone(UTC),
        home=_team(raw["receveur"]),
        away=_team(raw["visiteur"]),
        neutral_site=False,
        state=STATE.get(raw.get("etat") or "", "FUT"),
        home_score=scores.get(raw["receveur"]["id"]) if finished else None,
        away_score=scores.get(raw["visiteur"]["id"]) if finished else None,
        last_period_type=OUTCOME_PERIOD.get(raw.get("victoire_par") or "") if finished else None,
    )


def parse_listing(raw: Json) -> list[tuple[GameInfo, dict[int, int]]]:
    return [
        (
            parse_listing_game(game),
            {
                game["receveur"]["id"]: _team(game["receveur"]).id,
                game["visiteur"]["id"]: _team(game["visiteur"]).id,
            },
        )
        for game in (raw.get("data") or {}).get("data", [])
    ]


def extract_detail(page: str) -> Json:
    match = DATA_ATTRIBUTE.search(page)
    if match is None:
        raise MagnusParseError("données du match introuvables dans la page")
    return json.loads(html.unescape(match.group(1)))


def _period(seconds: int) -> tuple[int, str, int]:
    period = min(seconds // PERIOD_SECONDS, 3) + 1 if seconds < REGULATION_SECONDS else 4
    period_type = "REG" if period <= 3 else "OT"
    start = (period - 1) * PERIOD_SECONDS
    return period, period_type, seconds - start


EVENT_KINDS = {"BUT": 1, "TIR": 2}


def _event_number(event_id: str) -> int:
    text = str(event_id)
    digits = re.sub(r"\D", "", text)
    kind = EVENT_KINDS.get(re.sub(r"\d", "", text), 9)
    return int(digits or 0) * 10 + kind


class _Context:
    def __init__(self, detail: Json, game: GameInfo, team_of: dict[int, int]) -> None:
        self.game = game
        self.team_of = team_of
        self.home_team = game.home.id
        self.goalie_participants = {
            p["participant_id"] for p in detail.get("joueurs", []) if (p.get("position") or {}).get("code") == GOALIE
        }

    def team(self, equipe_id: int | None) -> int | None:
        return self.team_of.get(equipe_id) if equipe_id is not None else None

    def side(self, team_id: int) -> Side:
        return Side.HOME if team_id == self.home_team else Side.AWAY

    def situation(self, event: Json, side: Side) -> Situation | None:
        plus = event.get("joueurs_plus_ids") or []
        minus = event.get("joueurs_moins_ids") or []
        if not plus or not minus:
            return None
        own_goalie = any(p in self.goalie_participants for p in plus)
        opp_goalie = any(p in self.goalie_participants for p in minus)
        own_skaters = len(plus) - int(own_goalie)
        opp_skaters = len(minus) - int(opp_goalie)
        return (
            Situation(
                away_goalie=opp_goalie,
                away_skaters=opp_skaters,
                home_skaters=own_skaters,
                home_goalie=own_goalie,
            )
            if side is Side.HOME
            else Situation(
                away_goalie=own_goalie,
                away_skaters=own_skaters,
                home_skaters=opp_skaters,
                home_goalie=opp_goalie,
            )
        )


def _person(raw: Json | None) -> int | None:
    return None if not raw else (raw.get("personne") or {}).get("id", raw.get("id"))


def _goal(event: Json, ctx: _Context) -> GoalEvent | None:
    team = ctx.team((event.get("equipe") or {}).get("id"))
    if team is None:
        return None
    side = ctx.side(team)
    situation = ctx.situation(event, side)
    period, period_type, seconds = _period(int(event.get("temps") or 0))
    code = (event.get("surnombre") or {}).get("code")
    assists = [_person(a) for a in event.get("assistants") or []]
    return GoalEvent(
        event_id=_event_number(event["id"]),
        period=period,
        period_type=period_type,
        seconds_in_period=seconds,
        side=side,
        team_id=team,
        scorer_id=_person(event.get("buteur")),
        assist1_id=assists[0] if assists else None,
        assist2_id=assists[1] if len(assists) > 1 else None,
        shot_type=None,
        situation=situation,
        strength=SURNOMBRE_STRENGTH.get(code, strength(situation, side) if situation else Strength.EV),
        empty_net=event.get("gardien") is None,
        extra_attacker=own_goalie_pulled(situation, side),
        home_score_after=None,
        away_score_after=None,
    )


def _shot(event: Json, ctx: _Context, kind: ShotKind) -> ShotEvent | None:
    team = ctx.team((event.get("equipe") or {}).get("id"))
    if team is None:
        return None
    side = ctx.side(team)
    period, period_type, seconds = _period(int(event.get("temps") or 0))
    shooter = event.get("tireur") or event.get("buteur")
    return ShotEvent(
        event_id=_event_number(event["id"]),
        period=period,
        period_type=period_type,
        seconds_in_period=seconds,
        kind=kind,
        side=side,
        team_id=team,
        shooter_id=_person(shooter),
        goalie_id=_person(event.get("gardien")),
        x=None,
        y=None,
        zone=None,
        shot_type=None,
        situation=None,
        strength=Strength.EV,
        empty_net=event.get("gardien") is None,
        extra_attacker=False,
    )


def _players(detail: Json, ctx: _Context) -> tuple[Player, ...]:
    seen: dict[int, Player] = {}
    for p in detail.get("joueurs", []):
        person = _person(p)
        team = ctx.team(p.get("equipe_id"))
        if person is None or team is None:
            continue
        last, _, first = (p.get("nom_complet") or "").partition(" ")
        seen[person] = Player(
            id=person,
            team_id=team,
            first_name=first,
            last_name=last,
            position=(p.get("position") or {}).get("code", ""),
        )
    return tuple(seen.values())


def parse_detail(detail: Json, game: GameInfo, team_of: dict[int, int]) -> tuple[PlayByPlay, BoxScore]:
    ctx = _Context(detail, game, team_of)
    events = sorted(detail.get("evenements", []), key=lambda e: (int(e.get("temps") or 0), str(e.get("id"))))
    goals = tuple(g for e in events if e.get("type") == "BUT" and (g := _goal(e, ctx)) is not None)
    shots = tuple(
        s
        for e in events
        if e.get("type") in ("TIR", "BUT")
        and (s := _shot(e, ctx, ShotKind.GOAL if e["type"] == "BUT" else ShotKind.ON_GOAL)) is not None
    )
    players = _players(detail, ctx)
    pbp = PlayByPlay(
        game_id=game.id,
        home_team_id=game.home.id,
        away_team_id=game.away.id,
        last_period_type=game.last_period_type,
        goals=goals,
        shots=shots,
        players=players,
    )
    return pbp, BoxScore(game_id=game.id, skaters=_skaters(players, goals, shots), goalies=_goalies(shots, game))


def _skaters(players: tuple[Player, ...], goals: tuple[GoalEvent, ...], shots: tuple[ShotEvent, ...]) -> tuple:
    return tuple(
        SkaterLine(
            player_id=p.id,
            team_id=p.team_id,
            position=p.position,
            goals=sum(1 for g in goals if g.scorer_id == p.id),
            assists=sum(1 for g in goals if p.id in (g.assist1_id, g.assist2_id)),
            shots=sum(1 for s in shots if s.shooter_id == p.id),
            pp_goals=sum(1 for g in goals if g.scorer_id == p.id and g.strength is Strength.PP),
            toi_seconds=0,
            shifts=0,
        )
        for p in players
        if p.position != GOALIE
    )


def _goalies(shots: tuple[ShotEvent, ...], game: GameInfo) -> tuple[GoalieLine, ...]:
    def defending(shot: ShotEvent) -> int:
        return game.away.id if shot.side is Side.HOME else game.home.id

    ordered = sorted((s for s in shots if s.goalie_id is not None), key=lambda s: (s.period, s.seconds_in_period))
    faced: dict[int, list[ShotEvent]] = {}
    team_of: dict[int, int] = {}
    starters: dict[int, int] = {}
    for s in ordered:
        faced.setdefault(s.goalie_id, []).append(s)
        team_of.setdefault(s.goalie_id, defending(s))
        starters.setdefault(defending(s), s.goalie_id)
    return tuple(
        GoalieLine(
            player_id=goalie,
            team_id=team_of[goalie],
            starter=starters.get(team_of[goalie]) == goalie,
            shots_against=len(lines),
            saves=sum(1 for s in lines if s.kind is not ShotKind.GOAL),
            goals_against=sum(1 for s in lines if s.kind is ShotKind.GOAL),
            toi_seconds=0,
        )
        for goalie, lines in faced.items()
    )
