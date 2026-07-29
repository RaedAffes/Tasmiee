import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';
import '../services/competition_service.dart';
import '../models/competition_model.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../widgets/premium_widgets.dart';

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
    final photoUrl = user?.photoURL;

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
              image: photoUrl != null && photoUrl.isNotEmpty
                  ? DecorationImage(image: NetworkImage(photoUrl), fit: BoxFit.cover)
                  : null,
            ),
            child: photoUrl == null || photoUrl.isEmpty
                ? Center(child: Text(initial,
                    style: GoogleFonts.amiri(fontSize: 32, fontWeight: FontWeight.w700, color: AppColors.primary)))
                : null,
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
            icon: Icons.title_rounded,
            title: 'عنوان التطبيق',
            subtitle: widget.appTitle ?? 'لا يوجد عنوان',
            onTap: _showTitleEditor,
          ),
          const Divider(height: 1, color: AppColors.border),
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

  void _showTitleEditor() {
    final controller = TextEditingController(text: widget.appTitle ?? '');
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('عنوان التطبيق', style: GoogleFonts.amiri(fontSize: 18, fontWeight: FontWeight.w700)),
        content: TextField(
          controller: controller,
          textAlign: TextAlign.right,
          decoration: InputDecoration(
            hintText: 'أدخل عنوان التطبيق',
            hintTextDirection: TextDirection.rtl,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              widget.compService.deleteTitle();
              Navigator.pop(ctx);
            },
            child: Text('حذف', style: GoogleFonts.amiri(color: AppColors.error)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('إلغاء', style: GoogleFonts.amiri(color: AppColors.textSecondary)),
          ),
          ElevatedButton(
            onPressed: () {
              if (controller.text.trim().isNotEmpty) {
                widget.compService.setTitle(controller.text.trim());
              }
              Navigator.pop(ctx);
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
            child: Text('حفظ', style: GoogleFonts.amiri(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _showCompetitionEditor() {
    final existingComp = widget.activeComp;
    final titleCtrl = TextEditingController(text: existingComp?.title ?? '');
    final startCtrl = TextEditingController(text: existingComp != null ? _formatDate(existingComp.startDate) : '');
    final endCtrl = TextEditingController(text: existingComp != null ? _formatDate(existingComp.endDate) : '');
    final deadlineCtrl = TextEditingController(text: existingComp != null ? _formatDate(existingComp.deadline) : '');

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(existingComp != null ? 'إدارة المسابقة' : 'إنشاء مسابقة جديدة',
          style: GoogleFonts.amiri(fontSize: 18, fontWeight: FontWeight.w700)),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _compField(titleCtrl, 'عنوان المسابقة'),
              const SizedBox(height: 12),
              _compField(startCtrl, 'تاريخ البداية (dd/mm/yyyy)'),
              const SizedBox(height: 12),
              _compField(endCtrl, 'تاريخ النهاية (dd/mm/yyyy)'),
              const SizedBox(height: 12),
              _compField(deadlineCtrl, 'آخر موعد للتسجيل (dd/mm/yyyy)'),
              if (existingComp != null) ...[
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _compAction(existingComp.isActive ? 'إنهاء المسابقة' : 'تفعيل', () {
                      if (existingComp.isActive) {
                        widget.compService.endCompetitionAndSaveRanking(existingComp.id);
                      } else {
                        widget.compService.toggleCompetition(existingComp.id, true);
                      }
                      Navigator.pop(ctx);
                    }, existingComp.isActive ? AppColors.error : AppColors.confirmedGreen),
                    _compAction('تحديث المهلة', () {
                      final deadline = _parseDate(deadlineCtrl.text);
                      if (deadline != null) {
                        widget.compService.updateCompetition(existingComp.id, deadline: deadline);
                        PremiumSnackbar.show(ctx, 'تم التحديث');
                        Navigator.pop(ctx);
                      }
                    }, AppColors.primary),
                  ],
                ),
              ],
            ],
          ),
        ),
        actions: existingComp == null ? [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('إلغاء', style: GoogleFonts.amiri(color: AppColors.textSecondary)),
          ),
          ElevatedButton(
            onPressed: () {
              final title = titleCtrl.text.trim();
              final start = _parseDate(startCtrl.text);
              final end = _parseDate(endCtrl.text);
              final deadline = _parseDate(deadlineCtrl.text);
              if (title.isNotEmpty && start != null && end != null && deadline != null) {
                widget.compService.createCompetition(title: title, startDate: start, endDate: end, deadline: deadline);
                Navigator.pop(ctx);
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
            child: Text('إنشاء', style: GoogleFonts.amiri(color: Colors.white)),
          ),
        ] : null,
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
    final users = await widget.compService.getAllUsers();
    if (!mounted) return;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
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
              final name = u['name'] as String? ?? 'مستخدم';
              final email = u['email'] as String? ?? '';
              return ListTile(
                leading: CircleAvatar(
                  backgroundColor: AppColors.primaryLight,
                  child: Text(name.isNotEmpty ? name[0].toUpperCase() : '?',
                    style: GoogleFonts.amiri(fontWeight: FontWeight.w700, color: AppColors.primary)),
                ),
                title: Text(name, style: GoogleFonts.amiri(fontSize: 14, fontWeight: FontWeight.w600)),
                subtitle: Text(email, style: GoogleFonts.inter(fontSize: 12, color: AppColors.textSecondary)),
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
    );
  }

  void _showBlockSlotDialog() {
    final firestore = FirestoreService();
    DateTime selectedDate = DateTime.now();
    String selectedTime = '04:00';
    String selectedClassroom = 'قاعة 1';
    final reasonCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDlgState) => AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            title: Row(
              children: [
                Icon(Icons.block_rounded, size: 20, color: AppColors.primary),
                const SizedBox(width: 8),
                Text('منع وقت', style: GoogleFonts.amiri(fontSize: 16, fontWeight: FontWeight.w700)),
              ],
            ),
            content: SizedBox(
              width: 300,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('التاريخ', style: GoogleFonts.amiri(fontSize: 13, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 4),
                  InkWell(
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: ctx,
                        initialDate: selectedDate,
                        firstDate: DateTime(2024),
                        lastDate: DateTime(2028),
                        locale: const Locale('ar'),
                      );
                      if (picked != null) setDlgState(() => selectedDate = picked);
                    },
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      decoration: BoxDecoration(
                        border: Border.all(color: AppColors.border),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text('${selectedDate.day}/${selectedDate.month}/${selectedDate.year}',
                        style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
                        textAlign: TextAlign.right),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text('الوقت', style: GoogleFonts.amiri(fontSize: 13, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 4),
                  DropdownButtonFormField<String>(
                    initialValue: selectedTime,
                    items: ['04:00','05:00','06:00','07:00','08:00','09:00','10:00','11:00','12:00','13:00','14:00','15:00','16:00','17:00','18:00','19:00','20:00','21:00','22:00','23:00']
                        .map((t) => DropdownMenuItem(value: t, child: Text(t, style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w600))))
                        .toList(),
                    onChanged: (v) => setDlgState(() => selectedTime = v ?? selectedTime),
                    decoration: InputDecoration(
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text('القاعة', style: GoogleFonts.amiri(fontSize: 13, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 4),
                  DropdownButtonFormField<String>(
                    initialValue: selectedClassroom,
                    items: ['قاعة 1', 'قاعة 2', 'قاعة 3', 'أونلاين']
                        .map((c) => DropdownMenuItem(value: c, child: Text(c, style: GoogleFonts.amiri(fontSize: 14, fontWeight: FontWeight.w600))))
                        .toList(),
                    onChanged: (v) => setDlgState(() => selectedClassroom = v ?? selectedClassroom),
                    decoration: InputDecoration(
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text('السبب (اختياري)', style: GoogleFonts.amiri(fontSize: 13, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 4),
                  TextField(
                    controller: reasonCtrl,
                    textAlign: TextAlign.right,
                    decoration: InputDecoration(
                      hintText: 'مثال: صيانة القاعة',
                      hintTextDirection: TextDirection.rtl,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: Text('إلغاء', style: GoogleFonts.amiri(color: AppColors.textSecondary)),
              ),
              TextButton(
                onPressed: () async {
                  final h = int.parse(selectedTime.split(':')[0]);
                  final nextH = h == 23 ? 0 : h + 1;
                  final endTime = '${nextH.toString().padLeft(2, '0')}:00';
                  await firestore.blockSlot(
                    date: selectedDate,
                    startTime: selectedTime,
                    endTime: endTime,
                    classroom: selectedClassroom,
                    adminId: _auth.currentUser!.uid,
                    reason: reasonCtrl.text.trim().isEmpty ? null : reasonCtrl.text.trim(),
                  );
                  if (ctx.mounted) {
                    Navigator.pop(ctx);
                    PremiumSnackbar.show(context, 'تم حظر الوقت');
                  }
                },
                child: Text('حظر', style: GoogleFonts.amiri(color: AppColors.error)),
              ),
            ],
          ),
        ),
    );
  }

  String _formatDate(DateTime d) => '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

  DateTime? _parseDate(String text) {
    try {
      final parts = text.split('/');
      if (parts.length == 3) {
        return DateTime(int.parse(parts[2]), int.parse(parts[1]), int.parse(parts[0]));
      }
    } catch (_) {}
    return null;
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
