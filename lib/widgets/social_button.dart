import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_colors.dart';
import '../theme/app_ui.dart';

enum SocialButtonType { google, email }

class SocialButton extends StatelessWidget {
  final SocialButtonType type;
  final VoidCallback onPressed;

  const SocialButton({
    super.key,
    required this.type,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: ElevatedButton(
        onPressed: onPressed,
        style: _buttonStyle(),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (type != SocialButtonType.email) ...[
              _buildIcon(),
              const SizedBox(width: 12),
            ],
            Text(
              _label,
              style: GoogleFonts.cairo(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: _textColor,
              ),
            ),
          ],
        ),
      ),
    );
  }

  ButtonStyle _buttonStyle() {
    switch (type) {
      case SocialButtonType.google:
        return ElevatedButton.styleFrom(
          backgroundColor: AppColors.surface,
          foregroundColor: const Color(0xFF1E3A8A),
          elevation: 0,
          side: const BorderSide(color: AppColors.border, width: AppUI.borderWidth),
          shadowColor: AppUI.shadowInk,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        );
      case SocialButtonType.email:
        return ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.textPrimary,
          elevation: 0,
          side: const BorderSide(color: AppColors.border, width: AppUI.borderWidth),
          shadowColor: AppUI.shadowInk,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        );
    }
  }

  Color get _textColor {
    switch (type) {
      case SocialButtonType.google:
        return AppColors.textPrimary;
      case SocialButtonType.email:
        return AppColors.textPrimary;
    }
  }

  String get _label {
    switch (type) {
      case SocialButtonType.google:
        return 'المتابعة بحساب جوجل';
      case SocialButtonType.email:
        return 'المتابعة بالبريد الإلكتروني';
    }
  }

  Widget _buildIcon() {
    switch (type) {
      case SocialButtonType.google:
        return _GoogleIcon();
      case SocialButtonType.email:
        return const SizedBox.shrink();
    }
  }
}

class _GoogleIcon extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Image.asset(
      'assets/google_logo.png',
      width: 20,
      height: 20,
    );
  }
}
