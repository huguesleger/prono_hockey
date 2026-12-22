import 'package:flutter/material.dart';
import 'package:prono_hockey/core/theme/app_spacing.dart';
import 'package:prono_hockey/core/theme/app_typo.dart';
import 'package:prono_hockey/features/matches/domain/entity/hockey_match.dart';
import 'package:prono_hockey/features/matches/domain/entity/team.dart';
import 'package:prono_hockey/features/matches/presentation/widgets/team_logo.dart';

class MatchCardTeams extends StatelessWidget {
  const MatchCardTeams({super.key, required this.match});

  final HockeyMatch match;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      _TeamRow(team: match.home, goals: match.result.map((r) => r.home60).toNullable()),
      const SizedBox(height: AppSpacing.s),
      _TeamRow(team: match.away, goals: match.result.map((r) => r.away60).toNullable()),
    ],
  );
}

class _TeamRow extends StatelessWidget {
  const _TeamRow({required this.team, required this.goals});

  final Team team;
  final int? goals;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      TeamLogo(team: team),
      const SizedBox(width: AppSpacing.sm),
      Expanded(
        child: Text(team.name, style: AppTypo.itemTitle, maxLines: 1, overflow: TextOverflow.ellipsis),
      ),
      if (goals case final int value) Text('$value', style: AppTypo.bigNumber.copyWith(fontSize: 24)),
    ],
  );
}
