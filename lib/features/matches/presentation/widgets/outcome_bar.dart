import 'package:flutter/material.dart';
import 'package:prono_hockey/core/theme/app_spacing.dart';
import 'package:prono_hockey/core/theme/app_typo.dart';
import 'package:prono_hockey/features/matches/domain/entity/outcome.dart';
import 'package:prono_hockey/features/matches/domain/entity/probabilities.dart';
import 'package:prono_hockey/features/matches/presentation/model/formatters.dart';
import 'package:prono_hockey/features/matches/presentation/model/outcome_labels.dart';

class OutcomeBar extends StatelessWidget {
  const OutcomeBar({super.key, required this.probabilities, this.height = AppSize.bar});

  static const _outcomes = [Home(), Draw(), Away()];

  final Probabilities probabilities;
  final double height;

  int _flex(Outcome outcome) => (probabilities.of(outcome) * 1000).round().clamp(1, 1000);

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Row(
        children: _outcomes
            .map(
              (o) => Expanded(
                flex: _flex(o),
                child: Text(
                  '${o.code} ${Formatters.percent(probabilities.of(o))}',
                  textAlign: switch (o) {
                    Home() => TextAlign.left,
                    Draw() => TextAlign.center,
                    Away() => TextAlign.right,
                  },
                  maxLines: 1,
                  overflow: TextOverflow.visible,
                  softWrap: false,
                  style: AppTypo.number.copyWith(color: o.color),
                ),
              ),
            )
            .toList(),
      ),
      const SizedBox(height: AppSpacing.xs),
      ClipRRect(
        borderRadius: AppRadius.pillBorder,
        child: SizedBox(
          height: height,
          child: Row(
            children:
                _outcomes
                    .map(
                      (o) => Expanded(
                        flex: _flex(o),
                        child: ColoredBox(color: o.color, child: const SizedBox.expand()),
                      ),
                    )
                    .expand((bar) => [bar, const SizedBox(width: AppSpacing.xxs)])
                    .toList()
                  ..removeLast(),
          ),
        ),
      ),
    ],
  );
}
