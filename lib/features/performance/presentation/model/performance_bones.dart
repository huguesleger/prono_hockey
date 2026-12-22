import 'package:fpdart/fpdart.dart';
import 'package:prono_hockey/features/matches/domain/entity/confidence.dart';
import 'package:prono_hockey/features/matches/domain/entity/league.dart';
import 'package:prono_hockey/features/matches/domain/entity/outcome.dart';
import 'package:prono_hockey/features/matches/domain/entity/probabilities.dart';
import 'package:prono_hockey/features/matches/domain/entity/team.dart';
import 'package:prono_hockey/features/performance/domain/entity/calibration_bin.dart';
import 'package:prono_hockey/features/performance/domain/entity/drift.dart';
import 'package:prono_hockey/features/performance/domain/entity/history_entry.dart';
import 'package:prono_hockey/features/performance/domain/entity/hit_rate.dart';
import 'package:prono_hockey/features/performance/domain/entity/league_performance.dart';

class PerformanceBones {
  static const _rate = HitRate(
    matches: 120,
    pickRate: Some(0.48),
    doubleChanceMatches: 90,
    doubleChanceRate: Some(0.7),
  );

  static const _team = Team(id: 0, abbrev: 'AAA', name: 'Équipe', logoUrl: None());

  static LeaguePerformance league() => LeaguePerformance(
    league: const Nhl(),
    last7Days: _rate,
    last30Days: _rate,
    season: _rate,
    high: _rate,
    medium: _rate,
    low: _rate,
    scorers: _rate,
    calibration: [
      for (var i = 1; i < 7; i++)
        CalibrationBin(low: i / 10, high: (i + 1) / 10, count: 100, announced: i / 10 + 0.05, observed: i / 10 + 0.05),
    ],
    drift: const Drift(matches: 100, announced: Some(0.5), observed: Some(0.5), alert: false),
    replayedMatches: 0,
    history: [
      for (var i = 0; i < 4; i++)
        HistoryEntry(
          id: i,
          start: DateTime.utc(2026, 1, 1),
          home: _team,
          away: _team,
          probabilities: const Probabilities(home: 0.5, draw: 0.2, away: 0.3),
          pick: const Home(),
          doubleChance: const None(),
          confidence: const High(),
          home60: 3,
          away60: 2,
          pickHit: true,
          doubleChanceHit: const None(),
          replay: false,
        ),
    ],
  );
}
