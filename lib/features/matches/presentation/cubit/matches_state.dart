import 'package:equatable/equatable.dart';
import 'package:prono_hockey/core/failures/failure.dart';
import 'package:prono_hockey/features/matches/domain/entity/match_feed.dart';
import 'package:prono_hockey/features/matches/presentation/model/league_filter.dart';
import 'package:prono_hockey/features/matches/presentation/model/match_days.dart';

sealed class MatchesState extends Equatable {
  const MatchesState();
}

class MatchesLoading extends MatchesState {
  const MatchesLoading({required this.bones, required this.now});

  final MatchFeed bones;
  final DateTime now;

  MatchDays get days => MatchDays.build(bones.matches, const AllLeagues(), now);

  @override
  List<Object?> get props => [bones, now];
}

class MatchesLoaded extends MatchesState {
  const MatchesLoaded({required this.feed, required this.filter, required this.now});

  final MatchFeed feed;
  final LeagueFilter filter;
  final DateTime now;

  MatchDays get days => MatchDays.build(feed.matches, filter, now);

  MatchesLoaded withFilter(LeagueFilter filter) => MatchesLoaded(feed: feed, filter: filter, now: now);

  @override
  List<Object?> get props => [feed, filter, now];
}

class MatchesFailed extends MatchesState {
  const MatchesFailed(this.failure);

  final Failure failure;

  @override
  List<Object?> get props => [failure];
}
