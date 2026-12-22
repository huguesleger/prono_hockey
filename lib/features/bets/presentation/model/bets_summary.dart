import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';
import 'package:prono_hockey/core/util/paris_time.dart';
import 'package:prono_hockey/features/bets/domain/entity/bet.dart';
import 'package:prono_hockey/features/bets/domain/entity/bet_status.dart';

class BetsSummary extends Equatable {
  BetsSummary.of(List<Bet> bets)
    : settled = bets.where((b) => b.status is Won || b.status is Lost).length,
      won = bets.where((b) => b.status is Won).length,
      staked = bets.where((b) => b.status is! Pending).fold(0, (sum, b) => sum + b.stake),
      profit = bets.fold(0, (sum, b) => sum + b.profit),
      pending = bets.where((b) => b.status is Pending).fold(0, (sum, b) => sum + b.stake);

  final int settled;
  final int won;
  final double staked;
  final double profit;
  final double pending;

  Option<double> get hitRate => settled == 0 ? const None() : Some(won / settled);

  Option<double> get roi => staked == 0 ? const None() : Some(profit / staked);

  static double stakedOn(List<Bet> bets, DateTime day) =>
      bets.where((b) => ParisTime.dayOf(b.placedAt) == ParisTime.dayOf(day)).fold(0, (sum, b) => sum + b.stake);

  @override
  List<Object?> get props => [settled, won, staked, profit, pending];
}
