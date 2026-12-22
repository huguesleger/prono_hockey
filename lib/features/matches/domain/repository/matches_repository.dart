import 'package:fpdart/fpdart.dart';
import 'package:prono_hockey/core/failures/failure.dart';
import 'package:prono_hockey/features/matches/domain/entity/match_feed.dart';

abstract interface class MatchesRepository {
  TaskEither<Failure, MatchFeed> loadUpcoming();
}
