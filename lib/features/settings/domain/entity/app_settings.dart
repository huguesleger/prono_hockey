import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';
import 'package:prono_hockey/features/matches/domain/entity/confidence.dart';
import 'package:prono_hockey/features/matches/domain/entity/hockey_match.dart';
import 'package:prono_hockey/features/matches/domain/entity/league.dart';

class AppSettings extends Equatable {
  const AppSettings({
    required this.nhl,
    required this.magnus,
    required this.minConfidence,
    required this.dailyStakeLimit,
    required this.betTracking,
  });

  static const defaults = AppSettings(
    nhl: true,
    magnus: true,
    minConfidence: Low(),
    dailyStakeLimit: None(),
    betTracking: true,
  );

  final bool nhl;
  final bool magnus;
  final Confidence minConfidence;
  final Option<double> dailyStakeLimit;
  final bool betTracking;

  bool follows(League league) => switch (league) {
    Nhl() => nhl,
    Magnus() => magnus,
  };

  bool get followsBoth => nhl && magnus;

  bool shows(HockeyMatch match) =>
      follows(match.league) && match.prediction.match(() => true, (p) => p.confidence.rank >= minConfidence.rank);

  AppSettings copyWith({
    bool? nhl,
    bool? magnus,
    Confidence? minConfidence,
    Option<double>? dailyStakeLimit,
    bool? betTracking,
  }) => AppSettings(
    nhl: nhl ?? this.nhl,
    magnus: magnus ?? this.magnus,
    minConfidence: minConfidence ?? this.minConfidence,
    dailyStakeLimit: dailyStakeLimit ?? this.dailyStakeLimit,
    betTracking: betTracking ?? this.betTracking,
  );

  @override
  List<Object?> get props => [nhl, magnus, minConfidence, dailyStakeLimit, betTracking];
}
