import 'package:equatable/equatable.dart';
import 'package:prono_hockey/features/bets/domain/entity/bet_selection.dart';
import 'package:prono_hockey/features/bets/domain/entity/bet_status.dart';
import 'package:prono_hockey/features/matches/domain/entity/league.dart';

class Bet extends Equatable {
  const Bet({
    required this.id,
    required this.matchId,
    required this.league,
    required this.matchLabel,
    required this.start,
    required this.selection,
    required this.label,
    required this.odds,
    required this.stake,
    required this.status,
    required this.placedAt,
  });

  final String id;
  final int matchId;
  final League league;
  final String matchLabel;
  final DateTime start;
  final BetSelection selection;
  final String label;
  final double odds;
  final double stake;
  final BetStatus status;
  final DateTime placedAt;

  double get returned => switch (status) {
    Won() => stake * odds,
    Refunded() => stake,
    Pending() || Lost() => 0,
  };

  double get profit => switch (status) {
    Pending() => 0,
    Won() || Lost() || Refunded() => returned - stake,
  };

  Bet withStatus(BetStatus status) => Bet(
    id: id,
    matchId: matchId,
    league: league,
    matchLabel: matchLabel,
    start: start,
    selection: selection,
    label: label,
    odds: odds,
    stake: stake,
    status: status,
    placedAt: placedAt,
  );

  @override
  List<Object?> get props => [id, matchId, selection, odds, stake, status, placedAt];
}
