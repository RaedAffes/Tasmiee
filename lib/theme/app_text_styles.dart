import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

class AppTextStyles {
  AppTextStyles._();

  static TextStyle get _baseAmiri => GoogleFonts.amiri();
  static TextStyle get _baseInter => GoogleFonts.inter();

  // ── Page Title: 30, Bold ───────────────────────────────────
  static TextStyle get pageTitle => _baseAmiri.copyWith(
    fontSize: 30,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
    letterSpacing: -0.5,
  );

  // ── Section Title: 18, SemiBold ────────────────────────────
  static TextStyle get sectionTitle => _baseAmiri.copyWith(
    fontSize: 18,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
  );

  // ── Card Title: 16, Medium ─────────────────────────────────
  static TextStyle get cardTitle => _baseAmiri.copyWith(
    fontSize: 16,
    fontWeight: FontWeight.w500,
    color: AppColors.textPrimary,
  );

  // ── Subtitle: 13, Regular ──────────────────────────────────
  static TextStyle get subtitle => _baseInter.copyWith(
    fontSize: 13,
    fontWeight: FontWeight.w400,
    color: AppColors.textSecondary,
  );

  // ── Body ───────────────────────────────────────────────────
  static TextStyle get body => _baseInter.copyWith(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    color: AppColors.textPrimary,
  );

  static TextStyle get bodySmall => _baseInter.copyWith(
    fontSize: 12,
    fontWeight: FontWeight.w500,
    color: AppColors.textSecondary,
  );

  static TextStyle get label => _baseInter.copyWith(
    fontSize: 11,
    fontWeight: FontWeight.w600,
    color: AppColors.textSecondary,
  );

  // ── Profile: Name 22 Bold, Email 15 Regular ────────────────
  static TextStyle get profileName => _baseAmiri.copyWith(
    fontSize: 22,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
  );

  static TextStyle get profileEmail => _baseInter.copyWith(
    fontSize: 15,
    fontWeight: FontWeight.w400,
    color: AppColors.textSecondary,
  );

  // ── Calendar ───────────────────────────────────────────────
  static TextStyle get calendarDay => _baseAmiri.copyWith(
    fontSize: 13,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
  );

  static TextStyle get calendarDaySelected => _baseAmiri.copyWith(
    fontSize: 13,
    fontWeight: FontWeight.w700,
    color: Colors.white,
  );

  static TextStyle get timeSlot => _baseInter.copyWith(
    fontSize: 10,
    fontWeight: FontWeight.w600,
    color: AppColors.textSecondary,
  );

  // ── Room tile ──────────────────────────────────────────────
  static TextStyle get roomName => _baseAmiri.copyWith(
    fontSize: 11,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
  );

  static TextStyle get roomStatus => _baseInter.copyWith(
    fontSize: 8,
    fontWeight: FontWeight.w600,
    color: AppColors.textSecondary,
  );

  // ── Button ─────────────────────────────────────────────────
  static TextStyle get button => _baseInter.copyWith(
    fontSize: 15,
    fontWeight: FontWeight.w600,
    height: 1.0,
  );

  // ── Navigation ─────────────────────────────────────────────
  static TextStyle get navLabel => _baseAmiri.copyWith(
    fontSize: 11,
    fontWeight: FontWeight.w600,
  );

  // ── Rank ───────────────────────────────────────────────────
  static TextStyle get rankNumber => _baseInter.copyWith(
    fontSize: 13,
    fontWeight: FontWeight.w700,
  );

  static TextStyle get rankName => _baseInter.copyWith(
    fontSize: 13,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
  );

  static TextStyle get rankPoints => _baseInter.copyWith(
    fontSize: 14,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
  );
}
