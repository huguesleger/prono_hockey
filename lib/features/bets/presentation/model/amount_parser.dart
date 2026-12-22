import 'package:fpdart/fpdart.dart';
import 'package:intl/intl.dart';

class AmountParser {
  static final _format = NumberFormat('0.##', 'fr_FR');
  static final _money = NumberFormat.currency(locale: 'fr_FR', symbol: '€', decimalDigits: 2);

  static Option<double> parse(String text) => Option.fromNullable(
    double.tryParse(text.trim().replaceAll(' ', '').replaceAll(',', '.')),
  ).filter((value) => value > 0);

  static String format(double value) => _format.format(value);

  static String money(double value) => _money.format(value);
}
