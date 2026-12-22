import 'package:flutter/material.dart';
import 'package:prono_hockey/core/i18n/translations.g.dart';
import 'package:prono_hockey/core/theme/app_spacing.dart';
import 'package:prono_hockey/core/theme/app_typo.dart';
import 'package:prono_hockey/features/matches/domain/entity/hockey_match.dart';
import 'package:prono_hockey/features/matches/presentation/widgets/match_badges.dart';
import 'package:prono_hockey/features/matches/presentation/widgets/match_card_header.dart';
import 'package:prono_hockey/features/matches/presentation/widgets/match_card_pick.dart';
import 'package:prono_hockey/features/matches/presentation/widgets/match_card_result.dart';
import 'package:prono_hockey/features/matches/presentation/widgets/match_card_scorers.dart';
import 'package:prono_hockey/features/matches/presentation/widgets/match_card_teams.dart';
import 'package:prono_hockey/features/matches/presentation/widgets/outcome_bar.dart';

class MatchCard extends StatelessWidget {
  const MatchCard({super.key, required this.match, required this.onTap});

  final HockeyMatch match;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Card(
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onTap,
      child: Padding(
        padding: AppSpacing.card,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            MatchCardHeader(match: match),
            const SizedBox(height: AppSpacing.sm),
            MatchCardTeams(match: match),
            const SizedBox(height: AppSpacing.m),
            ...match.prediction.match(
              () => [Text(t.matches.noPrediction, style: AppTypo.body)],
              (prediction) => [
                OutcomeBar(probabilities: prediction.probabilities),
                const SizedBox(height: AppSpacing.sm),
                MatchCardPick(prediction: prediction),
                const SizedBox(height: AppSpacing.sm),
                MatchBadges(match: match),
                if (match.scorers.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.sm),
                  MatchCardScorers(scorers: match.scorers),
                ],
              ],
            ),
            ...match.result.match(
              () => const <Widget>[],
              (result) => [const SizedBox(height: AppSpacing.sm), MatchCardResult(result: result)],
            ),
          ],
        ),
      ),
    ),
  );
}
