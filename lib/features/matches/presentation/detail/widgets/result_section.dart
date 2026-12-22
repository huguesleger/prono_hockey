import 'package:flutter/material.dart';
import 'package:prono_hockey/core/i18n/translations.g.dart';
import 'package:prono_hockey/core/theme/app_spacing.dart';
import 'package:prono_hockey/core/theme/app_typo.dart';
import 'package:prono_hockey/features/matches/domain/entity/match_result.dart';
import 'package:prono_hockey/features/matches/presentation/detail/widgets/detail_section.dart';
import 'package:prono_hockey/features/matches/presentation/widgets/match_card_result.dart';

class ResultSection extends StatelessWidget {
  const ResultSection({super.key, required this.result});

  final MatchResult result;

  @override
  Widget build(BuildContext context) => DetailSection(
    title: t.matches.detail.result,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          t.matches.result.at60(home: result.home60, away: result.away60),
          style: AppTypo.number,
        ),
        const SizedBox(height: AppSpacing.s),
        MatchCardResult(result: result),
      ],
    ),
  );
}
