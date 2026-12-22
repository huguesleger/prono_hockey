import 'package:fpdart/fpdart.dart';
import 'package:prono_hockey/core/failures/failure.dart';
import 'package:prono_hockey/features/settings/domain/entity/app_settings.dart';

abstract interface class SettingsRepository {
  TaskEither<Failure, AppSettings> load();

  TaskEither<Failure, Unit> save(AppSettings settings);
}
