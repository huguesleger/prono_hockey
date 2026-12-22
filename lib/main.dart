import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:prono_hockey/app.dart';
import 'package:prono_hockey/core/i18n/translations.g.dart';
import 'package:prono_hockey/core/util/paris_time.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  ParisTime.init();
  await initializeDateFormatting('fr_FR');
  LocaleSettings.setLocale(AppLocale.fr);
  runApp(TranslationProvider(child: const PronoHockeyApp()));
}
