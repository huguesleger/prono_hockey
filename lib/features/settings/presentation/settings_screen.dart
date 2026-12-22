import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:prono_hockey/core/i18n/translations.g.dart';
import 'package:prono_hockey/core/theme/app_spacing.dart';
import 'package:prono_hockey/core/theme/app_typo.dart';
import 'package:prono_hockey/core/widgets/feedback/show_failure.dart';
import 'package:prono_hockey/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:prono_hockey/features/settings/presentation/cubit/settings_state.dart';
import 'package:prono_hockey/features/settings/presentation/widgets/bets_settings_section.dart';
import 'package:prono_hockey/features/settings/presentation/widgets/confidence_section.dart';
import 'package:prono_hockey/features/settings/presentation/widgets/leagues_section.dart';
import 'package:prono_hockey/features/settings/presentation/widgets/mode_section.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<SettingsCubit>();
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: BlocConsumer<SettingsCubit, SettingsState>(
          listenWhen: (previous, current) => current.failure.isSome() && previous.failure != current.failure,
          listener: (context, state) => state.failure.match(() {}, (failure) => showFailure(context, failure)),
          builder: (context, state) => ListView(
            padding: AppSpacing.paddingAll,
            children: [
              Text(t.settings.title, style: AppTypo.displayTitle),
              const SizedBox(height: AppSpacing.xxs),
              Text(t.settings.subtitle, style: AppTypo.body),
              const SizedBox(height: AppSpacing.l),
              const ModeSection(),
              const SizedBox(height: AppSpacing.sm),
              LeaguesSection(settings: state.settings, onChanged: cubit.update),
              const SizedBox(height: AppSpacing.sm),
              ConfidenceSection(settings: state.settings, onChanged: cubit.update),
              const SizedBox(height: AppSpacing.sm),
              BetsSettingsSection(settings: state.settings, onChanged: cubit.update),
            ],
          ),
        ),
      ),
    );
  }
}
