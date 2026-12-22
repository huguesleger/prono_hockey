import 'package:flutter/material.dart';
import 'package:prono_hockey/core/i18n/translations.g.dart';
import 'package:prono_hockey/core/theme/app_spacing.dart';
import 'package:prono_hockey/core/theme/app_typo.dart';
import 'package:prono_hockey/features/matches/domain/entity/hockey_match.dart';
import 'package:prono_hockey/features/matches/domain/entity/outcome.dart';
import 'package:prono_hockey/features/matches/domain/entity/prediction.dart';
import 'package:prono_hockey/features/matches/presentation/model/formatters.dart';
import 'package:prono_hockey/features/matches/presentation/model/outcome_labels.dart';
import 'package:prono_hockey/features/matches/presentation/widgets/team_logo.dart';

class SelectionPickTile extends StatelessWidget {
  const SelectionPickTile({super.key, required this.match, required this.prediction, required this.onTap});

  final HockeyMatch match;
  final Prediction prediction;
  final VoidCallback onTap;

  String get _team => switch (prediction.pick) {
    Away() => match.away.name,
    Home() || Draw() => match.home.name,
  };

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: AppRadius.fieldBorder,
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.s),
      child: Row(
        children: [
          TeamLogo(team: match.home),
          const SizedBox(width: AppSpacing.xs),
          TeamLogo(team: match.away),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${t.matches.pick(code: prediction.pick.code)} · $_team',
                  style: AppTypo.itemTitle.copyWith(color: prediction.pick.color),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  '${Formatters.time(match.start)} · ${t.selection.vs(away: match.away.abbrev, home: match.home.abbrev)}',
                  style: AppTypo.body,
                ),
              ],
            ),
          ),
          Text(Formatters.percent(prediction.probabilities.of(prediction.pick)), style: AppTypo.number),
        ],
      ),
    ),
  );
}
