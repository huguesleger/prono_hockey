import 'package:flutter_test/flutter_test.dart';
import 'package:prono_hockey/features/matches/domain/entity/confidence.dart';
import 'package:prono_hockey/features/matches/domain/entity/league.dart';
import 'package:prono_hockey/features/matches/domain/entity/match_status.dart';
import 'package:prono_hockey/features/matches/presentation/model/formatters.dart';
import 'package:prono_hockey/features/matches/presentation/model/league_filter.dart';
import 'package:prono_hockey/features/matches/presentation/model/match_days.dart';

import 'fixtures.dart';

void main() {
  final now = DateTime.utc(2026, 12, 21, 10);
  final evening = sampleMatch(id: 1, start: DateTime.utc(2026, 12, 21, 19));
  final night = sampleMatch(id: 2, start: DateTime.utc(2026, 12, 22, 0), confidence: const High());
  final magnus = sampleMatch(id: 3, start: DateTime.utc(2026, 12, 22, 18), league: const Magnus());
  final later = sampleMatch(id: 4, start: DateTime.utc(2026, 12, 23, 18));

  test('un match NHL après minuit à Paris passe dans Demain avec la mention de la nuit', () {
    final days = MatchDays.build([evening, night, magnus, later], const AllLeagues(), now);

    expect(days.today.map((m) => m.id), [1]);
    expect(days.tomorrow.map((m) => m.id), containsAll([2, 3]));
    expect(days.tomorrow.map((m) => m.id), isNot(contains(4)));
    expect(MatchDays.isNight(night), isTrue);
    expect(MatchDays.isNight(evening), isFalse);
    expect(Formatters.nightOf(night.start), ('lundi', 'mardi'));
  });

  test('les heures suivent le fuseau de Paris', () {
    expect(Formatters.time(evening.start), '20:00');
    expect(Formatters.time(DateTime.utc(2026, 7, 1, 18)), '20:00');
  });

  test('tri par confiance décroissante, matchs terminés à la fin', () {
    final low = sampleMatch(id: 10, start: DateTime.utc(2026, 12, 21, 18), confidence: const Low());
    final high = sampleMatch(id: 11, start: DateTime.utc(2026, 12, 21, 20), confidence: const High());
    final done = sampleMatch(
      id: 12,
      start: DateTime.utc(2026, 12, 21, 11),
      confidence: const High(),
      status: const Finished(),
    );

    final days = MatchDays.build([low, done, evening, high], const AllLeagues(), now);

    expect(days.today.map((m) => m.id), [11, 1, 10, 12]);
  });

  test('le filtre de ligue ne garde que la ligue choisie', () {
    final days = MatchDays.build([night, magnus], const OnlyMagnus(), now);

    expect(days.tomorrow.map((m) => m.id), [3]);
    expect(MatchDays.build([night, magnus], const OnlyNhl(), now).tomorrow.map((m) => m.id), [2]);
  });
}
