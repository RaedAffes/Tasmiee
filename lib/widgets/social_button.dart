import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_colors.dart';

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
              style: GoogleFonts.amiri(
                fontSize: 16,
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
          backgroundColor: AppColors.card,
          foregroundColor: AppColors.textPrimary,
          elevation: 0,
          side: const BorderSide(color: Color(0xFFE2E2E2), width: 1.5),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        );
      case SocialButtonType.email:
        return ElevatedButton.styleFrom(
          backgroundColor: AppColors.primaryDark,
          foregroundColor: Colors.white,
          elevation: 0,
          shadowColor: AppColors.primaryDark.withValues(alpha: 0.3),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        );
    }
  }

  Color get _textColor {
    switch (type) {
      case SocialButtonType.google:
        return AppColors.primary;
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
