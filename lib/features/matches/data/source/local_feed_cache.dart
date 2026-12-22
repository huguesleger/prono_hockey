import 'package:fpdart/fpdart.dart';
import 'package:prono_hockey/core/failures/failure.dart';
import 'package:prono_hockey/core/failures/failure_mapper.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LocalFeedCache {
  LocalFeedCache({SharedPreferencesAsync? preferences}) : _preferences = preferences ?? SharedPreferencesAsync();

  final SharedPreferencesAsync _preferences;

  String _key(String file) => 'feed_cache.$file';

  TaskEither<Failure, Unit> save(String file, String body) => TaskEither.tryCatch(
    () => _preferences.setString(_key(file), body).then((_) => unit),
    (error, _) => mapError(error),
  );

  TaskEither<Failure, Option<String>> read(String file) => TaskEither.tryCatch(
    () => _preferences.getString(_key(file)).then(Option.fromNullable),
    (error, _) => mapError(error),
  );
}
