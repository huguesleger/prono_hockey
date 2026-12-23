import 'dart:convert';

import 'package:fpdart/fpdart.dart';
import 'package:prono_hockey/core/failures/failure.dart';
import 'package:prono_hockey/core/failures/failure_mapper.dart';
import 'package:prono_hockey/features/matches/data/dto/upcoming_dto.dart';
import 'package:prono_hockey/features/matches/data/dto/upcoming_mapper.dart';
import 'package:prono_hockey/features/matches/domain/entity/confidence.dart';
import 'package:prono_hockey/features/settings/domain/entity/app_settings.dart';
import 'package:prono_hockey/features/settings/domain/repository/settings_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LocalSettingsRepository implements SettingsRepository {
  LocalSettingsRepository({SharedPreferencesAsync? preferences})
    : _preferences = preferences ?? SharedPreferencesAsync();

  static const _key = 'settings.v1';

  final SharedPreferencesAsync _preferences;

  @override
  TaskEither<Failure, AppSettings> load() => TaskEither.tryCatch(
    () => _preferences
        .getString(_key)
        .then(
          (raw) =>
              Option.fromNullable(raw).match(() => AppSettings.defaults, (body) => _decode(jsonDecode(body) as Json)),
        ),
    (error, _) => mapError(error),
  );

  @override
  TaskEither<Failure, Unit> save(AppSettings settings) => TaskEither.tryCatch(
    () => _preferences.setString(_key, jsonEncode(_encode(settings))).then((_) => unit),
    (error, _) => mapError(error),
  );

  static String _confidenceCode(Confidence confidence) => switch (confidence) {
    High() => 'HIGH',
    Medium() => 'MEDIUM',
    Low() => 'LOW',
  };

  static Json _encode(AppSettings s) => {
    'nhl': s.nhl,
    'magnus': s.magnus,
    'del': s.del,
    'min_confidence': _confidenceCode(s.minConfidence),
    'daily_stake_limit': s.dailyStakeLimit.toNullable(),
    'bet_tracking': s.betTracking,
  };

  static AppSettings _decode(Json json) => AppSettings(
    nhl: json['nhl'] as bool,
    magnus: json['magnus'] as bool,
    del: json['del'] as bool? ?? AppSettings.defaults.del,
    minConfidence: confidenceOf(json['min_confidence'] as String),
    dailyStakeLimit: Option.fromNullable((json['daily_stake_limit'] as num?)?.toDouble()),
    betTracking: json['bet_tracking'] as bool,
  );
}
