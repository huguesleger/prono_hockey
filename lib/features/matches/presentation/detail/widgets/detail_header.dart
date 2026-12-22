import 'package:flutter/material.dart';
import 'package:prono_hockey/core/theme/app_spacing.dart';
import 'package:prono_hockey/core/theme/app_typo.dart';
import 'package:prono_hockey/features/matches/domain/entity/hockey_match.dart';
import 'package:prono_hockey/features/matches/domain/entity/team.dart';
import 'package:prono_hockey/features/matches/presentation/model/formatters.dart';
import 'package:prono_hockey/features/matches/presentation/widgets/team_logo.dart';

class DetailHeader extends StatelessWidget {
  const DetailHeader({super.key, required this.match});

  final HockeyMatch match;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Text(Formatters.dayTime(match.start), style: AppTypo.body),
      const SizedBox(height: AppSpacing.m),
      Row(
        children: [
          Expanded(child: _TeamColumn(team: match.home)),
          Text(match.result.match(() => '–', (r) => '${r.home60} – ${r.away60}'), style: AppTypo.bigNumber),
          Expanded(child: _TeamColumn(team: match.away)),
        ],
      ),
    ],
  );
}

class _TeamColumn extends StatelessWidget {
  const _TeamColumn({required this.team});

  final Team team;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      TeamLogo(team: team, size: AppSize.logoLarge),
      const SizedBox(height: AppSpacing.s),
      Text(team.name, style: AppTypo.itemTitle, textAlign: TextAlign.center, maxLines: 2),
    ],
  );
}
