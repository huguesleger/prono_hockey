import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';
import 'package:prono_hockey/features/matches/domain/entity/league.dart';
import 'package:prono_hockey/features/matches/domain/entity/match_result.dart';
import 'package:prono_hockey/features/matches/domain/entity/match_status.dart';
import 'package:prono_hockey/features/matches/domain/entity/prediction.dart';
import 'package:prono_hockey/features/matches/domain/entity/scorer.dart';
import 'package:prono_hockey/features/matches/domain/entity/team.dart';

class HockeyMatch extends Equatable {
  const HockeyMatch({
    required this.id,
    required this.league,
    required this.start,
    required this.status,
    required this.home,
    required this.away,
    required this.limitedData,
    required this.prediction,
    required this.result,
    required this.scorers,
  });

  final int id;
  final League league;
  final DateTime start;
  final MatchStatus status;
  final Team home;
  final Team away;
  final bool limitedData;
  final Option<Prediction> prediction;
  final Option<MatchResult> result;
  final List<Scorer> scorers;

  Team teamOf(Scorer scorer) => scorer.teamId == home.id ? home : away;

  @override
  List<Object?> get props => [id, league, start, home, away, limitedData, prediction, result, scorers];
}
