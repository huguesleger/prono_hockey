import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';
import 'package:prono_hockey/features/matches/domain/entity/confidence.dart';
import 'package:prono_hockey/features/matches/domain/entity/hockey_match.dart';
import 'package:prono_hockey/features/matches/domain/entity/league.dart';

class AppSettings extends Equatable {
  const AppSettings({
    required this.nhl,
    required this.magnus,
    required this.del,
    required this.minConfidence,
    required this.dailyStakeLimit,
    required this.betTracking,
  });

  static const defaults = AppSettings(
    nhl: true,
    magnus: true,
    del: true,
    minConfidence: Low(),
    dailyStakeLimit: None(),
    betTracking: true,
  );

  final bool nhl;
  final bool magnus;
  final bool del;
  final Confidence minConfidence;
  final Option<double> dailyStakeLimit;
  final bool betTracking;

  bool follows(League league) => switch (league) {
    Nhl() => nhl,
    Magnus() => magnus,
    Del() => del,
  };

  int get followedCount => [nhl, magnus, del].where((followed) => followed).length;

  bool get followsSeveral => followedCount > 1;

  bool shows(HockeyMatch match) =>
      follows(match.league) && match.prediction.match(() => true, (p) => p.confidence.rank >= minConfidence.rank);

  AppSettings copyWith({
    bool? nhl,
    bool? magnus,
    bool? del,
    Confidence? minConfidence,
    Option<double>? dailyStakeLimit,
    bool? betTracking,
  }) => AppSettings(
    nhl: nhl ?? this.nhl,
    magnus: magnus ?? this.magnus,
    del: del ?? this.del,
    minConfidence: minConfidence ?? this.minConfidence,
    dailyStakeLimit: dailyStakeLimit ?? this.dailyStakeLimit,
    betTracking: betTracking ?? this.betTracking,
  );

  @override
  List<Object?> get props => [nhl, magnus, del, minConfidence, dailyStakeLimit, betTracking];
}
