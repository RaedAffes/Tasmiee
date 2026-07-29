import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';
import '../services/competition_service.dart';
import '../models/competition_model.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../widgets/premium_widgets.dart';
import '../widgets/paper_calendar.dart';

class AccountPage extends StatefulWidget {
  final bool isAdmin;
  final CompetitionModel? activeComp;
  final CompetitionService compService;
  final String? appTitle;

  const AccountPage({
    super.key,
    required this.isAdmin,
    this.activeComp,
    required this.compService,
    this.appTitle,
  });

  @override
  State<AccountPage> createState() => _AccountPageState();
}

class _AccountPageState extends State<AccountPage> {
  final _auth = AuthService();

  @override
  Widget build(BuildContext context) {
    final user = _auth.currentUser;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('الحساب', style: AppTextStyles.pageTitle),
              const SizedBox(height: 24),
              _buildProfileCard(user),
              const SizedBox(height: 24),
              if (widget.isAdmin) ...[
                _buildAdminPanel(user),
                const SizedBox(height: 24),
              ],
              _buildResetTile(context, _auth, user),
              const SizedBox(height: 24),
              PremiumButton(
                label: 'تسجيل الخروج',
                onPressed: () async {
                  final confirmed = await PremiumDialog.show(
                    context,
                    title: 'تسجيل الخروج',
                    message: 'هل أنت متأكد من تسجيل الخروج؟',
                    confirmLabel: 'تسجيل الخروج',
                    confirmColor: AppColors.error,
                  );
                  if (confirmed == true) {
                    await _auth.signOut();
                  }
                },
                backgroundColor: AppColors.error,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProfileCard(dynamic user) {
    final name = user?.displayName ?? 'مستخدم';
    final email = user?.email ?? '';
    final initial = name.isNotEmpty ? name[0].toUpperCase() : '👤';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 24, offset: const Offset(0, 10)),
        ],
      ),
      child: Column(
        children: [
          Container(
            width: 80, height: 80,
            decoration: BoxDecoration(
              color: AppColors.primaryLight,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Center(child: Text(initial,
                style: GoogleFonts.amiri(fontSize: 32, fontWeight: FontWeight.w700, color: AppColors.primary))),
          ),
          const SizedBox(height: 16),
          Text(name, style: AppTextStyles.profileName),
          const SizedBox(height: 4),
          Text(email, style: AppTextStyles.profileEmail),
          if (widget.isAdmin) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.primaryLight,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text('مدير', style: GoogleFonts.amiri(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.primary)),
            ),
          ],
        ],
      ),
    );
  }

  // ── Admin Panel ────────────────────────────────────────────────

  Widget _buildAdminPanel(dynamic user) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 24, offset: const Offset(0, 10)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(Icons.admin_panel_settings_rounded, size: 18, color: AppColors.primary),
              ),
              const SizedBox(width: 10),
              Text('لوحة التحكم', style: GoogleFonts.amiri(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
            ],
          ),
          const SizedBox(height: 16),
          _buildSettingTile(
            icon: Icons.emoji_events_rounded,
            title: widget.activeComp?.isActive == true ? 'إدارة المسابقة' : 'إنشاء مسابقة جديدة',
            subtitle: widget.activeComp != null ? widget.activeComp!.title : 'لم يتم إنشاء مسابقة بعد',
            onTap: _showCompetitionEditor,
          ),
          const Divider(height: 1, color: AppColors.border),
          _buildSettingTile(
            icon: Icons.people_rounded,
            title: 'قائمة المستخدمين',
            subtitle: 'عرض جميع المستخدمين المسجلين',
            onTap: _showUsersList,
          ),
          const Divider(height: 1, color: AppColors.border),
          _buildSettingTile(
            icon: Icons.block_rounded,
            title: 'منع أوقات',
            subtitle: 'حظر وقت معين في التقويم',
            onTap: _showBlockSlotDialog,
          ),
        ],
      ),
    );
  }

  void _showCompetitionEditor() {
    final existingComp = widget.activeComp;
    final titleCtrl = TextEditingController(text: existingComp?.title ?? '');
    DateTime startDate = existingComp?.startDate ?? DateTime.now();
    DateTime endDate = existingComp?.endDate ?? DateTime.now().add(const Duration(days: 7));

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDlgState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text(existingComp != null ? 'إدارة المسابقة' : 'إنشاء مسابقة جديدة',
            style: GoogleFonts.amiri(fontSize: 18, fontWeight: FontWeight.w700)),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _compField(titleCtrl, 'عنوان المسابقة'),
                const SizedBox(height: 16),
                _dateField(ctx, setDlgState, 'تاريخ البداية', startDate, (d) => startDate = d),
                const SizedBox(height: 12),
                _dateField(ctx, setDlgState, 'تاريخ النهاية', endDate, (d) => endDate = d),
                if (existingComp != null) ...[
                  const SizedBox(height: 16),
                  _compAction(existingComp.isActive ? 'إنهاء المسابقة' : 'تفعيل', () {
                    if (existingComp.isActive) {
                      widget.compService.endCompetitionAndSaveRanking(existingComp.id);
                    } else {
                      widget.compService.toggleCompetition(existingComp.id, true);
                    }
                    Navigator.pop(ctx);
                  }, existingComp.isActive ? AppColors.error : AppColors.confirmedGreen),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text('إلغاء', style: GoogleFonts.amiri(color: AppColors.textSecondary)),
            ),
            ElevatedButton(
              onPressed: () async {
                final title = titleCtrl.text.trim();
                if (title.isEmpty) {
                  PremiumSnackbar.show(ctx, 'يرجى إدخال عنوان المسابقة', isError: true);
                  return;
                }
                if (!endDate.isAfter(startDate)) {
                  PremiumSnackbar.show(ctx, 'تاريخ النهاية يجب أن يكون بعد تاريخ البداية', isError: true);
                  return;
                }
                try {
                  if (existingComp != null) {
                    await widget.compService.updateCompetition(
                      existingComp.id,
                      title: title,
                      startDate: startDate,
                      endDate: endDate,
                    );
                  } else {
                    await widget.compService.createCompetition(
                      title: title, startDate: startDate, endDate: endDate, deadline: endDate,
                    );
                  }
                  if (ctx.mounted) Navigator.pop(ctx);
                } catch (e) {
                  if (ctx.mounted) PremiumSnackbar.show(ctx, 'فشل حفظ المسابقة: $e', isError: true);
                }
              },
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
              child: Text(existingComp != null ? 'حفظ' : 'إنشاء', style: GoogleFonts.amiri(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _dateField(BuildContext ctx, void Function(void Function()) setDlgState, String label, DateTime current, void Function(DateTime) onPicked) {
    return InkWell(
      onTap: () {
        Navigator.of(ctx).push(PaperCalendarRoute(
          selectedDay: current.day,
          selectedMonth: current.month,
          selectedYear: current.year,
          pickerMonth: current.month,
          pickerYear: current.year,
          onDayPicked: (picked) {
            onPicked(picked);
            setDlgState(() {});
          },
        ));
      },
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.border),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Icon(Icons.calendar_today_rounded, size: 16, color: AppColors.primary),
            const SizedBox(width: 8),
            Text(label, style: GoogleFonts.amiri(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textSecondary)),
            const Spacer(),
            Text('${current.day}/${current.month}/${current.year}',
              style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
          ],
        ),
      ),
    );
  }

  Widget _compField(TextEditingController ctrl, String hint) {
    return TextField(
      controller: ctrl,
      textAlign: TextAlign.right,
      decoration: InputDecoration(
        hintText: hint,
        hintTextDirection: TextDirection.rtl,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      ),
    );
  }

  Widget _compAction(String label, VoidCallback onTap, Color color) {
    return ElevatedButton(
      onPressed: onTap,
      style: ElevatedButton.styleFrom(
        backgroundColor: color.withValues(alpha: 0.15),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      ),
      child: Text(label, style: GoogleFonts.amiri(fontSize: 12, fontWeight: FontWeight.w600, color: color)),
    );
  }

  void _showUsersList() async {
    List<Map<String, dynamic>> users = await widget.compService.getAllUsers();
    if (!mounted) return;
    final currentUid = _auth.currentUser!.uid;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDlgState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Row(
            children: [
              Icon(Icons.people_rounded, size: 20, color: AppColors.primary),
              const SizedBox(width: 8),
              Text('المستخدمين (${users.length})', style: GoogleFonts.amiri(fontSize: 16, fontWeight: FontWeight.w700)),
            ],
          ),
          content: SizedBox(
            width: double.maxFinite,
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: users.length,
              itemBuilder: (_, i) {
                final u = users[i];
                final uid = u['uid'] as String;
                final name = u['name'] as String? ?? 'مستخدم';
                final email = u['email'] as String? ?? '';
                final role = (u['role'] as String?) ?? 'user';
                final isAdmin = role == 'admin';

                return ListTile(
                  leading: CircleAvatar(
                    backgroundColor: isAdmin ? AppColors.primary : AppColors.primaryLight,
                    child: Text(name.isNotEmpty ? name[0].toUpperCase() : '?',
                      style: GoogleFonts.amiri(fontWeight: FontWeight.w700, color: isAdmin ? Colors.white : AppColors.primary)),
                  ),
                  title: Row(
                    children: [
                      Expanded(child: Text(name, style: GoogleFonts.amiri(fontSize: 14, fontWeight: FontWeight.w600))),
                      if (isAdmin)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppColors.primary,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text('مدير', style: GoogleFonts.amiri(fontSize: 10, fontWeight: FontWeight.w700, color: Colors.white)),
                        ),
                    ],
                  ),
                  subtitle: Text(email, style: GoogleFonts.inter(fontSize: 12, color: AppColors.textSecondary)),
                  trailing: uid == currentUid
                      ? null
                      : TextButton(
                          onPressed: () async {
                            await widget.compService.setUserRole(uid, isAdmin ? 'user' : 'admin');
                            users = await widget.compService.getAllUsers();
                            setDlgState(() {});
                          },
                          child: Text(isAdmin ? 'إزالة' : 'مدير',
                            style: GoogleFonts.amiri(fontSize: 12, fontWeight: FontWeight.w600,
                              color: isAdmin ? AppColors.error : AppColors.primary)),
                        ),
                );
              },
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text('إغلاق', style: GoogleFonts.amiri(color: AppColors.primary)),
            ),
          ],
        ),
      ),
    );
  }

  void _showBlockSlotDialog() {
    final firestore = FirestoreService();
    DateTime weekStart = _getWeekStart(DateTime.now());
    int selectedPage = DateTime.now().weekday - 1;
    final blockedStatus = <String, bool>{};
    var _saving = false;

    final classrooms = ['قاعة 1', 'قاعة 2', 'قاعة 3'];
    final hours = ['04:00','05:00','06:00','07:00','08:00','09:00','10:00','11:00','12:00','13:00','14:00','15:00','16:00','17:00','18:00','19:00','20:00','21:00','22:00','23:00'];
    final dayNames = ['الاثنين', 'الثلاثاء', 'الأربعاء', 'الخميس', 'الجمعة', 'السبت', 'الأحد'];

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDlgState) {
          String timeToRange(String time) {
            final h = int.parse(time.split(':')[0]);
            final next = h == 23 ? 0 : h + 1;
            return '$next-$h';
          }

          Widget buildBlockCell(DateTime date, String time, String classroom) {
            final key = '${date.millisecondsSinceEpoch}|$time|$classroom';
            final isBlocked = blockedStatus[key] ?? false;

            return GestureDetector(
              onTap: () {
                blockedStatus[key] = !isBlocked;
                setDlgState(() {});
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                height: 32,
                decoration: BoxDecoration(
                  color: isBlocked ? const Color(0xFF2D2D2D) : Colors.transparent,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(
                    color: isBlocked ? const Color(0xFF1A1A1A) : AppColors.border.withValues(alpha: 0.3),
                    width: 1,
                  ),
                ),
                child: isBlocked
                    ? Center(child: Icon(Icons.block_rounded, size: 12, color: Colors.white.withValues(alpha: 0.5)))
                    : Center(child: Icon(Icons.add_rounded, size: 14, color: AppColors.textDisabled)),
              ),
            );
          }

          return Dialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
            insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(Icons.block_rounded, size: 18, color: AppColors.primary),
                      ),
                      const SizedBox(width: 10),
                      Text('منع أوقات', style: GoogleFonts.amiri(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                      const Spacer(),
                      GestureDetector(
                        onTap: () => Navigator.pop(ctx),
                        child: Icon(Icons.close_rounded, size: 22, color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                ),
                SizedBox(
                  height: 38,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    shrinkWrap: true,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: 7,
                    itemBuilder: (context, index) {
                      final page = index;
                      final isSelected = page == selectedPage;
                      return GestureDetector(
                        onTap: () => setDlgState(() => selectedPage = page),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          margin: const EdgeInsets.symmetric(horizontal: 3),
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                          decoration: BoxDecoration(
                            color: isSelected ? AppColors.primary : AppColors.surface,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: isSelected ? AppColors.primary : AppColors.border, width: 1.5),
                          ),
                          child: Text(dayNames[index],
                            style: GoogleFonts.amiri(fontSize: 12, fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                              color: isSelected ? Colors.white : AppColors.textPrimary)),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children: [
                      const SizedBox(width: 56),
                      ...classrooms.map((c) => Expanded(
                        child: Center(child: Text(c, style: GoogleFonts.amiri(
                          fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.textPrimary))),
                      )),
                    ],
                  ),
                ),
                const Divider(height: 1, color: AppColors.border),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  constraints: const BoxConstraints(maxHeight: 360),
                  child: ListView.builder(
                    shrinkWrap: true,
                    itemCount: hours.length,
                    itemBuilder: (_, i) {
                      final date = weekStart.add(Duration(days: selectedPage));
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 2),
                        child: Row(
                          children: [
                            SizedBox(
                              width: 56,
                              child: Text(timeToRange(hours[i]),
                                style: GoogleFonts.inter(fontSize: 10, fontWeight: FontWeight.w600, color: AppColors.textSecondary),
                                textAlign: TextAlign.center),
                            ),
                            ...classrooms.map((c) => Expanded(
                              child: Padding(
                                padding: EdgeInsets.only(left: c != classrooms.last ? 4 : 0),
                                child: buildBlockCell(date, hours[i], c),
                              ),
                            )),
                          ],
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 8),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextButton(
                          onPressed: () => Navigator.pop(ctx),
                          style: TextButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          child: Text('إلغاء', style: GoogleFonts.amiri(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textSecondary)),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        flex: 2,
                        child: ElevatedButton(
                          onPressed: _saving ? null : () async {
                            if (blockedStatus.isEmpty) {
                              PremiumSnackbar.show(ctx, 'لم يتم تغيير أي وقت', isError: true);
                              return;
                            }
                            setDlgState(() => _saving = true);
                            try {
                              final futures = <Future<void>>[];
                              for (final entry in blockedStatus.entries) {
                                final parts = entry.key.split('|');
                                final date = DateTime.fromMillisecondsSinceEpoch(int.parse(parts[0]));
                                final time = parts[1];
                                final classroom = parts[2];
                                if (entry.value) {
                                  final h = int.parse(time.split(':')[0]);
                                  final nextH = h == 23 ? 0 : h + 1;
                                  futures.add(firestore.blockSlot(
                                    date: date, startTime: time,
                                    endTime: '${nextH.toString().padLeft(2, '0')}:00',
                                    classroom: classroom, adminId: _auth.currentUser!.uid,
                                  ));
                                } else {
                                  futures.add(firestore.unblockSlot(date, time, classroom));
                                }
                              }
                              await Future.wait(futures);
                              if (ctx.mounted) {
                                PremiumSnackbar.show(ctx, 'تم الحفظ بنجاح');
                                Navigator.pop(ctx);
                              }
                            } catch (e) {
                              setDlgState(() => _saving = false);
                              if (ctx.mounted) {
                                PremiumSnackbar.show(ctx, 'فشل الحفظ: $e', isError: true);
                              }
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          child: _saving
                              ? SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                              : Text('حفظ', style: GoogleFonts.amiri(fontSize: 14, fontWeight: FontWeight.w700, color: Colors.white)),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _applyBlockedSlots(FirestoreService firestore, Map<String, bool> blockedStatus) {
    for (final entry in blockedStatus.entries) {
      final parts = entry.key.split('|');
      final date = DateTime.fromMillisecondsSinceEpoch(int.parse(parts[0]));
      final time = parts[1];
      final classroom = parts[2];
      if (entry.value) {
        final h = int.parse(time.split(':')[0]);
        final nextH = h == 23 ? 0 : h + 1;
        firestore.blockSlot(
          date: date, startTime: time,
          endTime: '${nextH.toString().padLeft(2, '0')}:00',
          classroom: classroom, adminId: _auth.currentUser!.uid,
        );
      } else {
        firestore.unblockSlot(date, time, classroom);
      }
    }
  }

  DateTime _getWeekStart(DateTime date) {
    final d = date.toUtc();
    final weekday = d.weekday;
    return DateTime.utc(d.year, d.month, d.day - (weekday - 1));
  }

  // ── Shared ─────────────────────────────────────────────────────

  Widget _buildResetTile(BuildContext context, AuthService auth, dynamic user) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 24, offset: const Offset(0, 10)),
        ],
      ),
      child: _buildSettingTile(
        icon: Icons.lock_outline_rounded,
        title: 'إعادة تعيين كلمة المرور',
        subtitle: 'إرسال رابط إعادة التعيين إلى بريدك الإلكتروني',
        onTap: () async {
          final confirmed = await PremiumDialog.show(
            context,
            title: 'إعادة تعيين كلمة المرور',
            message: 'سيتم إرسال رابط إعادة تعيين كلمة المرور إلى ${user?.email ?? "بريدك الإلكتروني"}',
            confirmLabel: 'إرسال',
          );
          if (confirmed == true && user?.email != null) {
            await auth.resetPassword(user!.email!);
            if (context.mounted) {
              PremiumSnackbar.show(context, 'تم إرسال رابط إعادة التعيين');
            }
          }
        },
      ),
    );
  }

  Widget _buildSettingTile({
    required IconData icon,
    required String title,
    required String subtitle,
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Container(
              width: 40, height: 40,
              decoration: BoxDecoration(
                color: AppColors.primaryLight,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, size: 20, color: AppColors.primary),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: GoogleFonts.amiri(fontSize: 15, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
                  const SizedBox(height: 2),
                  Text(subtitle, style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.textSecondary)),
                ],
              ),
            ),
            Icon(Icons.chevron_left_rounded, color: AppColors.textSecondary, size: 20),
          ],
        ),
      ),
    );
  }
}
