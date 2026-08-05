import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/schedule_model.dart';
import '../services/firestore_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_ui.dart';
import 'paper_calendar.dart';
import 'premium_widgets.dart';

String _formatDate(DateTime d) => '${d.day} ${monthsAr[d.month - 1]} ${d.year}';

String _timeRange(String time) {
  final h = int.parse(time.split(':')[0]);
  final next = h == 23 ? 0 : h + 1;
  return '$next-$h';
}

/// Lets the عارض record how many successful أحزاب the مسمع completed in an
/// accepted meeting. Shared by the achievements page and the pending-action
/// banner on the schedule page.
Future<void> showPartiesDialog(
  BuildContext context,
  FirestoreService service,
  ScheduleModel s, {
  required String testerName,
}) async {
  var count = s.successfulParties;
  var saving = false;
  await showDialog<void>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setDlgState) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: const BorderSide(color: AppColors.border, width: AppUI.borderWidth),
          ),
          backgroundColor: AppColors.surface,
          title: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.headphones_rounded, size: 22, color: AppColors.primary),
              const SizedBox(width: 10),
              Text('تقييم المسمع', textAlign: TextAlign.center, style: GoogleFonts.cairo(
                fontSize: 19, fontWeight: FontWeight.w800, color: AppColors.textPrimary)),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: BoxDecoration(
                  color: AppColors.primarySoft,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.border, width: AppUI.borderWidth),
                ),
                child: Column(
                  children: [
                    Text('${_formatDate(s.date)} — ${_timeRange(s.startTime)} — ${s.classroom}',
                      textAlign: TextAlign.center, style: GoogleFonts.cairo(
                        fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
                    const SizedBox(height: 3),
                    Text('المسمع: $testerName', textAlign: TextAlign.center, style: GoogleFonts.cairo(
                      fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: AppColors.pendingOrangeLight,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.border, width: AppUI.borderWidth),
                ),
                child: Row(
                  children: [
                    Icon(Icons.info_outline_rounded, size: 18, color: AppColors.pendingOrange),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text('الحزب الناجح هو الذي لم يتجاوز 10 اشعارات',
                        style: GoogleFonts.cairo(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.pendingOrange)),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              Text('عدد الأحزاب الناجحة', style: GoogleFonts.cairo(
                fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _buildStepperButton(
                    icon: Icons.remove_rounded,
                    onTap: count > 0 ? () => setDlgState(() => count -= 0.5) : null,
                  ),
                  SizedBox(
                    width: 110,
                    child: Center(
                      child: Text(formatNum(count), style: GoogleFonts.cairo(
                        fontSize: 40, fontWeight: FontWeight.w800, color: AppColors.primary, height: 1)),
                    ),
                  ),
                  _buildStepperButton(
                    icon: Icons.add_rounded,
                    onTap: count < 99 ? () => setDlgState(() => count += 0.5) : null,
                  ),
                ],
              ),
            ],
          ),
          actionsPadding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
          actions: [
            Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 48,
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(ctx),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.textSecondary,
                        side: BorderSide(color: AppColors.border, width: AppUI.borderWidth),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: Text('إلغاء', style: GoogleFonts.cairo(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: SizedBox(
                    height: 48,
                    child: ElevatedButton(
                      onPressed: saving
                          ? null
                          : () async {
                              setDlgState(() => saving = true);
                              await service.updateSuccessfulParties(s.id, count);
                              if (ctx.mounted) {
                                Navigator.pop(ctx);
                                PremiumSnackbar.show(ctx, 'تم تسجيل الأحزاب الناجحة');
                              }
                            },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: AppColors.textPrimary,
                        elevation: 0,
                        side: const BorderSide(color: AppColors.border, width: AppUI.borderWidth),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: saving
                          ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.textPrimary))
                          : Text('حفظ', style: GoogleFonts.cairo(fontSize: 15, fontWeight: FontWeight.w800, color: AppColors.textPrimary)),
                    ),
                  ),
                ),
              ],
            ),
          ],
        );
      },
    ),
  );
}

Widget _buildStepperButton({required IconData icon, required VoidCallback? onTap}) {
  final enabled = onTap != null;
  return GestureDetector(
    onTap: onTap,
    child: Container(
      width: 52, height: 52,
      decoration: BoxDecoration(
        color: enabled ? AppColors.primary : AppColors.disabled,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border, width: AppUI.borderWidth),
        boxShadow: enabled ? [AppUI.hardShadow(offset: const Offset(3, 3))] : null,
      ),
      child: Icon(icon, size: 26, color: enabled ? AppColors.surface : AppColors.textDisabled),
    ),
  );
}
