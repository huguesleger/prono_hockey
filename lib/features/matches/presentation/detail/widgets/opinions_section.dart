import 'package:flutter/material.dart';
import 'package:prono_hockey/core/i18n/translations.g.dart';
import 'package:prono_hockey/core/theme/app_spacing.dart';
import 'package:prono_hockey/core/theme/app_typo.dart';
import 'package:prono_hockey/features/matches/domain/entity/prediction.dart';
import 'package:prono_hockey/features/matches/domain/entity/probabilities.dart';
import 'package:prono_hockey/features/matches/presentation/detail/widgets/detail_section.dart';
import 'package:prono_hockey/features/matches/presentation/widgets/outcome_bar.dart';

class OpinionsSection extends StatelessWidget {
  const OpinionsSection({super.key, required this.prediction});

  final Prediction prediction;

  @override
  Widget build(BuildContext context) => DetailSection(
    title: t.matches.detail.opinions,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _Opinion(label: t.matches.detail.poisson, probabilities: prediction.poisson),
        const SizedBox(height: AppSpacing.m),
        _Opinion(label: t.matches.detail.elo, probabilities: prediction.elo),
      ],
    ),
  );
}

class _Opinion extends StatelessWidget {
  const _Opinion({required this.label, required this.probabilities});

  final String label;
  final Probabilities probabilities;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(label, style: AppTypo.body),
      const SizedBox(height: AppSpacing.xs),
      OutcomeBar(probabilities: probabilities),
    ],
  );
}
