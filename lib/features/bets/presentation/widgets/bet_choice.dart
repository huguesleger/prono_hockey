import 'package:flutter/material.dart';
import 'package:prono_hockey/core/i18n/translations.g.dart';
import 'package:prono_hockey/core/theme/app_spacing.dart';
import 'package:prono_hockey/core/theme/app_typo.dart';
import 'package:prono_hockey/core/widgets/filter/filter_pill.dart';
import 'package:prono_hockey/features/bets/domain/entity/bet_selection.dart';
import 'package:prono_hockey/features/bets/presentation/model/bet_options.dart';
import 'package:prono_hockey/features/matches/domain/entity/hockey_match.dart';

class BetChoice extends StatelessWidget {
  const BetChoice({super.key, required this.match, required this.selected, required this.onSelected});

  final HockeyMatch match;
  final BetSelection selected;
  final ValueChanged<BetSelection> onSelected;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(t.bets.sheet.choice.toUpperCase(), style: AppTypo.caption),
      const SizedBox(height: AppSpacing.s),
      Wrap(
        spacing: AppSpacing.s,
        runSpacing: AppSpacing.s,
        children: BetOptions.of(match)
            .map(
              (option) => FilterPill(
                label: BetOptions.chip(option),
                selected: option == selected,
                onTap: () => onSelected(option),
              ),
            )
            .toList(),
      ),
    ],
  );
}
