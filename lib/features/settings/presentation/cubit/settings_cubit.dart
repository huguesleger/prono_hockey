import 'package:fpdart/fpdart.dart';
import 'package:prono_hockey/core/util/safe_cubit.dart';
import 'package:prono_hockey/features/settings/domain/entity/app_settings.dart';
import 'package:prono_hockey/features/settings/domain/repository/settings_repository.dart';
import 'package:prono_hockey/features/settings/presentation/cubit/settings_state.dart';

class SettingsCubit extends SafeCubit<SettingsState> {
  SettingsCubit({required SettingsRepository repository})
    : _repository = repository,
      super(const SettingsState(settings: AppSettings.defaults, failure: None()));

  final SettingsRepository _repository;

  Future<Unit> load() => _repository
      .load()
      .match(
        (failure) => SettingsState(settings: state.settings, failure: Some(failure)),
        (settings) => SettingsState(settings: settings, failure: const None()),
      )
      .map(emit)
      .map((_) => unit)
      .run();

  Future<Unit> update(AppSettings settings) {
    final previous = state.settings;
    emit(SettingsState(settings: settings, failure: const None()));
    return _repository
        .save(settings)
        .match(
          (failure) => SettingsState(settings: previous, failure: Some(failure)),
          (_) => SettingsState(settings: settings, failure: const None()),
        )
        .map(emit)
        .map((_) => unit)
        .run();
  }
}
