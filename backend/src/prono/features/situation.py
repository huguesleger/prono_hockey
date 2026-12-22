from prono.ingest.nhl_models import Side, Situation, Strength


def parse_situation(code: str | None) -> Situation | None:
    return (
        Situation(
            away_goalie=code[0] == "1",
            away_skaters=int(code[1]),
            home_skaters=int(code[2]),
            home_goalie=code[3] == "1",
        )
        if code is not None and len(code) == 4 and code.isdigit()
        else None
    )


def _own_and_opponent(situation: Situation, side: Side) -> tuple[bool, int, int, bool]:
    return (
        (situation.home_goalie, situation.home_skaters, situation.away_skaters, situation.away_goalie)
        if side is Side.HOME
        else (situation.away_goalie, situation.away_skaters, situation.home_skaters, situation.home_goalie)
    )


def opponent_net_empty(situation: Situation | None, side: Side) -> bool:
    return situation is not None and not _own_and_opponent(situation, side)[3]


def own_goalie_pulled(situation: Situation | None, side: Side) -> bool:
    return situation is not None and not _own_and_opponent(situation, side)[0]


def strength(situation: Situation | None, side: Side) -> Strength:
    if situation is None:
        return Strength.EV
    own_goalie, own_skaters, opp_skaters, opp_goalie = _own_and_opponent(situation, side)
    own = own_skaters - (0 if own_goalie else 1)
    opp = opp_skaters - (0 if opp_goalie else 1)
    return Strength.PP if own > opp else Strength.SH if own < opp else Strength.EV
