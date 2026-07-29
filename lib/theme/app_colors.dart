import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Background
  static const Color background = Color(0xFFFAFBFA);
  static const Color surface = Color(0xFFFFFFFF);

  // Primary - Blue
  static const Color primary = Color(0xFF4EA3FF);
  static const Color primaryLight = Color(0xFFDCEEFF);
  static const Color primaryDark = Color(0xFF2B7FE0);

  // Accent - Amber
  static const Color accent = Color(0xFFF59E0B);

  // Text
  static const Color textPrimary = Color(0xFF1E293B);
  static const Color textSecondary = Color(0xFF64748B);
  static const Color textDisabled = Color(0xFF94A3B8);

  // Borders
  static const Color border = Color(0xFFE8ECEF);

  // Status
  static const Color error = Color(0xFFD9534F);
  static const Color success = Color(0xFF4EA3FF);

  // Scheduling colors (legacy, kept for compatibility)
  static const Color available = Color(0xFFDCEEFF);
  static const Color availableText = Color(0xFF4EA3FF);
  static const Color selected = Color(0xFFDCFCE7);
  static const Color selectedText = Color(0xFF166534);
  static const Color booked = Color(0xFFF3F4F6);
  static const Color bookedText = Color(0xFF64748B);
  static const Color disabled = Color(0xFFF3F4F6);

  // New scheduling colors
  static const Color pendingOrange = Color(0xFFC8763E);
  static const Color pendingOrangeLight = Color(0xFFFFF4E8);
  static const Color confirmedGreen = Color(0xFF238B45);
  static const Color confirmedGreenLight = Color(0xFFE6F5EA);

  // Rank badges
  static const Color gold = Color(0xFFFFD700);
  static const Color silver = Color(0xFFC0C0C0);
  static const Color bronze = Color(0xFFCD7F32);
}
