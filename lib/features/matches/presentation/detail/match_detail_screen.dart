import 'package:flutter/material.dart';
import 'package:prono_hockey/core/i18n/translations.g.dart';
import 'package:prono_hockey/core/theme/app_spacing.dart';
import 'package:prono_hockey/core/theme/app_typo.dart';
import 'package:prono_hockey/features/bets/presentation/widgets/track_bet_button.dart';
import 'package:prono_hockey/features/matches/domain/entity/hockey_match.dart';
import 'package:prono_hockey/features/matches/presentation/detail/widgets/detail_header.dart';
import 'package:prono_hockey/features/matches/presentation/detail/widgets/factors_section.dart';
import 'package:prono_hockey/features/matches/presentation/detail/widgets/goalies_section.dart';
import 'package:prono_hockey/features/matches/presentation/detail/widgets/opinions_section.dart';
import 'package:prono_hockey/features/matches/presentation/detail/widgets/probabilities_section.dart';
import 'package:prono_hockey/features/matches/presentation/detail/widgets/result_section.dart';
import 'package:prono_hockey/features/matches/presentation/detail/widgets/scorers_section.dart';
import 'package:prono_hockey/features/matches/presentation/detail/widgets/scores_section.dart';
import 'package:prono_hockey/features/matches/presentation/model/formatters.dart';

class MatchDetailScreen extends StatelessWidget {
  const MatchDetailScreen({super.key, required this.match});

  final HockeyMatch match;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(),
    body: ListView(
      padding: AppSpacing.paddingAll.copyWith(top: 0),
      children: [
        DetailHeader(match: match),
        const SizedBox(height: AppSpacing.l),
        TrackBetButton(match: match),
        ...match.result.match(
          () => const <Widget>[],
          (result) => [ResultSection(result: result), const SizedBox(height: AppSpacing.sm)],
        ),
        ...match.prediction.match(
          () => [Text(t.matches.noPrediction, style: AppTypo.body, textAlign: TextAlign.center)],
          (prediction) => [
            ProbabilitiesSection(match: match, prediction: prediction),
            const SizedBox(height: AppSpacing.sm),
            ScoresSection(match: match, prediction: prediction),
            const SizedBox(height: AppSpacing.sm),
            if (match.scorers.isNotEmpty) ...[ScorersSection(match: match), const SizedBox(height: AppSpacing.sm)],
            GoaliesSection(match: match, prediction: prediction),
            const SizedBox(height: AppSpacing.sm),
            FactorsSection(match: match, prediction: prediction),
            const SizedBox(height: AppSpacing.sm),
            OpinionsSection(prediction: prediction),
            const SizedBox(height: AppSpacing.m),
            Text(
              t.matches.detail.model(version: prediction.modelVersion, date: Formatters.dayTime(prediction.computedAt)),
              style: AppTypo.caption,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ],
    ),
  );
}
