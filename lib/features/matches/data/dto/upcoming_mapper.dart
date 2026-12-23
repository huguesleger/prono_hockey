import 'package:fpdart/fpdart.dart';
import 'package:prono_hockey/features/matches/data/dto/upcoming_dto.dart';
import 'package:prono_hockey/features/matches/domain/entity/confidence.dart';
import 'package:prono_hockey/features/matches/domain/entity/hockey_match.dart';
import 'package:prono_hockey/features/matches/domain/entity/league.dart';
import 'package:prono_hockey/features/matches/domain/entity/match_feed.dart';
import 'package:prono_hockey/features/matches/domain/entity/match_result.dart';
import 'package:prono_hockey/features/matches/domain/entity/match_status.dart';
import 'package:prono_hockey/features/matches/domain/entity/outcome.dart';
import 'package:prono_hockey/features/matches/domain/entity/prediction.dart';
import 'package:prono_hockey/features/matches/domain/entity/probabilities.dart';
import 'package:prono_hockey/features/matches/domain/entity/scorer.dart';
import 'package:prono_hockey/features/matches/domain/entity/team.dart';

extension UpcomingMapper on UpcomingDto {
  MatchFeed toDomain({required bool fromCache}) =>
      MatchFeed(generatedAt: generatedAt, matches: games.map((g) => g.toDomain()).toList(), fromCache: fromCache);
}

extension GameCardMapper on GameCardDto {
  HockeyMatch toDomain() => HockeyMatch(
    id: id,
    league: leagueOf(league),
    start: startTimeUtc,
    status: switch (status) {
      'final' => const Finished(),
      'live' => const Live(),
      _ => const Upcoming(),
    },
    home: home.toDomain(),
    away: away.toDomain(),
    limitedData: limitedData,
    prediction: Option.fromNullable(prediction).map((p) => p.toDomain()),
    result: Option.fromNullable(result).map((r) => r.toDomain()),
    scorers: scorers
        .map(
          (s) => Scorer(
            playerId: s.playerId,
            name: s.name,
            teamId: s.teamId,
            probability: s.probability,
            scored: Option.fromNullable(s.scored),
          ),
        )
        .toList(),
  );
}

extension TeamMapper on TeamDto {
  Team toDomain() => Team(id: id, abbrev: abbrev, name: name, logoUrl: Option.fromNullable(logoUrl));
}

extension ProbabilitiesMapper on ProbabilitiesDto {
  Probabilities toDomain() => Probabilities(home: p1, draw: pn, away: p2);
}

Confidence confidenceOf(String code) => switch (code) {
  'HIGH' => const High(),
  'MEDIUM' => const Medium(),
  _ => const Low(),
};

DoubleChance doubleChanceOf(String code) => code == '1N' ? const HomeOrDraw() : const DrawOrAway();

League leagueOf(String code) => switch (code) {
  'MAGNUS' => const Magnus(),
  'DEL' => const Del(),
  _ => const Nhl(),
};

Outcome outcomeOf(String code) => switch (code) {
  '1' => const Home(),
  '2' => const Away(),
  _ => const Draw(),
};

extension on PredictionDto {
  Prediction toDomain() => Prediction(
    probabilities: probabilities.toDomain(),
    pick: outcomeOf(pick),
    doubleChance: Option.fromNullable(doubleChance).map(doubleChanceOf),
    doubleChanceSafe: doubleChanceSafe,
    confidence: confidenceOf(confidence),
    closeGame: closeGame,
    modelsDisagree: modelsDisagree,
    expectedHome: expectedHome,
    expectedAway: expectedAway,
    outcomeScores: Option.fromNullable(scoresByOutcome).map(
      (scores) =>
          OutcomeScores(home: scores.home.toDomain(), draw: scores.draw.toDomain(), away: scores.away.toDomain()),
    ),
    poisson: poisson.toDomain(),
    elo: elo.toDomain(),
    homeGoalie: Goalie(name: Option.fromNullable(homeGoalie.name), confirmed: homeGoalie.confirmed),
    awayGoalie: Goalie(name: Option.fromNullable(awayGoalie.name), confirmed: awayGoalie.confirmed),
    homeFactors: SideFactors(restDays: factors.homeRestDays, backToBack: factors.homeBackToBack),
    awayFactors: SideFactors(restDays: factors.awayRestDays, backToBack: factors.awayBackToBack),
    neutralSite: factors.neutralSite,
    modelVersion: modelVersion,
    computedAt: computedAt,
  );
}

extension on ScoreDto {
  ScoreLine toDomain() => ScoreLine(home: home, away: away, probability: probability);
}

extension on ResultDto {
  MatchResult toDomain() => MatchResult(
    home60: home60,
    away60: away60,
    homeFinal: homeFinal,
    awayFinal: awayFinal,
    end: switch (end) {
      'OT' => const Overtime(),
      'SO' => const Shootout(),
      _ => const Regulation(),
    },
    outcome: outcomeOf(outcome),
    pickHit: Option.fromNullable(pickHit),
    doubleChanceHit: Option.fromNullable(doubleChanceHit),
  );
}
