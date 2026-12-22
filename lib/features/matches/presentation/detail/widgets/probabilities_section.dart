import 'package:flutter/material.dart';
import 'package:prono_hockey/core/i18n/translations.g.dart';
import 'package:prono_hockey/core/theme/app_spacing.dart';
import 'package:prono_hockey/features/matches/domain/entity/hockey_match.dart';
import 'package:prono_hockey/features/matches/domain/entity/prediction.dart';
import 'package:prono_hockey/features/matches/presentation/detail/widgets/detail_section.dart';
import 'package:prono_hockey/features/matches/presentation/widgets/match_badges.dart';
import 'package:prono_hockey/features/matches/presentation/widgets/match_card_pick.dart';
import 'package:prono_hockey/features/matches/presentation/widgets/outcome_bar.dart';

class ProbabilitiesSection extends StatelessWidget {
  const ProbabilitiesSection({super.key, required this.match, required this.prediction});

  final HockeyMatch match;
  final Prediction prediction;

  @override
  Widget build(BuildContext context) => DetailSection(
    title: t.matches.detail.probabilities,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        OutcomeBar(probabilities: prediction.probabilities, height: AppSize.barLarge),
        const SizedBox(height: AppSpacing.m),
        MatchCardPick(prediction: prediction),
        const SizedBox(height: AppSpacing.sm),
        MatchBadges(match: match),
      ],
    ),
  );
}
