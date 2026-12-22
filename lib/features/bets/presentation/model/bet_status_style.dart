import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:prono_hockey/core/i18n/translations.g.dart';
import 'package:prono_hockey/core/theme/app_colors.dart';
import 'package:prono_hockey/features/bets/domain/entity/bet_status.dart';

extension BetStatusStyle on BetStatus {
  String get label => switch (this) {
    Pending() => t.bets.status.pending,
    Won() => t.bets.status.won,
    Lost() => t.bets.status.lost,
    Refunded() => t.bets.status.refunded,
  };

  Color get color => switch (this) {
    Pending() => AppColors.confidenceMedium,
    Won() => AppColors.success,
    Lost() => AppColors.error,
    Refunded() => AppColors.textSecondary,
  };

  IconData get icon => switch (this) {
    Pending() => LucideIcons.clock,
    Won() => LucideIcons.circleCheck,
    Lost() => LucideIcons.circleX,
    Refunded() => LucideIcons.circleSlash,
  };
}
