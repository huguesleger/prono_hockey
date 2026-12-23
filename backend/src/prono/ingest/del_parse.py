from datetime import UTC, datetime
from typing import Any
from zoneinfo import ZoneInfo

from prono.ingest.nhl_models import (
    BoxScore,
    GameInfo,
    GoalEvent,
    GoalieLine,
    PlayByPlay,
    Player,
    Side,
    SkaterLine,
    Strength,
    Team,
)

Json = dict[str, Any]

BERLIN = ZoneInfo("Europe/Berlin")
PERIOD_SECONDS = 1200
REGULAR_SEASON = 1
PLAYOFFS = 3
GAME_TYPES = {REGULAR_SEASON: 2, PLAYOFFS: 3}
STATES = {"AFTER_MATCH": "OFF", "BEFORE_MATCH": "FUT"}
SIDES = {"home": Side.HOME, "visitor": Side.AWAY}
REGULATION_KEYS = {"1": 1, "2": 2, "3": 3}
OVERTIME_KEY = "overtime"
POSITIONS = {"GK": "G", "DE": "D"}


class DelParseError(ValueError):
    pass


def del_season(bucket_year: int) -> int:
    return bucket_year * 10000 + bucket_year + 1


def _team(raw: Json) -> Team:
    return Team(id=raw["id"], abbrev=raw["shortcut"], name=raw["name"], logo_url=None)


def _last_period_type(results: Json) -> str:
    return "SO" if results.get("shooting") else "OT" if results.get("extra_time") else "REG"


def parse_game(raw: Json, bucket_year: int) -> GameInfo | None:
    if (
        raw.get("status") == "CONTUMACY"
        or raw.get("results", {}).get("contumacy")
        or (raw.get("start_date") or "").startswith("0000")
    ):
        return None
    state = STATES.get(raw.get("status") or "", "LIVE")
    final = raw["results"]["score"]["final"]
    finished = state == "OFF"
    return GameInfo(
        id=raw["id"],
        season=del_season(bucket_year),
        game_type=GAME_TYPES.get(raw.get("league_id") or REGULAR_SEASON, 2),
        start_time_utc=datetime.strptime(raw["start_date"], "%Y-%m-%d %H:%M:%S").replace(tzinfo=BERLIN).astimezone(UTC),
        home=_team(raw["home"]),
        away=_team(raw["guest"]),
        neutral_site=False,
        state=state,
        home_score=final["score_home"] if finished else None,
        away_score=final["score_guest"] if finished else None,
        last_period_type=_last_period_type(raw["results"]) if finished else None,
    )


def parse_schedule(raw: Json, bucket_year: int) -> list[GameInfo]:
    return [game for item in raw.get("matches") or [] if (game := parse_game(item, bucket_year)) is not None]


def _strength(balance: str | None) -> Strength:
    code = (balance or "").upper()
    return Strength.PP if code.startswith("PP") else Strength.SH if code.startswith("SH") else Strength.EV


def _goal(event: Json, key: str, game: GameInfo) -> GoalEvent | None:
    data = event["data"]
    if key not in {*REGULATION_KEYS, OVERTIME_KEY}:
        return None
    side = SIDES[data["team"]]
    period = REGULATION_KEYS.get(key, 4)
    assists = [a.get("playerId") for a in data.get("assistants") or []]
    return GoalEvent(
        event_id=int(data["id"]),
        period=period,
        period_type="REG" if period <= 3 else "OT",
        seconds_in_period=max(int(event.get("time") or 0) - (period - 1) * PERIOD_SECONDS, 0),
        side=side,
        team_id=game.home.id if side is Side.HOME else game.away.id,
        scorer_id=(data.get("scorer") or {}).get("playerId"),
        assist1_id=assists[0] if assists else None,
        assist2_id=assists[1] if len(assists) > 1 else None,
        shot_type=None,
        situation=None,
        strength=_strength(data.get("balance")),
        empty_net=bool(data.get("en")),
        extra_attacker=bool(data.get("ea")),
        home_score_after=None,
        away_score_after=None,
    )


def _players(roster: Json, game: GameInfo) -> tuple[Player, ...]:
    teams = {"home": game.home.id, "visitor": game.away.id}
    seen: dict[int, Player] = {}
    for side, team_id in teams.items():
        lines = roster.get(side) or {}
        for line in lines.values() if isinstance(lines, dict) else lines:
            if line.get("playerId") is None:
                continue
            seen[int(line["playerId"])] = Player(
                id=int(line["playerId"]),
                team_id=team_id,
                first_name=line.get("name") or "",
                last_name=line.get("surname") or "",
                position=POSITIONS.get(line.get("position") or "", "F"),
            )
    return tuple(seen.values())


def _starters(events: Json, game: GameInfo) -> dict[int, int]:
    starters: dict[int, int] = {}
    for event in events.get("1") or []:
        if event.get("type") != "goalkeeperChange":
            continue
        data = event["data"]
        player = (data.get("player") or {}).get("playerId")
        side = SIDES.get(data.get("team") or "")
        if player is not None and side is not None:
            team = game.home.id if side is Side.HOME else game.away.id
            starters.setdefault(team, int(player))
    return starters


def _goalies(goalies: list[Json], starters: dict[int, int], game: GameInfo) -> tuple[GoalieLine, ...]:
    teams = {game.home.id, game.away.id}
    return tuple(
        GoalieLine(
            player_id=int(g["playerId"]),
            team_id=int(g["teamId"]),
            starter=starters.get(int(g["teamId"])) == int(g["playerId"]),
            shots_against=int(g.get("saves") or 0) + int(g.get("goalsAgainst") or 0),
            saves=int(g.get("saves") or 0),
            goals_against=int(g.get("goalsAgainst") or 0),
            toi_seconds=int(g.get("timeOnIce") or 0),
        )
        for g in goalies
        if int(g.get("timeOnIce") or 0) > 0 and int(g["teamId"]) in teams
    )


def parse_detail(events: Json, roster: Json, goalies: list[Json], game: GameInfo) -> tuple[PlayByPlay, BoxScore]:
    goals = tuple(
        sorted(
            (
                g
                for key, items in events.items()
                for e in items
                if e.get("type") == "goal" and (g := _goal(e, key, game))
            ),
            key=lambda g: (g.period, g.seconds_in_period, g.event_id),
        )
    )
    players = _players(roster, game)
    if not players:
        raise DelParseError("composition vide")
    skaters = tuple(
        SkaterLine(
            player_id=p.id,
            team_id=p.team_id,
            position=p.position,
            goals=sum(1 for g in goals if g.scorer_id == p.id),
            assists=sum(1 for g in goals if p.id in (g.assist1_id, g.assist2_id)),
            shots=0,
            pp_goals=sum(1 for g in goals if g.scorer_id == p.id and g.strength is Strength.PP),
            toi_seconds=0,
            shifts=0,
        )
        for p in players
        if p.position != "G"
    )
    pbp = PlayByPlay(
        game_id=game.id,
        home_team_id=game.home.id,
        away_team_id=game.away.id,
        last_period_type=game.last_period_type,
        goals=goals,
        shots=(),
        players=players,
    )
    return pbp, BoxScore(game_id=game.id, skaters=skaters, goalies=_goalies(goalies, _starters(events, game), game))
