import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:prono_hockey/core/i18n/translations.g.dart';
import 'package:prono_hockey/features/matches/data/dto/upcoming_mapper.dart';
import 'package:prono_hockey/features/matches/domain/entity/league.dart';
import 'package:prono_hockey/features/settings/data/local_settings_repository.dart';
import 'package:prono_hockey/features/settings/domain/entity/app_settings.dart';
import 'package:prono_hockey/features/settings/presentation/widgets/leagues_section.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Preferences extends Mock implements SharedPreferencesAsync {}

void main() {
  test('le code DEL du JSON devient la ligue DEL', () {
    expect(leagueOf('DEL'), const Del());
    expect(leagueOf('MAGNUS'), const Magnus());
    expect(leagueOf('NHL'), const Nhl());
  });

  test('des réglages enregistrés avant la DEL la suivent par défaut', () async {
    final preferences = _Preferences();
    when(() => preferences.getString(any())).thenAnswer(
      (_) async => '{"nhl":true,"magnus":false,"min_confidence":"LOW","daily_stake_limit":null,"bet_tracking":true}',
    );

    final settings = (await LocalSettingsRepository(preferences: preferences).load().run()).getRight().toNullable()!;

    expect(settings.del, isTrue);
    expect(settings.magnus, isFalse);
    expect(settings.follows(const Del()), isTrue);
    expect(settings.followsSeveral, isTrue);
  });

  testWidgets('la dernière ligue suivie ne peut pas être désactivée', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: LeaguesSection(settings: AppSettings.defaults.copyWith(nhl: false, magnus: false), onChanged: (_) {}),
        ),
      ),
    );

    final switches = tester.widgetList<Switch>(find.byType(Switch)).toList();
    expect(find.text(t.settings.leagues.del), findsOneWidget);
    expect(switches.map((s) => s.onChanged == null), [false, false, true]);
  });
}
