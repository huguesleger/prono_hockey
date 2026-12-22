import 'package:flutter/foundation.dart';
import 'package:fpdart/fpdart.dart';
import 'package:prono_hockey/core/util/safe_cubit.dart';
import 'package:prono_hockey/features/bets/domain/entity/bet.dart';
import 'package:prono_hockey/features/bets/domain/entity/bet_status.dart';
import 'package:prono_hockey/features/bets/domain/repository/bets_repository.dart';
import 'package:prono_hockey/features/bets/presentation/cubit/bets_state.dart';
import 'package:prono_hockey/features/bets/presentation/model/bet_settlement.dart';
import 'package:prono_hockey/features/matches/domain/entity/hockey_match.dart';

class BetsCubit extends SafeCubit<BetsState> {
  BetsCubit({required BetsRepository repository, DateTime Function() clock = DateTime.now})
    : _repository = repository,
      _clock = clock,
      super(BetsState.initial);

  final BetsRepository _repository;
  final DateTime Function() _clock;

  Future<Unit> load() => _repository
      .load()
      .match(
        (failure) => BetsState(bets: state.bets, loaded: true, feedback: Some(BetsSaveFailed(failure))),
        (bets) => BetsState(bets: bets, loaded: true, feedback: const None()),
      )
      .map(emit)
      .map((_) => unit)
      .run();

  Future<Unit> _store(List<Bet> bets, Option<BetsFeedback> success) {
    final previous = state.bets;
    return _repository
        .save(bets)
        .match(
          (failure) => BetsState(bets: previous, loaded: true, feedback: Some(BetsSaveFailed(failure))),
          (_) => BetsState(bets: bets, loaded: true, feedback: success),
        )
        .map(emit)
        .map((_) => unit)
        .run();
  }

  Future<Unit> add(Bet bet) => _store([bet, ...state.bets], Some(BetAdded(_clock())));

  Future<Unit> setStatus(String id, BetStatus status) =>
      _store(state.bets.map((b) => b.id == id ? b.withStatus(status) : b).toList(), const None());

  Future<Unit> remove(String id) => _store(state.bets.where((b) => b.id != id).toList(), const None());

  Future<Unit> settleWith(List<HockeyMatch> matches) {
    final settled = BetSettlement.settle(state.bets, matches);
    return listEquals(settled, state.bets) ? Future.value(unit) : _store(settled, const None());
  }
}
