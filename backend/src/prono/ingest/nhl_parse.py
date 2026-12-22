from datetime import datetime
from typing import Any

from prono.features.situation import opponent_net_empty, own_goalie_pulled, parse_situation, strength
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
    SkaterLine,
    Team,
)

Json = dict[str, Any]

SHOT_KINDS = {kind.value: kind for kind in ShotKind}


def clock_to_seconds(value: str | None) -> int:
    return 0 if not value or ":" not in value else int(value.split(":")[0]) * 60 + int(value.split(":")[1])


def _name(value: Json | None) -> str:
    return (value or {}).get("default", "")


def _team(raw: Json) -> Team:
    common = _name(raw.get("commonName")) or _name(raw.get("name"))
    place = _name(raw.get("placeName"))
    return Team(
        id=raw["id"],
        abbrev=raw["abbrev"],
        name=f"{place} {common}".strip() if place and not common.startswith(place) else common,
        logo_url=raw.get("logo"),
    )


def parse_game_info(raw: Json) -> GameInfo:
    return GameInfo(
        id=raw["id"],
        season=raw["season"],
        game_type=raw["gameType"],
        start_time_utc=datetime.fromisoformat(raw["startTimeUTC"].replace("Z", "+00:00")),
        home=_team(raw["homeTeam"]),
        away=_team(raw["awayTeam"]),
        neutral_site=bool(raw.get("neutralSite", False)),
        state=raw["gameState"],
        home_score=raw["homeTeam"].get("score"),
        away_score=raw["awayTeam"].get("score"),
        last_period_type=(raw.get("gameOutcome") or {}).get("lastPeriodType"),
    )


def parse_schedule(raw: Json) -> list[GameInfo]:
    return [parse_game_info(game) for day in raw.get("gameWeek", []) for game in day.get("games", [])]


def _players(raw: Json) -> tuple[Player, ...]:
    return tuple(
        Player(
            id=spot["playerId"],
            team_id=spot["teamId"],
            first_name=_name(spot.get("firstName")),
            last_name=_name(spot.get("lastName")),
            position=spot.get("positionCode", ""),
        )
        for spot in raw.get("rosterSpots", [])
    )


def _side(team_id: int, home_team_id: int) -> Side:
    return Side.HOME if team_id == home_team_id else Side.AWAY


def _shooting_team(play: Json, player_team: dict[int, int], kind: ShotKind) -> int | None:
    details = play.get("details", {})
    shooter = details.get("scoringPlayerId") or details.get("shootingPlayerId")
    by_shooter = player_team.get(shooter) if shooter is not None else None
    owner = details.get("eventOwnerTeamId")
    return by_shooter if by_shooter is not None else (None if kind is ShotKind.BLOCKED else owner)


def _is_shootout(play: Json) -> bool:
    return play.get("periodDescriptor", {}).get("periodType") == "SO"


def _goal(play: Json, team_id: int, home_team_id: int) -> GoalEvent:
    details = play.get("details", {})
    side = _side(team_id, home_team_id)
    situation = parse_situation(play.get("situationCode"))
    period = play["periodDescriptor"]
    return GoalEvent(
        event_id=play["eventId"],
        period=period["number"],
        period_type=period["periodType"],
        seconds_in_period=clock_to_seconds(play.get("timeInPeriod")),
        side=side,
        team_id=team_id,
        scorer_id=details.get("scoringPlayerId"),
        assist1_id=details.get("assist1PlayerId"),
        assist2_id=details.get("assist2PlayerId"),
        shot_type=details.get("shotType"),
        situation=situation,
        strength=strength(situation, side),
        empty_net=opponent_net_empty(situation, side) if situation is not None else "goalieInNetId" not in details,
        extra_attacker=own_goalie_pulled(situation, side),
        home_score_after=details.get("homeScore"),
        away_score_after=details.get("awayScore"),
    )


def _shot(play: Json, kind: ShotKind, team_id: int, home_team_id: int) -> ShotEvent:
    details = play.get("details", {})
    side = _side(team_id, home_team_id)
    situation = parse_situation(play.get("situationCode"))
    period = play["periodDescriptor"]
    return ShotEvent(
        event_id=play["eventId"],
        period=period["number"],
        period_type=period["periodType"],
        seconds_in_period=clock_to_seconds(play.get("timeInPeriod")),
        kind=kind,
        side=side,
        team_id=team_id,
        shooter_id=details.get("scoringPlayerId") or details.get("shootingPlayerId"),
        goalie_id=details.get("goalieInNetId"),
        x=details.get("xCoord"),
        y=details.get("yCoord"),
        zone=details.get("zoneCode"),
        shot_type=details.get("shotType"),
        situation=situation,
        strength=strength(situation, side),
        empty_net=opponent_net_empty(situation, side),
        extra_attacker=own_goalie_pulled(situation, side),
    )


def parse_play_by_play(raw: Json) -> PlayByPlay:
    home_team_id = raw["homeTeam"]["id"]
    players = _players(raw)
    player_team = {p.id: p.team_id for p in players}
    shot_plays = [
        (play, SHOT_KINDS[play["typeDescKey"]])
        for play in raw.get("plays", [])
        if play.get("typeDescKey") in SHOT_KINDS and not _is_shootout(play)
    ]
    with_team = [
        (play, kind, team) for play, kind in shot_plays if (team := _shooting_team(play, player_team, kind)) is not None
    ]
    return PlayByPlay(
        game_id=raw["id"],
        home_team_id=home_team_id,
        away_team_id=raw["awayTeam"]["id"],
        last_period_type=(raw.get("gameOutcome") or {}).get("lastPeriodType"),
        goals=tuple(_goal(play, team, home_team_id) for play, kind, team in with_team if kind is ShotKind.GOAL),
        shots=tuple(_shot(play, kind, team, home_team_id) for play, kind, team in with_team),
        players=players,
    )


def _skaters(team: Json, team_id: int) -> list[SkaterLine]:
    return [
        SkaterLine(
            player_id=p["playerId"],
            team_id=team_id,
            position=p.get("position", ""),
            goals=p.get("goals", 0),
            assists=p.get("assists", 0),
            shots=p.get("sog", p.get("shots", 0)),
            pp_goals=p.get("powerPlayGoals", 0),
            toi_seconds=clock_to_seconds(p.get("toi")),
            shifts=p.get("shifts", 0),
        )
        for group in ("forwards", "defense")
        for p in team.get(group, [])
    ]


def _goalies(team: Json, team_id: int) -> list[GoalieLine]:
    return [
        GoalieLine(
            player_id=g["playerId"],
            team_id=team_id,
            starter=bool(g.get("starter", False)),
            shots_against=g.get("shotsAgainst", 0),
            saves=g.get("saves", 0),
            goals_against=g.get("goalsAgainst", 0),
            toi_seconds=clock_to_seconds(g.get("toi")),
        )
        for g in team.get("goalies", [])
    ]


def parse_boxscore(raw: Json) -> BoxScore:
    stats = raw.get("playerByGameStats", {})
    sides = [(stats.get("homeTeam", {}), raw["homeTeam"]["id"]), (stats.get("awayTeam", {}), raw["awayTeam"]["id"])]
    return BoxScore(
        game_id=raw["id"],
        skaters=tuple(line for team, team_id in sides for line in _skaters(team, team_id)),
        goalies=tuple(line for team, team_id in sides for line in _goalies(team, team_id)),
    )


def parse_linescore(raw: Json) -> tuple[int, int] | None:
    periods = (raw.get("linescore") or {}).get("byPeriod")
    return (
        None
        if not periods
        else (
            sum(p.get("home", 0) for p in periods if p["periodDescriptor"].get("periodType") == "REG"),
            sum(p.get("away", 0) for p in periods if p["periodDescriptor"].get("periodType") == "REG"),
        )
    )
