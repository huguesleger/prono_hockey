import 'package:flutter/material.dart';
import 'package:prono_hockey/core/i18n/translations.g.dart';
import 'package:prono_hockey/core/theme/app_spacing.dart';
import 'package:prono_hockey/core/theme/app_typo.dart';
import 'package:prono_hockey/features/matches/domain/entity/hockey_match.dart';
import 'package:prono_hockey/features/matches/presentation/detail/match_detail_page_route.dart';
import 'package:prono_hockey/features/selection/presentation/model/daily_selection.dart';
import 'package:prono_hockey/features/selection/presentation/widgets/selection_pick_tile.dart';
import 'package:prono_hockey/features/selection/presentation/widgets/selection_scorer_tile.dart';

class SelectionDaySection extends StatelessWidget {
  const SelectionDaySection({super.key, required this.title, required this.day});

  final String title;
  final SelectionDay day;

  @override
  Widget build(BuildContext context) {
    void open(HockeyMatch match) => Navigator.of(context).push(MatchDetailPageRoute.route(match));
    return Card(
      child: Padding(
        padding: AppSpacing.card,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: AppTypo.sectionTitle),
            const SizedBox(height: AppSpacing.sm),
            Text(t.selection.picks.toUpperCase(), style: AppTypo.caption),
            if (day.picks.isEmpty) _Empty(text: t.selection.noPick),
            ...day.picks.map(
              (m) => m.prediction.match(
                () => const SizedBox.shrink(),
                (p) => SelectionPickTile(match: m, prediction: p, onTap: () => open(m)),
              ),
            ),
            const SizedBox(height: AppSpacing.m),
            Text(t.selection.scorers.toUpperCase(), style: AppTypo.caption),
            if (day.scorers.isEmpty) _Empty(text: t.selection.noScorer),
            ...day.scorers.map((s) => SelectionScorerTile(selected: s, onTap: () => open(s.match))),
          ],
        ),
      ),
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: AppSpacing.s),
    child: Text(text, style: AppTypo.body),
  );
}
