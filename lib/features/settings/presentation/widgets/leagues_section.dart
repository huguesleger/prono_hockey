import 'package:flutter/material.dart';
import 'package:prono_hockey/core/i18n/translations.g.dart';
import 'package:prono_hockey/core/widgets/section/section_card.dart';
import 'package:prono_hockey/features/settings/domain/entity/app_settings.dart';
import 'package:prono_hockey/features/settings/presentation/widgets/setting_switch.dart';

class LeaguesSection extends StatelessWidget {
  const LeaguesSection({super.key, required this.settings, required this.onChanged});

  final AppSettings settings;
  final ValueChanged<AppSettings> onChanged;

  @override
  Widget build(BuildContext context) {
    final leagues = t.settings.leagues;
    return SectionCard(
      title: leagues.title,
      child: Column(
        children: [
          SettingSwitch(
            label: leagues.nhl,
            value: settings.nhl,
            onChanged: settings.nhl && !settings.magnus ? null : (value) => onChanged(settings.copyWith(nhl: value)),
          ),
          SettingSwitch(
            label: leagues.magnus,
            value: settings.magnus,
            onChanged: settings.magnus && !settings.nhl ? null : (value) => onChanged(settings.copyWith(magnus: value)),
          ),
        ],
      ),
    );
  }
}
