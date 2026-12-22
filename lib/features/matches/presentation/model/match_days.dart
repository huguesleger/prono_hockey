import 'package:equatable/equatable.dart';
import 'package:prono_hockey/core/util/paris_time.dart';
import 'package:prono_hockey/features/matches/domain/entity/hockey_match.dart';
import 'package:prono_hockey/features/matches/domain/entity/match_status.dart';
import 'package:prono_hockey/features/matches/presentation/model/league_filter.dart';

class MatchDays extends Equatable {
  const MatchDays({required this.today, required this.tomorrow});

  factory MatchDays.build(List<HockeyMatch> matches, LeagueFilter filter, DateTime now) {
    final today = ParisTime.dayOf(now);
    final tomorrow = DateTime(today.year, today.month, today.day + 1);
    final kept = matches.where((m) => filter.accepts(m.league)).toList()..sort(_byInterest);
    return MatchDays(
      today: kept.where((m) => ParisTime.dayOf(m.start) == today).toList(),
      tomorrow: kept.where((m) => ParisTime.dayOf(m.start) == tomorrow).toList(),
    );
  }

  static const nightEndHour = 8;

  final List<HockeyMatch> today;
  final List<HockeyMatch> tomorrow;

  static int _finished(HockeyMatch m) => m.status is Finished ? 1 : 0;

  static int _rank(HockeyMatch m) => m.prediction.match(() => 0, (p) => p.confidence.rank);

  static int _byInterest(HockeyMatch a, HockeyMatch b) =>
      switch ((_finished(a).compareTo(_finished(b)), _rank(b).compareTo(_rank(a)))) {
        (final byStatus, _) when byStatus != 0 => byStatus,
        (_, final byRank) when byRank != 0 => byRank,
        _ => a.start.compareTo(b.start),
      };

  static bool isNight(HockeyMatch m) => ParisTime.of(m.start).hour < nightEndHour;

  @override
  List<Object?> get props => [today, tomorrow];
}
