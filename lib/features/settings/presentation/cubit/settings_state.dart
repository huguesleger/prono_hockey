import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';
import 'package:prono_hockey/core/failures/failure.dart';
import 'package:prono_hockey/features/settings/domain/entity/app_settings.dart';

class SettingsState extends Equatable {
  const SettingsState({required this.settings, required this.failure});

  final AppSettings settings;
  final Option<Failure> failure;

  @override
  List<Object?> get props => [settings, failure];
}
