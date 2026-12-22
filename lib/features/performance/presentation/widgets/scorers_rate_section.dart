import 'package:flutter/material.dart';
import 'package:prono_hockey/core/i18n/translations.g.dart';
import 'package:prono_hockey/core/theme/app_typo.dart';
import 'package:prono_hockey/features/matches/presentation/model/formatters.dart';
import 'package:prono_hockey/features/performance/domain/entity/hit_rate.dart';
import 'package:prono_hockey/core/widgets/section/section_card.dart';

class ScorersRateSection extends StatelessWidget {
  const ScorersRateSection({super.key, required this.rate});

  final HitRate rate;

  @override
  Widget build(BuildContext context) => SectionCard(
    title: t.performance.scorers.title,
    child: Text(
      rate.pickRate.match(
        () => t.performance.scorers.empty,
        (value) => t.performance.scorers.rate(rate: Formatters.percent(value), count: rate.matches),
      ),
      style: AppTypo.body,
    ),
  );
}
