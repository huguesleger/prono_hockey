import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart';
import 'package:prono_hockey/core/i18n/translations.g.dart';
import 'package:prono_hockey/core/theme/app_colors.dart';
import 'package:prono_hockey/core/theme/app_spacing.dart';
import 'package:prono_hockey/core/theme/app_typo.dart';
import 'package:prono_hockey/features/bets/presentation/cubit/bets_cubit.dart';
import 'package:prono_hockey/features/bets/presentation/model/amount_parser.dart';
import 'package:prono_hockey/features/bets/presentation/model/bets_summary.dart';
import 'package:prono_hockey/features/settings/presentation/cubit/settings_cubit.dart';

class BetLimitWarning extends StatelessWidget {
  const BetLimitWarning({super.key, required this.stake});

  final Option<double> stake;

  @override
  Widget build(BuildContext context) {
    final today = BetsSummary.stakedOn(context.watch<BetsCubit>().state.bets, DateTime.now());
    final total = today + stake.match(() => 0.0, (value) => value);
    return context
        .watch<SettingsCubit>()
        .state
        .settings
        .dailyStakeLimit
        .filter((limit) => total > limit)
        .match(
          () => const SizedBox.shrink(),
          (limit) => Padding(
            padding: const EdgeInsets.only(top: AppSpacing.sm),
            child: Text(
              t.bets.sheet.overLimit(amount: AmountParser.money(total), limit: AmountParser.money(limit)),
              style: AppTypo.body.copyWith(color: AppColors.confidenceMedium),
            ),
          ),
        );
  }
}
