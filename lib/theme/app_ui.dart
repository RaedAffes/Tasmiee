import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

/// Formats a count that may include halves (e.g. 0.5, 4.5, 8.5), dropping
/// the trailing ".0" for whole numbers.
String formatNum(num value) {
  if (value is int) return value.toString();
  return value % 1 == 0 ? value.round().toString() : value.toString();
}

/// Shared neo-brutalism chrome: thick ink borders + hard offset shadows.
class AppUI {
  AppUI._();

  static const double borderWidth = 2;
  static const double cardRadius = 12;
  static const double buttonRadius = 10;
  static const EdgeInsets cardPadding = EdgeInsets.all(16);

  static const Color shadowInk = Color(0x401F1B14);
  static const Offset shadowOffset = Offset(0, 4);

  /// Hard (no-blur) shadow helper.
  static BoxShadow hardShadow({
    Color color = shadowInk,
    Offset offset = const Offset(0, 4),
  }) =>
      BoxShadow(color: color, offset: offset, blurRadius: 0, spreadRadius: 0);

  /// Standard bordered card decoration with a hard offset shadow.
  static BoxDecoration card({
    Color? color,
    Color borderColor = AppColors.border,
    double radius = cardRadius,
    Offset shadowOffset = const Offset(0, 4),
    Color? shadowColor,
  }) =>
      BoxDecoration(
        color: color ?? AppColors.surface,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: borderColor, width: borderWidth),
        boxShadow: [
          hardShadow(color: shadowColor ?? shadowInk, offset: shadowOffset),
        ],
      );

  /// Neo-brutalism button fill (thick border + hard shadow that "presses down").
  static BoxDecoration button({
    Color color = AppColors.primary,
    Color borderColor = AppColors.border,
    double radius = buttonRadius,
    bool pressed = false,
  }) =>
      BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: borderColor, width: borderWidth),
        boxShadow: [
          hardShadow(
            offset: pressed ? const Offset(0, 1) : const Offset(0, 3),
          ),
        ],
      );

  /// Thin bordered chip (no shadow).
  static BoxDecoration chip({
    Color color = AppColors.surface,
    Color borderColor = AppColors.border,
    double radius = 8,
  }) =>
      BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: borderColor, width: borderWidth),
      );

  /// Neo-brutalist section header: bold ink title flanked by ink lines.
  static Widget sectionHeader(String title, {double fontSize = 17}) {
    return Row(
      children: [
        Expanded(child: Container(height: 2, color: AppColors.border)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Text(
            title,
            style: GoogleFonts.cairo(
              fontSize: fontSize,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
            ),
          ),
        ),
        Expanded(child: Container(height: 2, color: AppColors.border)),
      ],
    );
  }
}
