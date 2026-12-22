import 'dart:convert';

import 'package:fpdart/fpdart.dart';
import 'package:prono_hockey/core/failures/failure.dart';
import 'package:prono_hockey/core/failures/failure_mapper.dart';
import 'package:prono_hockey/features/bets/data/bet_codec.dart';
import 'package:prono_hockey/features/bets/domain/entity/bet.dart';
import 'package:prono_hockey/features/bets/domain/repository/bets_repository.dart';
import 'package:prono_hockey/features/matches/data/dto/upcoming_dto.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LocalBetsRepository implements BetsRepository {
  LocalBetsRepository({SharedPreferencesAsync? preferences}) : _preferences = preferences ?? SharedPreferencesAsync();

  static const _key = 'bets.v1';

  final SharedPreferencesAsync _preferences;

  @override
  TaskEither<Failure, List<Bet>> load() => TaskEither.tryCatch(
    () => _preferences
        .getString(_key)
        .then(
          (raw) => Option.fromNullable(
            raw,
          ).match(() => <Bet>[], (body) => (jsonDecode(body) as List).map((b) => BetCodec.decode(b as Json)).toList()),
        ),
    (error, _) => mapError(error),
  );

  @override
  TaskEither<Failure, Unit> save(List<Bet> bets) => TaskEither.tryCatch(
    () => _preferences.setString(_key, jsonEncode(bets.map(BetCodec.encode).toList())).then((_) => unit),
    (error, _) => mapError(error),
  );
}
