import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:prono_hockey/core/theme/app_colors.dart';

class AppTypo {
  static const _tabular = [FontFeature.tabularFigures()];

  static TextStyle get displayTitle =>
      GoogleFonts.barlowCondensed(fontSize: 34, fontWeight: FontWeight.w700, color: AppColors.text, height: 1.05);

  static TextStyle get sectionTitle =>
      GoogleFonts.barlowCondensed(fontSize: 20, fontWeight: FontWeight.w600, color: AppColors.text, letterSpacing: 0.3);

  static TextStyle get number => GoogleFonts.barlowCondensed(
    fontSize: 18,
    fontWeight: FontWeight.w600,
    color: AppColors.text,
    fontFeatures: _tabular,
  );

  static TextStyle get bigNumber => GoogleFonts.barlowCondensed(
    fontSize: 32,
    fontWeight: FontWeight.w700,
    color: AppColors.text,
    fontFeatures: _tabular,
    height: 1,
  );

  static TextStyle get itemTitle => GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.w600, color: AppColors.text);

  static TextStyle get body =>
      GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w400, color: AppColors.textSecondary);

  static TextStyle get caption =>
      GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.textSecondary, letterSpacing: 0.2);

  static TextStyle get button => GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.w600);
}
