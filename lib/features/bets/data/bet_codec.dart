import 'package:prono_hockey/features/bets/domain/entity/bet.dart';
import 'package:prono_hockey/features/bets/domain/entity/bet_selection.dart';
import 'package:prono_hockey/features/bets/domain/entity/bet_status.dart';
import 'package:prono_hockey/features/matches/data/dto/upcoming_dto.dart';
import 'package:prono_hockey/features/matches/data/dto/upcoming_mapper.dart';
import 'package:prono_hockey/features/matches/domain/entity/league.dart';
import 'package:prono_hockey/features/matches/domain/entity/outcome.dart';

class BetCodec {
  static String _outcome(Outcome outcome) => switch (outcome) {
    Home() => '1',
    Draw() => 'N',
    Away() => '2',
  };

  static String _double(DoubleChance value) => switch (value) {
    HomeOrDraw() => '1N',
    DrawOrAway() => 'N2',
  };

  static String _status(BetStatus status) => switch (status) {
    Pending() => 'pending',
    Won() => 'won',
    Lost() => 'lost',
    Refunded() => 'refunded',
  };

  static BetStatus _statusOf(String code) => switch (code) {
    'won' => const Won(),
    'lost' => const Lost(),
    'refunded' => const Refunded(),
    _ => const Pending(),
  };

  static Json _selection(BetSelection selection) => switch (selection) {
    PickBet(:final outcome) => {'type': 'pick', 'code': _outcome(outcome)},
    DoubleChanceBet(:final doubleChance) => {'type': 'double_chance', 'code': _double(doubleChance)},
    ScorerBet(:final playerId, :final name) => {'type': 'scorer', 'player_id': playerId, 'name': name},
  };

  static BetSelection _selectionOf(Json json) => switch (json['type']) {
    'scorer' => ScorerBet(playerId: json['player_id'] as int, name: json['name'] as String),
    'double_chance' => DoubleChanceBet(doubleChanceOf(json['code'] as String)),
    _ => PickBet(outcomeOf(json['code'] as String)),
  };

  static Json encode(Bet bet) => {
    'id': bet.id,
    'match_id': bet.matchId,
    'league': switch (bet.league) {
      Nhl() => 'NHL',
      Magnus() => 'MAGNUS',
      Del() => 'DEL',
    },
    'match_label': bet.matchLabel,
    'start': bet.start.toUtc().toIso8601String(),
    'selection': _selection(bet.selection),
    'label': bet.label,
    'odds': bet.odds,
    'stake': bet.stake,
    'status': _status(bet.status),
    'placed_at': bet.placedAt.toUtc().toIso8601String(),
  };

  static Bet decode(Json json) => Bet(
    id: json['id'] as String,
    matchId: json['match_id'] as int,
    league: leagueOf(json['league'] as String),
    matchLabel: json['match_label'] as String,
    start: DateTime.parse(json['start'] as String),
    selection: _selectionOf(json['selection'] as Json),
    label: json['label'] as String,
    odds: (json['odds'] as num).toDouble(),
    stake: (json['stake'] as num).toDouble(),
    status: _statusOf(json['status'] as String),
    placedAt: DateTime.parse(json['placed_at'] as String),
  );
}
