import 'package:flutter/material.dart';
import 'package:prono_hockey/core/i18n/translations.g.dart';
import 'package:prono_hockey/core/theme/app_colors.dart';
import 'package:prono_hockey/core/theme/app_spacing.dart';
import 'package:prono_hockey/core/theme/app_typo.dart';
import 'package:prono_hockey/features/performance/domain/entity/history_entry.dart';
import 'package:prono_hockey/features/performance/presentation/widgets/history_tile.dart';
import 'package:prono_hockey/core/widgets/section/section_card.dart';

class HistorySection extends StatelessWidget {
  const HistorySection({super.key, required this.history});

  final List<HistoryEntry> history;

  @override
  Widget build(BuildContext context) => SectionCard(
    title: t.performance.history.title,
    child: history.isEmpty
        ? Text(t.performance.history.empty, style: AppTypo.body)
        : Column(
            children: [
              for (final (index, entry) in history.indexed) ...[
                if (index > 0) const Divider(height: AppSpacing.xxs, color: AppColors.line),
                HistoryTile(entry: entry),
              ],
            ],
          ),
  );
}
