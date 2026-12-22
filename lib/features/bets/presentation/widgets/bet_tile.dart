import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:prono_hockey/core/i18n/translations.g.dart';
import 'package:prono_hockey/core/theme/app_colors.dart';
import 'package:prono_hockey/core/theme/app_spacing.dart';
import 'package:prono_hockey/core/theme/app_typo.dart';
import 'package:prono_hockey/features/bets/domain/entity/bet.dart';
import 'package:prono_hockey/features/bets/domain/entity/bet_status.dart';
import 'package:prono_hockey/features/bets/presentation/model/amount_parser.dart';
import 'package:prono_hockey/features/bets/presentation/model/bet_status_style.dart';
import 'package:prono_hockey/features/matches/presentation/model/formatters.dart';

class BetTile extends StatelessWidget {
  const BetTile({super.key, required this.bet, required this.onStatus, required this.onDelete});

  final Bet bet;
  final ValueChanged<BetStatus> onStatus;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: AppSpacing.s),
    child: Row(
      children: [
        Icon(bet.status.icon, size: AppSize.iconLarge, color: bet.status.color),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(bet.label, style: AppTypo.itemTitle, maxLines: 1, overflow: TextOverflow.ellipsis),
              Text(
                '${Formatters.shortDate(bet.start)} · ${bet.matchLabel} · '
                '${t.bets.line(stake: AmountParser.money(bet.stake), odds: Formatters.decimal(bet.odds))}',
                style: AppTypo.caption,
              ),
            ],
          ),
        ),
        Text(
          bet.status is Pending ? bet.status.label : AmountParser.money(bet.profit),
          style: AppTypo.number.copyWith(color: bet.status.color),
        ),
        PopupMenuButton<BetAction>(
          icon: const Icon(LucideIcons.ellipsisVertical, size: AppSize.iconLarge, color: AppColors.textSecondary),
          color: AppColors.surfaceHigh,
          onSelected: (choice) => switch (choice) {
            StatusChoice(:final status) => onStatus(status),
            DeleteChoice() => onDelete(),
          },
          itemBuilder: (_) => [
            ...BetStatus.values.map((s) => PopupMenuItem(value: StatusChoice(s), child: Text(s.label))),
            PopupMenuItem(value: const DeleteChoice(), child: Text(t.bets.delete)),
          ],
        ),
      ],
    ),
  );
}

sealed class BetAction {
  const BetAction();
}

class StatusChoice extends BetAction {
  const StatusChoice(this.status);

  final BetStatus status;
}

class DeleteChoice extends BetAction {
  const DeleteChoice();
}
