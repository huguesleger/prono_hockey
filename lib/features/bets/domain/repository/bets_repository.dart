import 'package:fpdart/fpdart.dart';
import 'package:prono_hockey/core/failures/failure.dart';
import 'package:prono_hockey/features/bets/domain/entity/bet.dart';

abstract interface class BetsRepository {
  TaskEither<Failure, List<Bet>> load();

  TaskEither<Failure, Unit> save(List<Bet> bets);
}
