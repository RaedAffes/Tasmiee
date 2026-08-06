import 'dart:math';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter/foundation.dart';
import '../../services/auth_service.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_ui.dart';
import '../../widgets/app_logo.dart';
import '../../widgets/social_button.dart';
import '../../widgets/showcase_animation.dart';
import 'signup_page.dart';

const _primary = AppColors.primary;

class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final w = constraints.maxWidth;
            final h = constraints.maxHeight;
            final isDesktop = w >= 900;

            return Column(
              children: [
                _NavBar(isDesktop: isDesktop),
                Expanded(
                  child: isDesktop
                      ? _DesktopLayout(width: w, height: h)
                      : _MobileLayout(width: w, height: h),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

// ── Navigation Bar ──────────────────────────────────────────────

class _NavBar extends StatelessWidget {
  final bool isDesktop;

  const _NavBar({required this.isDesktop});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: isDesktop ? 64 : 20,
        vertical: 16,
      ),
      child: Row(
        children: [
          const Spacer(),
          Text('Tasmiee', style: GoogleFonts.cairo(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
          const SizedBox(width: 10),
          const AppLogo(size: 32),
        ],
      ),
    );
  }
}

// ── Desktop Layout ──────────────────────────────────────────────

class _DesktopLayout extends StatelessWidget {
  final double width;
  final double height;

  const _DesktopLayout({required this.width, required this.height});

  @override
  Widget build(BuildContext context) {
    final showcaseH = min(height * 0.85, 560.0);

    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: width * 0.06,
        vertical: 32,
      ),
      child: ClipRect(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 5,
              child: SingleChildScrollView(
                clipBehavior: Clip.hardEdge,
                padding: const EdgeInsets.only(bottom: 24),
                child: _LoginContent(width: width),
              ),
            ),
            SizedBox(width: width * 0.05),
            Expanded(
              flex: 4,
              child: ConstrainedBox(
                constraints: BoxConstraints(maxHeight: showcaseH),
                child: const ShowcaseAnimation(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Mobile Layout ───────────────────────────────────────────────

class _MobileLayout extends StatelessWidget {
  final double width;
  final double height;

  const _MobileLayout({required this.width, required this.height});

  @override
  Widget build(BuildContext context) {
    final padding = width * 0.06;
    final showcaseH = min(height * 0.52, 480.0);

    return SingleChildScrollView(
      clipBehavior: Clip.hardEdge,
      padding: EdgeInsets.symmetric(horizontal: padding, vertical: 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _LoginContent(width: width),
          SizedBox(height: height * 0.04),
          SizedBox(
            height: showcaseH,
            width: double.infinity,
            child: const ShowcaseAnimation(),
          ),
          SizedBox(height: height * 0.04),
        ],
      ),
    );
  }
}

// ── Login Content ──────────────────────────────────────────────

class _LoginContent extends StatefulWidget {
  final double width;

  const _LoginContent({required this.width});

  @override
  State<_LoginContent> createState() => _LoginContentState();
}

class _LoginContentState extends State<_LoginContent> {
  final _auth = AuthService();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _loading = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          textAlign: TextAlign.right,
          style: GoogleFonts.cairo(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: AppColors.onError,
          ),
        ),
        backgroundColor: AppColors.error,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: AppColors.border, width: AppUI.borderWidth),
        ),
      ),
    );
  }

  Future<void> _signInWithEmail() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text;

    if (email.isEmpty || password.isEmpty) {
      _showError('يرجى ملء جميع الحقول');
      return;
    }

    setState(() => _loading = true);

    try {
      await _auth.signInWithEmail(email, password);
    } on FirebaseAuthException catch (e) {
      _showError(_auth.getArabicError(e.code));
    } catch (e) {
      _showError('حدث خطأ غير متوقع');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _signInWithGoogle() async {
    setState(() => _loading = true);

    try {
      if (!await _auth.isOnline()) {
        _showError('لا يوجد انترنت');
        return;
      }
      await _auth.signInWithGoogle();
    } on FirebaseAuthException catch (e) {
      debugPrint('Login page FirebaseAuthException: ${e.code}');
      debugPrint('Login page error message: ${e.message}');
      if (_auth.isNetworkError(e)) {
        _showError('لا يوجد انترنت');
        return;
      }
      if (kIsWeb) {
        debugPrint('Login page web platform - this will show in browser console');
      }
      _showError('فشل في الدخول، حاول مرة أخرى');
    } catch (e) {
      debugPrint('Login page catch: $e');
      if (e.toString().contains('تم إلغاء')) return;
      if (_auth.isNetworkError(e)) {
        _showError('لا يوجد انترنت');
        return;
      }
      if (kIsWeb) {
        debugPrint('Login page web platform - please check browser console for error details');
      }
      _showError('حدث خطأ أثناء تسجيل الدخول بجوجل');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _showResetPasswordDialog() {
    final resetController = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppUI.cardRadius),
          side: const BorderSide(color: AppColors.border, width: AppUI.borderWidth),
        ),
        title: Text(
          'إعادة تعيين كلمة المرور',
          textAlign: TextAlign.center,
          style: GoogleFonts.cairo(
            fontSize: 22,
            fontWeight: FontWeight.w800,
            color: AppColors.textPrimary,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'أدخل بريدك الإلكتروني وسنرسل لك رابطاً لإعادة تعيين كلمة المرور',
              textAlign: TextAlign.center,
              style: GoogleFonts.cairo(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: resetController,
              textDirection: TextDirection.rtl,
              textAlign: TextAlign.right,
              keyboardType: TextInputType.emailAddress,
              decoration: InputDecoration(
                hintText: 'البريد الإلكتروني',
                hintStyle: GoogleFonts.cairo(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecondary,
                ),
                filled: true,
                fillColor: AppColors.surface,
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(color: AppColors.borderLight),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(color: AppColors.borderLight),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(color: AppColors.border, width: AppUI.borderWidth),
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(
              'إلغاء',
              style: GoogleFonts.cairo(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () async {
              final email = resetController.text.trim();
              if (email.isEmpty) {
                ScaffoldMessenger.of(ctx).showSnackBar(
                  SnackBar(
                      content: Text(
                        'يرجى إدخال البريد الإلكتروني',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.cairo(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppColors.onError,
                        ),
                      ),
                    backgroundColor: AppColors.error,
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: const BorderSide(color: AppColors.border, width: AppUI.borderWidth),
                    ),
                  ),
                );
                return;
              }

              try {
                await _auth.resetPassword(email);
                if (ctx.mounted) Navigator.pop(ctx);
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        'تم إرسال رابط إعادة التعيين إلى بريدك الإلكتروني',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.cairo(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      backgroundColor: _primary,
                      behavior: SnackBarBehavior.floating,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: const BorderSide(color: AppColors.border, width: AppUI.borderWidth),
                      ),
                    ),
                  );
                }
              } on FirebaseAuthException catch (e) {
                if (ctx.mounted) {
                  ScaffoldMessenger.of(ctx).showSnackBar(
                    SnackBar(
                      content: Text(
                        _auth.getArabicError(e.code),
                        textAlign: TextAlign.center,
                        style: GoogleFonts.cairo(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppColors.onError,
                        ),
                      ),
                      backgroundColor: AppColors.error,
                      behavior: SnackBarBehavior.floating,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: const BorderSide(color: AppColors.border, width: AppUI.borderWidth),
                      ),
                    ),
                  );
                }
              } catch (e) {
                if (ctx.mounted) {
                  ScaffoldMessenger.of(ctx).showSnackBar(
                    SnackBar(
                      content: Text(
                        'حدث خطأ، حاول مرة أخرى',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.cairo(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppColors.onError,
                        ),
                      ),
                      backgroundColor: AppColors.error,
                      behavior: SnackBarBehavior.floating,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: const BorderSide(color: AppColors.border, width: AppUI.borderWidth),
                      ),
                    ),
                  );
                }
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: _primary,
              foregroundColor: AppColors.textPrimary,
              elevation: 0,
              side: const BorderSide(color: AppColors.border, width: AppUI.borderWidth),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: Text(
              'إرسال',
              style: GoogleFonts.cairo(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _goToSignUp() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const SignUpPage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final clampedW = widget.width.clamp(200.0, 600.0);
    final hadithSize = (clampedW * 0.07).clamp(26.0, 40.0);
    final hadithRefSize = (clampedW * 0.028).clamp(11.0, 14.0);
    final subtitleSize = (clampedW * 0.035).clamp(14.0, 18.0);
    final spacing = (clampedW * 0.05).clamp(16.0, 36.0);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          'تَعَاهَدوا القُرْآنَ',
          textAlign: TextAlign.center,
          style: GoogleFonts.arefRuqaa(
            fontSize: hadithSize,
            fontWeight: FontWeight.w700,
            color: AppColors.primary,
            height: 1.8,
            letterSpacing: 2.0,
          ),
        ),
        SizedBox(height: spacing * 1.2),

        _FancyField(
          controller: _emailController,
          hint: 'البريد الإلكتروني',
          icon: Icons.email_rounded,
          subtitleSize: subtitleSize,
          keyboardType: TextInputType.emailAddress,
        ),
        SizedBox(height: spacing * 0.5),

        _FancyField(
          controller: _passwordController,
          hint: 'كلمة المرور',
          icon: Icons.lock_rounded,
          obscure: true,
          subtitleSize: subtitleSize,
        ),
        SizedBox(height: spacing * 0.5),

        Align(
          alignment: Alignment.centerLeft,
          child: GestureDetector(
            onTap: _showResetPasswordDialog,
            child: Text(
              'نسيت كلمة المرور؟',
              style: GoogleFonts.cairo(
                fontSize: (hadithRefSize * 0.95).clamp(12.0, 14.0),
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
        SizedBox(height: spacing),

        SizedBox(
          width: double.infinity,
          height: 52,
          child: ElevatedButton(
            onPressed: _loading ? null : _signInWithEmail,
            style: ElevatedButton.styleFrom(
              backgroundColor: _primary,
              foregroundColor: AppColors.textPrimary,
              disabledBackgroundColor: AppColors.disabled,
              disabledForegroundColor: AppColors.textDisabled,
              elevation: 0,
              side: const BorderSide(color: AppColors.border, width: AppUI.borderWidth),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: _loading
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      color: AppColors.textPrimary,
                    ),
                  )
                : Text(
                    'تسجيل الدخول',
                    style: GoogleFonts.cairo(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                    ),
                  ),
          ),
        ),
        SizedBox(height: spacing * 0.75),

        Row(
          children: [
            const Expanded(child: Divider(color: AppColors.borderLight, thickness: 2)),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                'أو',
                style: GoogleFonts.cairo(
                  fontSize: (hadithRefSize * 0.9).clamp(12.0, 14.0),
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
            const Expanded(child: Divider(color: AppColors.borderLight, thickness: 2)),
          ],
        ),
        SizedBox(height: spacing * 0.75),

        SocialButton(
          type: SocialButtonType.google,
          onPressed: _loading ? () {} : _signInWithGoogle,
        ),
        SizedBox(height: spacing * 0.75),

        GestureDetector(
          onTap: _goToSignUp,
          child: RichText(
            text: TextSpan(
              text: "ليس لديك حساب؟ ",
              style: GoogleFonts.cairo(
                fontSize: (hadithRefSize * 0.95).clamp(12.0, 14.0),
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
              ),
              children: [
                TextSpan(
                  text: 'سجّل الآن',
                  style: GoogleFonts.cairo(
                    fontSize: (hadithRefSize * 0.95).clamp(12.0, 14.0),
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

// ── Fancy Input Field ───────────────────────────────────────────

class _FancyField extends StatefulWidget {
  final TextEditingController controller;
  final String hint;
  final IconData icon;
  final bool obscure;
  final double subtitleSize;
  final TextInputType? keyboardType;

  const _FancyField({
    required this.controller,
    required this.hint,
    required this.icon,
    this.obscure = false,
    required this.subtitleSize,
    this.keyboardType,
  });

  @override
  State<_FancyField> createState() => _FancyFieldState();
}

class _FancyFieldState extends State<_FancyField> {
  late bool _obscured;
  final _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _obscured = widget.obscure;
    _focusNode.addListener(() {
      setState(() {});
    });
  }

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final focused = _focusNode.hasFocus;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOut,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: focused ? _primary : AppColors.borderLight,
          width: AppUI.borderWidth,
        ),
        boxShadow: [
          AppUI.hardShadow(
            offset: focused ? const Offset(0, 3) : const Offset(0, 2),
          ),
        ],
      ),
      child: TextField(
        controller: widget.controller,
        focusNode: _focusNode,
        textDirection: TextDirection.rtl,
        textAlign: TextAlign.right,
        obscureText: _obscured,
        keyboardType: widget.keyboardType,
        decoration: InputDecoration(
          hintText: widget.hint,
          hintStyle: GoogleFonts.cairo(
            fontSize: (widget.subtitleSize * 0.9).clamp(13.0, 16.0),
            fontWeight: FontWeight.w600,
            color: AppColors.textSecondary,
          ),
          suffixIcon: widget.obscure
              ? IconButton(
                  icon: Icon(
                    _obscured
                        ? Icons.visibility_off_rounded
                        : Icons.visibility_rounded,
                    color:
                        focused ? _primary : AppColors.textSecondary,
                    size: 20,
                  ),
                  onPressed: () => setState(() => _obscured = !_obscured),
                )
              : Padding(
                  padding: const EdgeInsets.only(left: 14),
                  child: Icon(
                    widget.icon,
                    color:
                        focused ? _primary : AppColors.textSecondary,
                    size: 20,
                  ),
                ),
          filled: true,
          fillColor: AppColors.surface,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }
}
