import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/auth_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_ui.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  Future<String> _loadStoredName() async {
    final auth = AuthService();
    final user = auth.currentUser;
    if (user == null) return '';
    try {
      final doc = await FirebaseFirestore.instance.collection('users').doc(user.uid).get();
      final stored = doc.data()?['name'] as String?;
      if (stored != null && stored.isNotEmpty && stored != 'مستخدم') return stored;
    } catch (_) {}
    return user.displayName ?? '';
  }

  @override
  Widget build(BuildContext context) {
    final auth = AuthService();
    final user = auth.currentUser;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: FutureBuilder<String>(
              future: _loadStoredName(),
              builder: (context, snap) {
                final name = snap.data?.isNotEmpty == true ? snap.data! : 'طالب';
                return Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 80,
                      height: 80,
                      decoration: AppUI.chip(
                        color: AppColors.primary,
                        borderColor: AppColors.border,
                        radius: 20,
                      ),
                      child: Center(
                        child: name.isNotEmpty
                            ? Text(
                                name[0].toUpperCase(),
                                style: GoogleFonts.cairo(
                                  fontSize: 36,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.textPrimary,
                                ),
                              )
                            : const Icon(
                                Icons.person_outline_rounded,
                                size: 40,
                                color: AppColors.textPrimary,
                              ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      'مرحباً، $name',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.cairo(
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      user?.email ?? '',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.cairo(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 48),
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton(
                        onPressed: () async {
                          await auth.signOut();
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.surface,
                          foregroundColor: AppColors.textPrimary,
                          elevation: 0,
                          side: const BorderSide(color: AppColors.border, width: AppUI.borderWidth),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: Text(
                          'تسجيل الخروج',
                          style: GoogleFonts.cairo(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
