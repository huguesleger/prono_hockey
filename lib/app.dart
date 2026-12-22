import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:prono_hockey/core/i18n/translations.g.dart';
import 'package:prono_hockey/core/theme/app_theme.dart';
import 'package:prono_hockey/features/bets/data/local_bets_repository.dart';
import 'package:prono_hockey/features/bets/domain/repository/bets_repository.dart';
import 'package:prono_hockey/features/bets/presentation/cubit/bets_cubit.dart';
import 'package:prono_hockey/features/home/presentation/home_page_route.dart';
import 'package:prono_hockey/features/matches/data/http_matches_repository.dart';
import 'package:prono_hockey/features/matches/data/source/local_feed_cache.dart';
import 'package:prono_hockey/features/matches/data/source/remote_feed_source.dart';
import 'package:prono_hockey/features/matches/domain/repository/matches_repository.dart';
import 'package:prono_hockey/features/performance/data/http_performance_repository.dart';
import 'package:prono_hockey/features/performance/domain/repository/performance_repository.dart';
import 'package:prono_hockey/features/settings/data/local_settings_repository.dart';
import 'package:prono_hockey/features/settings/domain/repository/settings_repository.dart';
import 'package:prono_hockey/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:toastification/toastification.dart';

const dataBaseUrl = String.fromEnvironment('DATA_BASE_URL', defaultValue: 'http://localhost:8000');

class PronoHockeyApp extends StatelessWidget {
  const PronoHockeyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final remote = RemoteFeedSource(baseUrl: dataBaseUrl);
    final cache = LocalFeedCache();
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<MatchesRepository>(
          create: (_) => HttpMatchesRepository(remote: remote, cache: cache),
        ),
        RepositoryProvider<PerformanceRepository>(
          create: (_) => HttpPerformanceRepository(remote: remote, cache: cache),
        ),
        RepositoryProvider<SettingsRepository>(create: (_) => LocalSettingsRepository()),
        RepositoryProvider<BetsRepository>(create: (_) => LocalBetsRepository()),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider(create: (context) => SettingsCubit(repository: context.read<SettingsRepository>())..load()),
          BlocProvider(create: (context) => BetsCubit(repository: context.read<BetsRepository>())..load()),
        ],
        child: ToastificationWrapper(
          child: MaterialApp(
            title: t.common.appName,
            debugShowCheckedModeBanner: false,
            theme: AppTheme.defaultTheme,
            locale: TranslationProvider.of(context).flutterLocale,
            supportedLocales: AppLocaleUtils.supportedLocales,
            localizationsDelegates: GlobalMaterialLocalizations.delegates,
            home: const HomePageRoute(),
          ),
        ),
      ),
    );
  }
}
