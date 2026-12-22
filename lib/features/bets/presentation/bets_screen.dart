import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:prono_hockey/core/i18n/translations.g.dart';
import 'package:prono_hockey/core/theme/app_spacing.dart';
import 'package:prono_hockey/core/theme/app_typo.dart';
import 'package:prono_hockey/features/bets/domain/entity/bet_status.dart';
import 'package:prono_hockey/features/bets/presentation/cubit/bets_cubit.dart';
import 'package:prono_hockey/features/bets/presentation/cubit/bets_state.dart';
import 'package:prono_hockey/features/bets/presentation/model/bets_summary.dart';
import 'package:prono_hockey/features/bets/presentation/widgets/bets_list.dart';
import 'package:prono_hockey/features/bets/presentation/widgets/bets_summary_card.dart';

class BetsScreen extends StatelessWidget {
  const BetsScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      bottom: false,
      child: BlocBuilder<BetsCubit, BetsState>(
        builder: (context, state) {
          final pending = state.bets.where((b) => b.status is Pending).toList();
          final settled = state.bets.where((b) => b.status is! Pending).toList();
          return ListView(
            padding: AppSpacing.paddingAll,
            children: [
              Text(t.bets.title, style: AppTypo.displayTitle),
              const SizedBox(height: AppSpacing.xxs),
              Text(t.bets.subtitle, style: AppTypo.body),
              const SizedBox(height: AppSpacing.l),
              BetsSummaryCard(summary: BetsSummary.of(state.bets)),
              const SizedBox(height: AppSpacing.sm),
              if (state.bets.isEmpty) Text(t.bets.empty, style: AppTypo.body),
              if (pending.isNotEmpty) ...[
                BetsList(title: t.bets.pending, bets: pending),
                const SizedBox(height: AppSpacing.sm),
              ],
              if (settled.isNotEmpty) BetsList(title: t.bets.settled, bets: settled),
              if (state.bets.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.sm),
                Text(t.bets.autoSettled, style: AppTypo.caption),
              ],
            ],
          );
        },
      ),
    ),
  );
}
