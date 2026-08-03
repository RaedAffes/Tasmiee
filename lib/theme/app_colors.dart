import 'package:flutter/material.dart';

/// Neo-brutalism palette: cream background, warm-white surface,
/// near-black ink, one amber accent. Minimum colors, flat + bordered.
class AppColors {
  AppColors._();

  // ── Background ─────────────────────────────────────────────
  static const Color background = Color(0xFFF7F1E8);
  static const Color surface = Color(0xFFFFFDF8);
  static const Color warmSection = Color(0xFFFFF3DD);

  // ── Primary Amber ──────────────────────────────────────────
  static const Color primary = Color(0xFFD97706);
  static const Color primaryDark = Color(0xFFB45309);
  static const Color primaryLight = Color(0xFFFDE9C9);
  static const Color primarySoft = Color(0xFFFFF3DD);
  static const Color primaryUltraLight = Color(0xFFFFFAF0);

  // ── Sage (legacy — kept for compatibility) ─────────────────
  static const Color sage = Color(0xFF7FB08A);
  static const Color sageLight = Color(0xFFE7F2E9);

  // ── Accent ─────────────────────────────────────────────────
  static const Color accent = Color(0xFFD97706);
  static const Color accentDark = Color(0xFFB45309);

  // ── Neo-brutalism accent fills ─────────────────────────────
  static const Color blue = Color(0xFF2563EB);
  static const Color blueDark = Color(0xFF1E40AF);
  static const Color blueLight = Color(0xFFDBEAFE);
  static const Color yellow = Color(0xFFFBBF24);
  static const Color yellowDark = Color(0xFFB45309);
  static const Color yellowDeep = Color(0xFFCA8A04);
  static const Color yellowLight = Color(0xFFFEF3C7);

  // ── Semantic Colors ────────────────────────────────────────
  static const Color success = Color(0xFF3E8A54);
  static const Color warning = Color(0xFFD97706);
  static const Color error = Color(0xFFB3402F);

  // ── Neutral / Text ─────────────────────────────────────────
  static const Color textPrimary = Color(0xFF201A12);
  static const Color textSecondary = Color(0xFF4E4436);
  static const Color textDisabled = Color(0xFFA79C8C);

  // ── On-color text (drawn on top of accent fills) ───────────
  static const Color onPrimary = Color(0xFF201A12);
  static const Color onPrimaryDark = Color(0xFFFFF9EF);
  static const Color onSuccess = Color(0xFFFFFDF8);
  static const Color onError = Color(0xFFFFFDF8);
  static const Color onInk = Color(0xFFF7F1E8);

  // ── Borders ────────────────────────────────────────────────
  static const Color border = Color(0xFF201A12);
  static const Color borderLight = Color(0xFFE7DFD0);

  // ── Beige (legacy) ─────────────────────────────────────────
  static const Color beige = Color(0xFFF7F1E8);
  static const Color beigeDark = Color(0xFFE8DFD0);

  // ── Scheduling ─────────────────────────────────────────────
  static const Color available = Color(0xFFFFFDF8);
  static const Color availableText = Color(0xFF201A12);
  static const Color selected = Color(0xFFD97706);
  static const Color selectedText = Color(0xFF201A12);
  static const Color booked = Color(0xFFEDE6D8);
  static const Color bookedText = Color(0xFF8A7F6E);
  static const Color disabled = Color(0xFFE7E0D4);
  static const Color pendingOrange = Color(0xFFA8571F);
  static const Color pendingOrangeLight = Color(0xFFFFF1DC);
  static const Color confirmedGreen = Color(0xFF3E8A54);
  static const Color confirmedGreenLight = Color(0xFFE7F2E9);

  // ── Notification ───────────────────────────────────────────
  static const Color notifRed = Color(0xFFFF3B30);

  // ── Rank badges (legacy) ───────────────────────────────────
  static const Color gold = Color(0xFFD4AF37);
  static const Color silver = Color(0xFFC0C0C0);
  static const Color bronze = Color(0xFFCD7F32);
}
