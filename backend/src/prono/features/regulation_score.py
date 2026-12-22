from collections.abc import Iterable

from prono.ingest.nhl_models import GoalEvent, RegulationScore, Side


class RegulationScoreMismatch(ValueError):
    pass


def regulation_score(goals: Iterable[GoalEvent]) -> RegulationScore:
    regulation = [g for g in goals if g.is_regulation]

    def count(side: Side, *, empty_net: bool | None = None, extra_attacker: bool | None = None) -> int:
        return sum(
            1
            for g in regulation
            if g.side is side
            and (empty_net is None or g.empty_net == empty_net)
            and (extra_attacker is None or g.extra_attacker == extra_attacker)
        )

    return RegulationScore(
        home_goals=count(Side.HOME),
        away_goals=count(Side.AWAY),
        home_empty_net=count(Side.HOME, empty_net=True),
        away_empty_net=count(Side.AWAY, empty_net=True),
        home_extra_attacker=count(Side.HOME, extra_attacker=True),
        away_extra_attacker=count(Side.AWAY, extra_attacker=True),
    )


def check_consistency(
    score: RegulationScore,
    goals: Iterable[GoalEvent],
    last_period_type: str | None,
    home_final: int,
    away_final: int,
) -> RegulationScore:
    regulation = [g for g in goals if g.is_regulation]
    last = regulation[-1] if regulation else None
    running_ok = (
        last is None
        or last.home_score_after is None
        or (last.home_score_after, last.away_score_after) == (score.home_goals, score.away_goals)
    )
    final_ok = (
        (score.home_goals, score.away_goals) == (home_final, away_final)
        if last_period_type == "REG"
        else score.home_goals == score.away_goals and abs(home_final - away_final) == 1
    )
    if not (running_ok and final_ok):
        raise RegulationScoreMismatch(
            f"score 60 min {score.home_goals}-{score.away_goals}, final {home_final}-{away_final} ({last_period_type})"
        )
    return score
