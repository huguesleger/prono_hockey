import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:prono_hockey/core/theme/app_colors.dart';
import 'package:prono_hockey/core/theme/app_spacing.dart';
import 'package:prono_hockey/core/widgets/section/section_card.dart';
import 'package:prono_hockey/features/bets/domain/entity/bet.dart';
import 'package:prono_hockey/features/bets/presentation/cubit/bets_cubit.dart';
import 'package:prono_hockey/features/bets/presentation/widgets/bet_tile.dart';

class BetsList extends StatelessWidget {
  const BetsList({super.key, required this.title, required this.bets});

  final String title;
  final List<Bet> bets;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<BetsCubit>();
    return SectionCard(
      title: title,
      child: Column(
        children: [
          for (final (index, bet) in bets.indexed) ...[
            if (index > 0) const Divider(height: AppSpacing.xxs, color: AppColors.line),
            BetTile(
              bet: bet,
              onStatus: (status) => cubit.setStatus(bet.id, status),
              onDelete: () => cubit.remove(bet.id),
            ),
          ],
        ],
      ),
    );
  }
}
