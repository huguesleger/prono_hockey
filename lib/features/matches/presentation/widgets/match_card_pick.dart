import 'package:flutter/material.dart';
import 'package:prono_hockey/core/i18n/translations.g.dart';
import 'package:prono_hockey/core/theme/app_colors.dart';
import 'package:prono_hockey/core/theme/app_spacing.dart';
import 'package:prono_hockey/core/theme/app_typo.dart';
import 'package:prono_hockey/features/matches/domain/entity/prediction.dart';
import 'package:prono_hockey/features/matches/presentation/model/formatters.dart';
import 'package:prono_hockey/features/matches/presentation/model/outcome_labels.dart';

class MatchCardPick extends StatelessWidget {
  const MatchCardPick({super.key, required this.prediction});

  final Prediction prediction;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Text(
        t.matches.pick(code: prediction.pick.code),
        style: AppTypo.sectionTitle.copyWith(color: prediction.pick.color),
      ),
      const SizedBox(width: AppSpacing.s),
      Text(
        Formatters.percent(prediction.probabilities.of(prediction.pick)),
        style: AppTypo.number.copyWith(color: prediction.pick.color),
      ),
      ...prediction.doubleChance.match(
        () => const <Widget>[],
        (chance) => [
          const SizedBox(width: AppSpacing.m),
          Expanded(
            child: Text(
              prediction.doubleChanceSafe
                  ? t.matches.doubleChanceSafe(code: chance.code)
                  : t.matches.doubleChance(code: chance.code),
              textAlign: TextAlign.end,
              style: AppTypo.body.copyWith(color: AppColors.text),
            ),
          ),
          const SizedBox(width: AppSpacing.s),
          Text(Formatters.percent(prediction.probabilities.ofDouble(chance)), style: AppTypo.number),
        ],
      ),
    ],
  );
}
