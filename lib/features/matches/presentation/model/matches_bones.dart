import 'package:fpdart/fpdart.dart';
import 'package:prono_hockey/features/matches/domain/entity/confidence.dart';
import 'package:prono_hockey/features/matches/domain/entity/hockey_match.dart';
import 'package:prono_hockey/features/matches/domain/entity/league.dart';
import 'package:prono_hockey/features/matches/domain/entity/match_feed.dart';
import 'package:prono_hockey/features/matches/domain/entity/match_status.dart';
import 'package:prono_hockey/features/matches/domain/entity/outcome.dart';
import 'package:prono_hockey/features/matches/domain/entity/prediction.dart';
import 'package:prono_hockey/features/matches/domain/entity/probabilities.dart';
import 'package:prono_hockey/features/matches/domain/entity/team.dart';

class MatchesBones {
  static const _probabilities = Probabilities(home: 0.48, draw: 0.22, away: 0.30);
  static const _goalie = Goalie(name: Some('Gardien titulaire'), confirmed: false);
  static const _factors = SideFactors(restDays: 2, backToBack: false);

  static MatchFeed feed(DateTime now) => MatchFeed(
    generatedAt: now,
    fromCache: false,
    matches: List.generate(4, (i) => _match(i, now.add(Duration(hours: i + 1)))),
  );

  static HockeyMatch _match(int i, DateTime start) => HockeyMatch(
    id: -i - 1,
    league: const Nhl(),
    start: start,
    status: const Upcoming(),
    home: const Team(id: 1, abbrev: 'DOM', name: 'Équipe à domicile', logoUrl: None()),
    away: const Team(id: 2, abbrev: 'EXT', name: 'Équipe à l\'extérieur', logoUrl: None()),
    limitedData: false,
    result: const None(),
    scorers: const [],
    prediction: Some(
      Prediction(
        probabilities: _probabilities,
        pick: const Home(),
        doubleChance: const Some(HomeOrDraw()),
        doubleChanceSafe: false,
        confidence: const Medium(),
        closeGame: false,
        modelsDisagree: false,
        expectedHome: 3.1,
        expectedAway: 2.6,
        outcomeScores: const Some(
          OutcomeScores(
            home: ScoreLine(home: 3, away: 2, probability: 0.05),
            draw: ScoreLine(home: 2, away: 2, probability: 0.07),
            away: ScoreLine(home: 2, away: 3, probability: 0.04),
          ),
        ),
        poisson: _probabilities,
        elo: _probabilities,
        homeGoalie: _goalie,
        awayGoalie: _goalie,
        homeFactors: _factors,
        awayFactors: _factors,
        neutralSite: false,
        modelVersion: 'v1',
        computedAt: start,
      ),
    ),
  );
}
