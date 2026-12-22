import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:prono_hockey/core/i18n/translations.g.dart';
import 'package:prono_hockey/core/theme/app_colors.dart';
import 'package:prono_hockey/core/theme/app_spacing.dart';
import 'package:prono_hockey/core/theme/app_typo.dart';
import 'package:prono_hockey/features/matches/domain/entity/scorer.dart';
import 'package:prono_hockey/features/matches/presentation/model/formatters.dart';

class MatchCardScorers extends StatelessWidget {
  const MatchCardScorers({super.key, required this.scorers});

  static const shown = 2;

  final List<Scorer> scorers;

  String _lastName(String name) => name.split(' ').skip(1).join(' ').ifEmpty(name);

  @override
  Widget build(BuildContext context) => Row(
    children: [
      const Icon(LucideIcons.target, size: AppSize.icon - 2, color: AppColors.textSecondary),
      const SizedBox(width: AppSpacing.s),
      Expanded(
        child: Text(
          t.matches.scorers.card(
            names: scorers
                .take(shown)
                .map((s) => '${_lastName(s.name)} ${Formatters.percent(s.probability)}')
                .join(' · '),
          ),
          style: AppTypo.body.copyWith(color: AppColors.text),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
    ],
  );
}

extension on String {
  String ifEmpty(String fallback) => isEmpty ? fallback : this;
}
