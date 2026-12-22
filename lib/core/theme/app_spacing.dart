import 'package:flutter/material.dart';

class AppSpacing {
  static const double xxs = 2;
  static const double xs = 4;
  static const double s = 8;
  static const double sm = 12;
  static const double m = 16;
  static const double l = 24;
  static const double xl = 32;

  static const EdgeInsets paddingHorizontal = EdgeInsets.symmetric(horizontal: 20);
  static const EdgeInsets paddingAll = EdgeInsets.all(20);
  static const EdgeInsets card = EdgeInsets.all(16);
}

class AppRadius {
  static const double hero = 28;
  static const double card = 24;
  static const double field = 14;
  static const double chip = 10;
  static const double pill = 999;

  static final BorderRadius heroBorder = BorderRadius.circular(hero);
  static final BorderRadius cardBorder = BorderRadius.circular(card);
  static final BorderRadius fieldBorder = BorderRadius.circular(field);
  static final BorderRadius chipBorder = BorderRadius.circular(chip);
  static final BorderRadius pillBorder = BorderRadius.circular(pill);
}

class AppSize {
  static const double logo = 36;
  static const double logoLarge = 64;
  static const double bar = 10;
  static const double barLarge = 14;
  static const double icon = 16;
  static const double iconLarge = 20;
}
