import 'package:flutter/material.dart';
import 'package:prono_hockey/core/i18n/translations.g.dart';
import 'package:prono_hockey/core/theme/app_spacing.dart';
import 'package:prono_hockey/core/theme/app_typo.dart';
import 'package:prono_hockey/features/matches/domain/entity/hockey_match.dart';
import 'package:prono_hockey/features/matches/domain/entity/outcome.dart';
import 'package:prono_hockey/features/matches/domain/entity/prediction.dart';
import 'package:prono_hockey/features/matches/presentation/detail/widgets/detail_section.dart';
import 'package:prono_hockey/features/matches/presentation/detail/widgets/outcome_score_tile.dart';
import 'package:prono_hockey/features/matches/presentation/model/formatters.dart';

class ScoresSection extends StatelessWidget {
  const ScoresSection({super.key, required this.match, required this.prediction});

  final HockeyMatch match;
  final Prediction prediction;

  static const _outcomes = [Home(), Draw(), Away()];

  String _label(Outcome outcome) => switch (outcome) {
    Home() => t.matches.detail.scoreWin(team: match.home.abbrev),
    Draw() => t.matches.detail.scoreDraw,
    Away() => t.matches.detail.scoreWin(team: match.away.abbrev),
  };

  @override
  Widget build(BuildContext context) => DetailSection(
    title: t.matches.detail.scores,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ...prediction.outcomeScores.match(
          () => const <Widget>[],
          (scores) => [
            Row(
              children: [
                for (final (index, outcome) in _outcomes.indexed) ...[
                  if (index > 0) const SizedBox(width: AppSpacing.s),
                  Expanded(
                    child: OutcomeScoreTile(
                      label: _label(outcome),
                      outcome: outcome,
                      score: scores.of(outcome),
                      picked: outcome == prediction.pick,
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: AppSpacing.s),
            Text(t.matches.detail.scoresHint, style: AppTypo.caption),
            const SizedBox(height: AppSpacing.m),
          ],
        ),
        Row(
          children: [
            Expanded(child: Text(t.matches.detail.expectedGoals, style: AppTypo.body)),
            Text(
              '${Formatters.decimal(prediction.expectedHome)} – ${Formatters.decimal(prediction.expectedAway)}',
              style: AppTypo.number,
            ),
          ],
        ),
      ],
    ),
  );
}
