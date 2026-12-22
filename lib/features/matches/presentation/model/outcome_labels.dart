import 'package:flutter/material.dart';
import 'package:prono_hockey/core/i18n/translations.g.dart';
import 'package:prono_hockey/core/theme/app_colors.dart';
import 'package:prono_hockey/features/matches/domain/entity/confidence.dart';
import 'package:prono_hockey/features/matches/domain/entity/outcome.dart';

extension OutcomeLabel on Outcome {
  String get code => switch (this) {
    Home() => t.matches.outcome.home,
    Draw() => t.matches.outcome.draw,
    Away() => t.matches.outcome.away,
  };

  Color get color => switch (this) {
    Home() => AppColors.home,
    Draw() => AppColors.draw,
    Away() => AppColors.away,
  };
}

extension DoubleChanceLabel on DoubleChance {
  String get code => switch (this) {
    HomeOrDraw() => '${t.matches.outcome.home}${t.matches.outcome.draw}',
    DrawOrAway() => '${t.matches.outcome.draw}${t.matches.outcome.away}',
  };
}

extension ConfidenceLabel on Confidence {
  String get label => switch (this) {
    High() => t.matches.confidence.high,
    Medium() => t.matches.confidence.medium,
    Low() => t.matches.confidence.low,
  };

  Color get color => switch (this) {
    High() => AppColors.confidenceHigh,
    Medium() => AppColors.confidenceMedium,
    Low() => AppColors.confidenceLow,
  };
}
