import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart';
import 'package:prono_hockey/core/failures/failure.dart';
import 'package:prono_hockey/features/bets/domain/entity/bet.dart';
import 'package:prono_hockey/features/bets/domain/repository/bets_repository.dart';
import 'package:prono_hockey/features/bets/presentation/cubit/bets_cubit.dart';
import 'package:prono_hockey/features/settings/domain/entity/app_settings.dart';
import 'package:prono_hockey/features/settings/domain/repository/settings_repository.dart';
import 'package:prono_hockey/features/settings/presentation/cubit/settings_cubit.dart';

class MemorySettingsRepository implements SettingsRepository {
  MemorySettingsRepository([this.settings = AppSettings.defaults]);

  AppSettings settings;

  @override
  TaskEither<Failure, AppSettings> load() => TaskEither.right(settings);

  @override
  TaskEither<Failure, Unit> save(AppSettings value) => TaskEither(() async {
    settings = value;
    return const Right(unit);
  });
}

class MemoryBetsRepository implements BetsRepository {
  MemoryBetsRepository([List<Bet> bets = const []]) : bets = [...bets];

  List<Bet> bets;

  @override
  TaskEither<Failure, List<Bet>> load() => TaskEither.right(bets);

  @override
  TaskEither<Failure, Unit> save(List<Bet> value) => TaskEither(() async {
    bets = value;
    return const Right(unit);
  });
}

Widget appScope({required Widget child, AppSettings settings = AppSettings.defaults, MemoryBetsRepository? bets}) =>
    MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => SettingsCubit(repository: MemorySettingsRepository(settings))..load()),
        BlocProvider(create: (_) => BetsCubit(repository: bets ?? MemoryBetsRepository())..load()),
      ],
      child: MaterialApp(home: child),
    );
