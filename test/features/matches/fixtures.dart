import 'dart:io';

import 'package:fpdart/fpdart.dart';
import 'package:prono_hockey/features/matches/domain/entity/confidence.dart';
import 'package:prono_hockey/features/matches/domain/entity/hockey_match.dart';
import 'package:prono_hockey/features/matches/domain/entity/league.dart';
import 'package:prono_hockey/features/matches/domain/entity/match_result.dart';
import 'package:prono_hockey/features/matches/domain/entity/match_status.dart';
import 'package:prono_hockey/features/matches/domain/entity/prediction.dart';
import 'package:prono_hockey/features/matches/domain/entity/scorer.dart';
import 'package:prono_hockey/features/matches/presentation/model/matches_bones.dart';

String upcomingFixture() => File('test/fixtures/upcoming.json').readAsStringSync();

HockeyMatch sampleMatch({
  required int id,
  required DateTime start,
  League league = const Nhl(),
  Confidence confidence = const Medium(),
  MatchStatus status = const Upcoming(),
  List<Scorer> scorers = const [],
  Option<MatchResult> result = const None(),
  bool doubleChanceSafe = false,
}) {
  final base = MatchesBones.feed(start).matches.first;
  final prediction = base.prediction.toNullable()!;
  return HockeyMatch(
    id: id,
    league: league,
    start: start,
    status: status,
    home: base.home,
    away: base.away,
    limitedData: league is Magnus,
    result: result,
    scorers: scorers,
    prediction: Some(
      Prediction(
        probabilities: prediction.probabilities,
        pick: prediction.pick,
        doubleChance: prediction.doubleChance,
        doubleChanceSafe: doubleChanceSafe,
        confidence: confidence,
        closeGame: prediction.closeGame,
        modelsDisagree: prediction.modelsDisagree,
        expectedHome: prediction.expectedHome,
        expectedAway: prediction.expectedAway,
        outcomeScores: prediction.outcomeScores,
        poisson: prediction.poisson,
        elo: prediction.elo,
        homeGoalie: prediction.homeGoalie,
        awayGoalie: prediction.awayGoalie,
        homeFactors: prediction.homeFactors,
        awayFactors: prediction.awayFactors,
        neutralSite: prediction.neutralSite,
        modelVersion: prediction.modelVersion,
        computedAt: prediction.computedAt,
      ),
    ),
  );
}
