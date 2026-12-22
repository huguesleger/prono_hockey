import 'package:intl/intl.dart';
import 'package:prono_hockey/core/util/paris_time.dart';

class Formatters {
  static final _time = DateFormat.Hm('fr_FR');
  static final _weekday = DateFormat.EEEE('fr_FR');
  static final _shortWeekday = DateFormat.E('fr_FR');
  static final _dayTime = DateFormat("d MMM 'à' HH:mm", 'fr_FR');
  static final _shortDate = DateFormat('d MMM', 'fr_FR');
  static final _decimal = NumberFormat('0.00', 'fr_FR');

  static String percent(double value) => '${(value * 100).round()} %';

  static String time(DateTime instant) => _time.format(ParisTime.of(instant));

  static String dayTime(DateTime instant) => _dayTime.format(ParisTime.of(instant));

  static String shortDate(DateTime instant) => _shortDate.format(ParisTime.of(instant));

  static String weekday(DateTime day) => _weekday.format(day);

  static String decimal(double value) => _decimal.format(value);

  static (String, String) nightOf(DateTime instant, {bool short = false}) {
    final day = ParisTime.dayOf(instant);
    final format = short ? _shortWeekday.format : weekday;
    return (format(DateTime(day.year, day.month, day.day - 1)), format(day));
  }
}
