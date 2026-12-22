import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:prono_hockey/core/i18n/translations.g.dart';
import 'package:prono_hockey/core/theme/app_button.dart';
import 'package:prono_hockey/core/theme/app_spacing.dart';
import 'package:prono_hockey/core/theme/app_typo.dart';
import 'package:prono_hockey/features/bets/domain/entity/bet_selection.dart';
import 'package:prono_hockey/features/bets/presentation/cubit/bets_cubit.dart';
import 'package:prono_hockey/features/bets/presentation/model/bet_draft.dart';
import 'package:prono_hockey/features/bets/presentation/model/bet_options.dart';
import 'package:prono_hockey/features/bets/presentation/widgets/bet_choice.dart';
import 'package:prono_hockey/features/bets/presentation/widgets/bet_limit_warning.dart';
import 'package:prono_hockey/features/matches/domain/entity/hockey_match.dart';

class BetSheet extends StatefulWidget {
  const BetSheet({super.key, required this.match});

  final HockeyMatch match;

  static Future<void> show(BuildContext context, HockeyMatch match) => showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    builder: (_) => BetSheet(match: match),
  );

  @override
  State<BetSheet> createState() => _BetSheetState();
}

class _BetSheetState extends State<BetSheet> {
  late BetSelection _selection = BetOptions.suggested(widget.match);
  final _odds = TextEditingController();
  final _stake = TextEditingController();

  @override
  void dispose() {
    _odds.dispose();
    _stake.dispose();
    super.dispose();
  }

  BetDraft get _draft =>
      BetDraft(match: widget.match, selection: _selection, oddsText: _odds.text, stakeText: _stake.text);

  void _submit() => _draft.toBet(DateTime.now()).match(() {}, (bet) {
    context.read<BetsCubit>().add(bet);
    Navigator.of(context).pop();
  });

  Widget _field(TextEditingController controller, String label) => Expanded(
    child: TextField(
      controller: controller,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      decoration: InputDecoration(labelText: label),
      onChanged: (_) => setState(() {}),
    ),
  );

  @override
  Widget build(BuildContext context) => Padding(
    padding: AppSpacing.paddingAll.copyWith(bottom: MediaQuery.viewInsetsOf(context).bottom + AppSpacing.l),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(t.bets.sheet.title, style: AppTypo.sectionTitle),
        Text(BetOptions.label(_selection, widget.match), style: AppTypo.body),
        const SizedBox(height: AppSpacing.m),
        BetChoice(match: widget.match, selected: _selection, onSelected: (s) => setState(() => _selection = s)),
        const SizedBox(height: AppSpacing.m),
        Row(
          children: [
            _field(_odds, t.bets.sheet.odds),
            const SizedBox(width: AppSpacing.sm),
            _field(_stake, t.bets.sheet.stake),
          ],
        ),
        BetLimitWarning(stake: _draft.stake),
        const SizedBox(height: AppSpacing.m),
        AppButton.primary(label: t.bets.sheet.add, onPressed: _draft.toBet(DateTime.now()).map((_) => _submit)),
      ],
    ),
  );
}
