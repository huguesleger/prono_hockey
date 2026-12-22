import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:prono_hockey/core/i18n/translations.g.dart';
import 'package:prono_hockey/core/theme/app_button.dart';
import 'package:prono_hockey/core/theme/app_spacing.dart';
import 'package:prono_hockey/features/bets/presentation/widgets/bet_sheet.dart';
import 'package:prono_hockey/features/matches/domain/entity/hockey_match.dart';
import 'package:prono_hockey/features/matches/domain/entity/match_status.dart';
import 'package:prono_hockey/features/settings/presentation/cubit/settings_cubit.dart';

class TrackBetButton extends StatelessWidget {
  const TrackBetButton({super.key, required this.match});

  final HockeyMatch match;

  @override
  Widget build(BuildContext context) =>
      context.watch<SettingsCubit>().state.settings.betTracking && match.status is! Finished
      ? Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.sm),
          child: AppButton.tonal(
            label: t.bets.track,
            icon: const Some(Icon(LucideIcons.ticket, size: AppSize.iconLarge)),
            onPressed: Some(() => BetSheet.show(context, match)),
          ),
        )
      : const SizedBox.shrink();
}
