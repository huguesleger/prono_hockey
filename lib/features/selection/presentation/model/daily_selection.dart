import 'package:equatable/equatable.dart';
import 'package:prono_hockey/features/matches/domain/entity/confidence.dart';
import 'package:prono_hockey/features/matches/domain/entity/hockey_match.dart';
import 'package:prono_hockey/features/matches/domain/entity/match_status.dart';
import 'package:prono_hockey/features/matches/domain/entity/scorer.dart';
import 'package:prono_hockey/features/matches/presentation/model/match_days.dart';

class SelectedScorer extends Equatable {
  const SelectedScorer({required this.match, required this.scorer});

  final HockeyMatch match;
  final Scorer scorer;

  @override
  List<Object?> get props => [match.id, scorer];
}

class SelectionDay extends Equatable {
  SelectionDay.of(List<HockeyMatch> matches, DateTime now) : this._(_notStarted(matches, now));

  SelectionDay._(List<HockeyMatch> matches)
    : picks = matches.where((m) => m.prediction.match(() => false, (p) => p.confidence is High)).toList(),
      scorers =
          matches
              .expand((m) => m.scorers.where((s) => s.selected).map((s) => SelectedScorer(match: m, scorer: s)))
              .toList()
            ..sort((a, b) => b.scorer.probability.compareTo(a.scorer.probability));

  static List<HockeyMatch> _notStarted(List<HockeyMatch> matches, DateTime now) =>
      matches.where((m) => m.status is Upcoming && m.start.isAfter(now)).toList();

  final List<HockeyMatch> picks;
  final List<SelectedScorer> scorers;

  @override
  List<Object?> get props => [picks, scorers];
}

class DailySelection extends Equatable {
  DailySelection.of(MatchDays days, DateTime now)
    : today = SelectionDay.of(days.today, now),
      tomorrow = SelectionDay.of(days.tomorrow, now);

  final SelectionDay today;
  final SelectionDay tomorrow;

  @override
  List<Object?> get props => [today, tomorrow];
}
