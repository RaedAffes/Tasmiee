import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

class AppTextStyles {
  AppTextStyles._();

  static TextStyle get _baseAmiri => GoogleFonts.amiri();
  static TextStyle get _baseInter => GoogleFonts.inter();

  // Titles
  static TextStyle pageTitle = _baseAmiri.copyWith(
    fontSize: 28, fontWeight: FontWeight.w700, color: AppColors.textPrimary,
  );

  static TextStyle sectionTitle = _baseAmiri.copyWith(
    fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.textPrimary,
  );

  static TextStyle cardTitle = _baseAmiri.copyWith(
    fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.textPrimary,
  );

  // Body
  static TextStyle body = _baseInter.copyWith(
    fontSize: 14, fontWeight: FontWeight.w400, color: AppColors.textPrimary,
  );

  static TextStyle bodySmall = _baseInter.copyWith(
    fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.textSecondary,
  );

  static TextStyle label = _baseInter.copyWith(
    fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.textSecondary,
  );

  // Calendar
  static TextStyle calendarDay = _baseAmiri.copyWith(
    fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textPrimary,
  );

  static TextStyle calendarDaySelected = _baseAmiri.copyWith(
    fontSize: 13, fontWeight: FontWeight.w700, color: Colors.white,
  );

  static TextStyle timeSlot = _baseInter.copyWith(
    fontSize: 10, fontWeight: FontWeight.w600, color: AppColors.textSecondary,
  );

  // Room tile
  static TextStyle roomName = _baseAmiri.copyWith(
    fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.textPrimary,
  );

  static TextStyle roomStatus = _baseInter.copyWith(
    fontSize: 8, fontWeight: FontWeight.w600, color: AppColors.textSecondary,
  );

  // Button
  static TextStyle button = _baseInter.copyWith(
    fontSize: 15, fontWeight: FontWeight.w600, height: 1.0,
  );

  // Navigation
  static TextStyle navLabel = _baseAmiri.copyWith(
    fontSize: 11, fontWeight: FontWeight.w600,
  );

  // Rank
  static TextStyle rankNumber = _baseInter.copyWith(
    fontSize: 13, fontWeight: FontWeight.w700,
  );

  static TextStyle rankName = _baseInter.copyWith(
    fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textPrimary,
  );

  static TextStyle rankPoints = _baseInter.copyWith(
    fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.textPrimary,
  );

  // Profile
  static TextStyle profileName = _baseAmiri.copyWith(
    fontSize: 22, fontWeight: FontWeight.w700, color: AppColors.textPrimary,
  );

  static TextStyle profileEmail = _baseInter.copyWith(
    fontSize: 14, fontWeight: FontWeight.w400, color: AppColors.textSecondary,
  );
}
