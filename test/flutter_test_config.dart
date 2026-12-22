import 'dart:async';

import 'package:google_fonts/google_fonts.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:prono_hockey/core/util/paris_time.dart';

Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  GoogleFonts.config.allowRuntimeFetching = false;
  ParisTime.init();
  await initializeDateFormatting('fr_FR');
  await testMain();
}
