import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:prono_hockey/core/i18n/translations.g.dart';
import 'package:prono_hockey/core/theme/app_colors.dart';
import 'package:prono_hockey/core/theme/app_spacing.dart';
import 'package:prono_hockey/core/theme/app_typo.dart';
import 'package:prono_hockey/features/matches/domain/entity/match_result.dart';
import 'package:prono_hockey/features/matches/domain/entity/match_status.dart';

class MatchCardResult extends StatelessWidget {
  const MatchCardResult({super.key, required this.result});

  final MatchResult result;

  String get _final {
    final score = t.matches.result.finalScore(home: result.homeFinal, away: result.awayFinal);
    return switch (result.end) {
      Regulation() => score,
      Overtime() => '$score ${t.matches.result.overtime}',
      Shootout() => '$score ${t.matches.result.shootout}',
    };
  }

  @override
  Widget build(BuildContext context) => Row(
    children: [
      ...result.pickHit.match(() => const <Widget>[], (hit) => _verdict(hit)),
      const Spacer(),
      Text(_final, style: AppTypo.body),
    ],
  );

  List<Widget> _verdict(bool hit) {
    final color = hit ? AppColors.success : AppColors.error;
    return [
      Icon(hit ? LucideIcons.circleCheck : LucideIcons.circleX, size: AppSize.iconLarge, color: color),
      const SizedBox(width: AppSpacing.s),
      Text(hit ? t.matches.result.hit : t.matches.result.miss, style: AppTypo.itemTitle.copyWith(color: color)),
    ];
  }
}
