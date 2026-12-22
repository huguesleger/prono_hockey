import 'package:timezone/data/latest_10y.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

class ParisTime {
  static late final tz.Location _location;

  static void init() {
    tz_data.initializeTimeZones();
    _location = tz.getLocation('Europe/Paris');
  }

  static tz.TZDateTime of(DateTime instant) => tz.TZDateTime.from(instant, _location);

  static DateTime dayOf(DateTime instant) {
    final local = of(instant);
    return DateTime(local.year, local.month, local.day);
  }
}
