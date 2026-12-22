import 'package:flutter/material.dart';
import 'package:fpdart/fpdart.dart' hide State;
import 'package:prono_hockey/core/i18n/translations.g.dart';
import 'package:prono_hockey/core/theme/app_spacing.dart';
import 'package:prono_hockey/core/widgets/section/section_card.dart';
import 'package:prono_hockey/features/bets/presentation/model/amount_parser.dart';
import 'package:prono_hockey/features/settings/domain/entity/app_settings.dart';
import 'package:prono_hockey/features/settings/presentation/widgets/setting_switch.dart';

class BetsSettingsSection extends StatefulWidget {
  const BetsSettingsSection({super.key, required this.settings, required this.onChanged});

  final AppSettings settings;
  final ValueChanged<AppSettings> onChanged;

  @override
  State<BetsSettingsSection> createState() => _BetsSettingsSectionState();
}

class _BetsSettingsSectionState extends State<BetsSettingsSection> {
  late final _limit = TextEditingController(text: widget.settings.dailyStakeLimit.match(() => '', AmountParser.format));

  @override
  void dispose() {
    _limit.dispose();
    super.dispose();
  }

  void _saveLimit(String text) => widget.onChanged(
    widget.settings.copyWith(dailyStakeLimit: text.trim().isEmpty ? const None() : AmountParser.parse(text)),
  );

  @override
  Widget build(BuildContext context) {
    final bets = t.settings.bets;
    return SectionCard(
      title: bets.title,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SettingSwitch(
            label: bets.tracking,
            hint: bets.trackingHint,
            value: widget.settings.betTracking,
            onChanged: (value) => widget.onChanged(widget.settings.copyWith(betTracking: value)),
          ),
          if (widget.settings.betTracking) ...[
            const SizedBox(height: AppSpacing.sm),
            TextField(
              controller: _limit,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(labelText: bets.limit, hintText: bets.limitHint),
              onSubmitted: _saveLimit,
              onTapOutside: (_) {
                FocusScope.of(context).unfocus();
                _saveLimit(_limit.text);
              },
            ),
          ],
        ],
      ),
    );
  }
}
