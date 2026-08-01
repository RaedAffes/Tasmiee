import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

/// Neo-brutalism type scale.
///
/// Rules:
/// - One chunky font (Cairo), heavy weights (700–800) on anything important.
/// - Minimum size is 11px. No thin/regular weights for readable content.
/// - High contrast: ink on cream/amber, warm cream on dark/green/red fills.
class AppTextStyles {
  AppTextStyles._();

  static TextStyle get _baseCairo => GoogleFonts.cairo();

  // ── Display: 28, ExtraBold, ink ───────────────────────────
  static TextStyle get pageTitle => _baseCairo.copyWith(
    fontSize: 28,
    fontWeight: FontWeight.w800,
    color: AppColors.textPrimary,
    letterSpacing: -0.5,
  );

  // ── Heading 1: 22, ExtraBold, ink ─────────────────────────
  static TextStyle get heading1 => _baseCairo.copyWith(
    fontSize: 22,
    fontWeight: FontWeight.w800,
    color: AppColors.textPrimary,
  );

  // ── Heading 2: 19, ExtraBold, ink ─────────────────────────
  static TextStyle get heading2 => _baseCairo.copyWith(
    fontSize: 19,
    fontWeight: FontWeight.w800,
    color: AppColors.textPrimary,
  );

  // ── Section Title: 17, Bold, ink ──────────────────────────
  static TextStyle get sectionTitle => _baseCairo.copyWith(
    fontSize: 17,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
  );

  // ── Card Title: 16, Bold, ink ─────────────────────────────
  static TextStyle get cardTitle => _baseCairo.copyWith(
    fontSize: 16,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
  );

  // ── Body: 15, SemiBold, ink ───────────────────────────────
  static TextStyle get body => _baseCairo.copyWith(
    fontSize: 15,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
  );

  // ── Subtitle: 13, SemiBold, secondary ─────────────────────
  static TextStyle get subtitle => _baseCairo.copyWith(
    fontSize: 13,
    fontWeight: FontWeight.w600,
    color: AppColors.textSecondary,
  );

  // ── Small: 12, SemiBold, secondary ────────────────────────
  static TextStyle get bodySmall => _baseCairo.copyWith(
    fontSize: 12,
    fontWeight: FontWeight.w600,
    color: AppColors.textSecondary,
  );

  // ── Label: 11, Bold, secondary (minimum size) ─────────────
  static TextStyle get label => _baseCairo.copyWith(
    fontSize: 11,
    fontWeight: FontWeight.w700,
    color: AppColors.textSecondary,
  );

  // ── Score value: 26, ExtraBold, ink ───────────────────────
  static TextStyle get valueDisplay => _baseCairo.copyWith(
    fontSize: 26,
    fontWeight: FontWeight.w800,
    color: AppColors.textPrimary,
    height: 1,
  );

  // ── Profile ───────────────────────────────────────────────
  static TextStyle get profileName => _baseCairo.copyWith(
    fontSize: 20,
    fontWeight: FontWeight.w800,
    color: AppColors.textPrimary,
  );

  static TextStyle get profileEmail => _baseCairo.copyWith(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    color: AppColors.textSecondary,
  );

  // ── Calendar ──────────────────────────────────────────────
  static TextStyle get calendarDay => _baseCairo.copyWith(
    fontSize: 13,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
  );

  static TextStyle get calendarDaySelected => _baseCairo.copyWith(
    fontSize: 13,
    fontWeight: FontWeight.w800,
    color: AppColors.selectedText,
  );

  static TextStyle get timeSlot => _baseCairo.copyWith(
    fontSize: 11,
    fontWeight: FontWeight.w700,
    color: AppColors.textSecondary,
  );

  // ── Room tile ─────────────────────────────────────────────
  static TextStyle get roomName => _baseCairo.copyWith(
    fontSize: 11,
    fontWeight: FontWeight.w800,
    color: AppColors.textPrimary,
  );

  static TextStyle get roomStatus => _baseCairo.copyWith(
    fontSize: 11,
    fontWeight: FontWeight.w700,
    color: AppColors.textSecondary,
  );

  // ── Button ────────────────────────────────────────────────
  static TextStyle get button => _baseCairo.copyWith(
    fontSize: 15,
    fontWeight: FontWeight.w800,
    height: 1.0,
  );

  // ── Navigation ────────────────────────────────────────────
  static TextStyle get navLabel => _baseCairo.copyWith(
    fontSize: 11,
    fontWeight: FontWeight.w700,
  );

  // ── Rank ──────────────────────────────────────────────────
  static TextStyle get rankNumber => _baseCairo.copyWith(
    fontSize: 13,
    fontWeight: FontWeight.w800,
  );

  static TextStyle get rankName => _baseCairo.copyWith(
    fontSize: 13,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
  );

  static TextStyle get rankPoints => _baseCairo.copyWith(
    fontSize: 14,
    fontWeight: FontWeight.w800,
    color: AppColors.textPrimary,
  );

  // ── On-color fills ────────────────────────────────────────
  static TextStyle get onPrimary => _baseCairo.copyWith(
    fontSize: 15,
    fontWeight: FontWeight.w800,
    color: AppColors.onPrimary,
  );

  static TextStyle get onPrimaryDark => _baseCairo.copyWith(
    fontSize: 15,
    fontWeight: FontWeight.w800,
    color: AppColors.onPrimaryDark,
  );

  static TextStyle get onSuccess => _baseCairo.copyWith(
    fontSize: 15,
    fontWeight: FontWeight.w800,
    color: AppColors.onSuccess,
  );

  static TextStyle get onError => _baseCairo.copyWith(
    fontSize: 15,
    fontWeight: FontWeight.w800,
    color: AppColors.onError,
  );

  static TextStyle get onInk => _baseCairo.copyWith(
    fontSize: 13,
    fontWeight: FontWeight.w700,
    color: AppColors.onInk,
  );
}
