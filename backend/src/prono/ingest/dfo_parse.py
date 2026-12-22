import json
import re
from datetime import datetime
from typing import Any

from pydantic import BaseModel

Json = dict[str, Any]

NEXT_DATA = re.compile(r'<script id="__NEXT_DATA__"[^>]*>(.*?)</script>', re.S)
SKATER_GROUPS = {"f1", "f2", "f3", "f4", "d1", "d2", "d3"}
OUT_CATEGORY = "oi"


class DfoFormatError(ValueError):
    pass


class AnnouncedGoalie(BaseModel):
    team_abbrev: str
    name: str
    status: str


class AnnouncedGame(BaseModel):
    start_time_utc: datetime
    home_abbrev: str
    away_abbrev: str
    home_slug: str
    away_slug: str
    home: AnnouncedGoalie | None
    away: AnnouncedGoalie | None


class ProjectedLineup(BaseModel):
    team_abbrev: str
    updated_at: str | None
    skaters: list[str]
    goalies: list[str]
    out: list[str]


def page_props(html: str) -> Json:
    match = NEXT_DATA.search(html)
    if match is None:
        raise DfoFormatError("données __NEXT_DATA__ absentes")
    try:
        return json.loads(match.group(1))["props"]["pageProps"]
    except (KeyError, json.JSONDecodeError) as error:
        raise DfoFormatError(f"données illisibles : {error}") from error


def _goalie(row: Json, side: str) -> AnnouncedGoalie | None:
    name = row.get(f"{side}GoalieName")
    return (
        AnnouncedGoalie(
            team_abbrev=row[f"{side}TeamAbbreviation"],
            name=name,
            status=row.get(f"{side}NewsStrengthName") or "Unconfirmed",
        )
        if name
        else None
    )


def starting_goalies(props: Json) -> list[AnnouncedGame]:
    try:
        return [
            AnnouncedGame(
                start_time_utc=datetime.fromisoformat(row["dateGmt"].replace("Z", "+00:00")),
                home_abbrev=row["homeTeamAbbreviation"],
                away_abbrev=row["awayTeamAbbreviation"],
                home_slug=row["homeTeamSlug"],
                away_slug=row["awayTeamSlug"],
                home=_goalie(row, "home"),
                away=_goalie(row, "away"),
            )
            for row in props.get("data") or []
        ]
    except KeyError as error:
        raise DfoFormatError(f"champ manquant : {error}") from error


def projected_lineup(props: Json) -> ProjectedLineup:
    try:
        combinations = props["combinations"]
        players = combinations["players"]
    except KeyError as error:
        raise DfoFormatError(f"champ manquant : {error}") from error
    even = [p for p in players if p.get("categoryIdentifier") == "ev"]
    return ProjectedLineup(
        team_abbrev=combinations["teamAbbreviation"],
        updated_at=combinations.get("updatedAt"),
        skaters=[p["name"] for p in even if p.get("groupIdentifier") in SKATER_GROUPS],
        goalies=[p["name"] for p in even if p.get("groupIdentifier") == "g"],
        out=[p["name"] for p in players if p.get("categoryIdentifier") == OUT_CATEGORY],
    )
