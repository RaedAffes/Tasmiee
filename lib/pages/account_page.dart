import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';
import '../services/competition_service.dart';
import '../models/competition_model.dart';
import '../models/schedule_model.dart';
import '../theme/app_colors.dart';
import '../widgets/premium_widgets.dart';
import '../widgets/paper_calendar.dart';

const _primary = Color(0xFF4EA3FF);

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

class _AccountPageState extends State<AccountPage> with SingleTickerProviderStateMixin {
  final _auth = AuthService();
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _fadeAnimation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOutCubic,
    );
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = _auth.currentUser;
    final isDesktop = MediaQuery.of(context).size.width > 900;

    return Scaffold(
      backgroundColor: Colors.white,
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: SafeArea(
          child: isDesktop
              ? _buildDesktopLayout(user)
              : _buildMobileLayout(user),
        ),
      ),
    );
  }

  Widget _buildDesktopLayout(dynamic user) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(width: 56),
        Expanded(
          flex: 2,
          child: _buildProfileSection(user),
        ),
        const SizedBox(width: 36),
        Expanded(
          flex: 3,
          child: _buildMainContent(user),
        ),
        const SizedBox(width: 56),
      ],
    );
  }

  Widget _buildMobileLayout(dynamic user) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildProfileSection(user),
          const SizedBox(height: 36),
          _buildMainContent(user),
        ],
      ),
    );
  }

  Widget _buildProfileSection(dynamic user) {
    final name = user?.displayName ?? 'مستخدم';
    final email = user?.email ?? '';
    final initial = name.isNotEmpty ? name[0].toUpperCase() : '👤';

    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: const Color(0xFFE8E6E1), width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.025),
            blurRadius: 40,
            offset: const Offset(0, 16),
          ),
          BoxShadow(
            color: _primary.withValues(alpha: 0.04),
            blurRadius: 30,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Stack(
                children: [
                  Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          _primary.withValues(alpha: 0.2),
                          _primary.withValues(alpha: 0.04),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(32),
                    ),
                  ),
                  Container(
                    width: 56,
                    height: 56,
                    margin: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          _primary.withValues(alpha: 0.15),
                          _primary.withValues(alpha: 0.03),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(28),
                      border: Border.all(
                        color: _primary.withValues(alpha: 0.2),
                        width: 2,
                      ),
                    ),
                    child: Center(
                      child: Text(
                        initial,
                        style: GoogleFonts.amiri(
                          fontSize: 28,
                          fontWeight: FontWeight.w700,
                          color: _primary,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: GoogleFonts.amiri(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      email,
                      style: GoogleFonts.inter(
                        fontSize: 13,
                        fontWeight: FontWeight.w400,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 2),
                  ],
                ),
              ),
              Material(
                color: _primary.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(16),
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () => _showEditNameDialog(context),
                  child: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: _primary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Icon(
                      Icons.edit_outlined,
                      size: 18,
                      color: _primary,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
            decoration: BoxDecoration(
              color: widget.isAdmin ? _primary : _primary.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: widget.isAdmin ? _primary : _primary.withValues(alpha: 0.2),
                width: 1,
              ),
            ),
            child: Text(
              widget.isAdmin ? 'مدير' : 'عضو',
              style: GoogleFonts.amiri(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: widget.isAdmin ? Colors.white : _primary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMainContent(dynamic user) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 4),
        Row(
          children: [
            Container(
              width: 4,
              height: 26,
              decoration: BoxDecoration(
                color: _primary,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(width: 12),
            Text(
              'الإعدادات',
              style: GoogleFonts.amiri(
                fontSize: 28,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 28),
        if (widget.isAdmin) ...[
          _buildSettingTile(
            icon: Icons.emoji_events_outlined,
            iconBg: const Color(0xFFF2F2F7),
            iconColor: const Color(0xFF3A3A3C),
            title: widget.activeComp?.isActive == true ? 'إدارة المسابقة' : 'إنشاء مسابقة جديدة',
            subtitle: widget.activeComp != null ? widget.activeComp!.title : 'لم يتم إنشاء مسابقة بعد',
            onTap: _showCompetitionEditor,
          ),
          const SizedBox(height: 14),
          _buildSettingTile(
            icon: Icons.people_outlined,
            iconBg: const Color(0xFFF2F2F7),
            iconColor: const Color(0xFF3A3A3C),
            title: 'قائمة المستخدمين',
            subtitle: 'عرض وإدارة جميع المستخدمين المسجلين',
            onTap: _showUsersList,
          ),
          const SizedBox(height: 14),
          _buildSettingTile(
            icon: Icons.access_time_outlined,
            iconBg: const Color(0xFFF2F2F7),
            iconColor: const Color(0xFF3A3A3C),
            title: 'حجز الأوقات',
            subtitle: 'حجب أوقات محددة في التقويم',
            onTap: () => _showBlockSlotDialog(context, setState),
          ),
          const SizedBox(height: 14),
        ],
        _buildSettingTile(
          icon: Icons.lock_open_outlined,
          iconBg: const Color(0xFFF2F2F7),
          iconColor: const Color(0xFF3A3A3C),
          title: 'إعادة تعيين كلمة المرور',
          subtitle: 'إرسال رابط إعادة التعيين إلى بريدك الإلكتروني',
          trailing: Icon(Icons.chevron_right_rounded, color: AppColors.textDisabled.withValues(alpha: 0.6), size: 22),
          onTap: () async {
            final confirmed = await PremiumDialog.show(
              context,
              title: 'إعادة تعيين كلمة المرور',
              message: 'سيتم إرسال رابط إعادة التعيين إلى ${user?.email ?? "بريدك الإلكتروني"}',
              confirmLabel: 'إرسال',
            );
            if (confirmed == true && user?.email != null) {
              await _auth.resetPassword(user!.email!);
              if (mounted) {
                PremiumSnackbar.show(context, 'تم إرسال رابط إعادة التعيين');
              }
            }
          },
        ),
        const SizedBox(height: 14),
        _buildDangerSection(),
      ],
    );
  }

  Widget _buildSettingTile({
    required IconData icon,
    required Color iconBg,
    required Color iconColor,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    Widget? trailing,
  }) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE8E6E1), width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.018),
            blurRadius: 24,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          splashColor: Colors.black.withValues(alpha: 0.04),
          highlightColor: Colors.black.withValues(alpha: 0.02),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
            child: Row(
              children: [
                Container(
                  width: 42, height: 42,
                  decoration: BoxDecoration(
                    color: iconBg,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, size: 20, color: iconColor),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: GoogleFonts.amiri(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          fontWeight: FontWeight.w400,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 4),
                trailing ?? Icon(Icons.chevron_right_rounded, color: AppColors.textDisabled.withValues(alpha: 0.4), size: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDangerSection() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE8E6E1), width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.018),
            blurRadius: 24,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () async {
            final confirmed = await PremiumDialog.show(
              context,
              title: 'تسجيل الخروج',
              message: 'هل أنت متأكد أنك تريد تسجيل الخروج؟',
              confirmLabel: 'تسجيل الخروج',
              confirmColor: AppColors.error,
            );
            if (confirmed == true) {
              await _auth.signOut();
            }
          },
          borderRadius: BorderRadius.circular(18),
          splashColor: Colors.black.withValues(alpha: 0.04),
          highlightColor: Colors.black.withValues(alpha: 0.02),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
            child: Row(
              children: [
                Container(
                  width: 42, height: 42,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        const Color(0xFFFF3B30).withValues(alpha: 0.12),
                        const Color(0xFFFF3B30).withValues(alpha: 0.06),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFFF3B30).withValues(alpha: 0.15), width: 1),
                  ),
                  child: Icon(Icons.logout_rounded, size: 20, color: const Color(0xFFFF3B30)),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'تسجيل الخروج',
                        style: GoogleFonts.amiri(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'تسجيل الخروج من الحساب',
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          fontWeight: FontWeight.w400,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right_rounded, color: AppColors.textDisabled.withValues(alpha: 0.4), size: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showEditNameDialog(BuildContext ctx) {
    final user = _auth.currentUser;
    final controller = TextEditingController(text: user?.displayName ?? '');
    showDialog(
      context: ctx,
      builder: (dialogCtx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text(
          'تعديل الاسم',
          textAlign: TextAlign.center,
          style: GoogleFonts.amiri(fontSize: 18, fontWeight: FontWeight.w700),
        ),
        content: TextField(
          controller: controller,
          textAlign: TextAlign.right,
          textDirection: TextDirection.rtl,
          autofocus: true,
          decoration: InputDecoration(
            hintText: 'الاسم الجديد',
            hintStyle: GoogleFonts.amiri(color: AppColors.textSecondary),
            hintTextDirection: TextDirection.rtl,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: _primary)),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: _primary.withValues(alpha: 0.5))),
            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: _primary, width: 2)),
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            filled: true,
            fillColor: const Color(0xFFF8F7F5),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx),
            child: Text('إلغاء', style: GoogleFonts.amiri(color: AppColors.textSecondary)),
          ),
          ElevatedButton(
            onPressed: () async {
              final newName = controller.text.trim();
              if (newName.isEmpty) return;
              try {
                await _auth.updateDisplayName(newName);
                if (dialogCtx.mounted) {
                  Navigator.pop(dialogCtx);
                  PremiumSnackbar.show(dialogCtx, 'تم تحديث الاسم بنجاح');
                }
                if (mounted) setState(() {});
              } catch (e) {
                if (dialogCtx.mounted) {
                  PremiumSnackbar.show(dialogCtx, 'فشل تحديث الاسم: $e', isError: true);
                }
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: _primary,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            ),
            child: Text('حفظ', style: GoogleFonts.amiri(color: Colors.white, fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }

  Future<void> _showCompetitionEditor() async {
    final existingComp =
        widget.activeComp ?? await widget.compService.getActiveCompetition();
    final titleCtrl = TextEditingController(text: existingComp?.title ?? '');
    DateTime startDate = existingComp?.startDate ?? DateTime.now();
    DateTime endDate = existingComp?.endDate ?? DateTime.now().add(const Duration(days: 7));
    if (!mounted) return;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDlgState) => AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          title: Text(
            existingComp != null ? 'إدارة المسابقة' : 'إنشاء مسابقة جديدة',
            style: GoogleFonts.amiri(fontSize: 18, fontWeight: FontWeight.w700),
          ),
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
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        if (existingComp.isActive) {
                          widget.compService.endCompetitionAndSaveRanking(existingComp.id);
                        } else {
                          widget.compService.toggleCompetition(existingComp.id, true);
                        }
                        Navigator.pop(ctx);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.error,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      child: Text(
                        'إنهاء المسابقة',
                        style: GoogleFonts.amiri(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 15),
                      ),
                    ),
                  ),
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
                  PremiumSnackbar.show(ctx, 'الرجاء إدخال عنوان المسابقة', isError: true);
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
                      title: title,
                      startDate: startDate,
                      endDate: endDate,
                      deadline: endDate,
                    );
                  }
                  if (ctx.mounted) Navigator.pop(ctx);
                } catch (e) {
                  if (ctx.mounted) PremiumSnackbar.show(ctx, 'فشل الحفظ: $e', isError: true);
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: _primary,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              ),
              child: Text(
                existingComp != null ? 'حفظ' : 'إنشاء',
                style: GoogleFonts.amiri(color: Colors.white, fontWeight: FontWeight.w600),
              ),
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
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        decoration: BoxDecoration(
          border: Border.all(color: const Color(0xFFE8E6E1)),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            Icon(Icons.calendar_today_outlined, size: 18, color: _primary),
            const SizedBox(width: 12),
            Text(label, style: GoogleFonts.amiri(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textSecondary)),
            const Spacer(),
            Text(
              '${current.day}/${current.month}/${current.year}',
              style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
            ),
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
        hintStyle: GoogleFonts.amiri(color: AppColors.textSecondary),
        hintTextDirection: TextDirection.rtl,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: _primary)),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: _primary.withValues(alpha: 0.5))),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: _primary, width: 2)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        filled: true,
        fillColor: const Color(0xFFF8F7F5),
      ),
    );
  }

  void _showUsersList() async {
    List<Map<String, dynamic>> users = await widget.compService.getAllUsers();
    if (!mounted) return;

    users.sort((a, b) {
      final aLast = (a['lastSignIn'] as Timestamp?)?.toDate();
      final bLast = (b['lastSignIn'] as Timestamp?)?.toDate();
      if (aLast != null && bLast != null) return bLast.compareTo(aLast);
      final aCreated = (a['createdAt'] as Timestamp?)?.toDate();
      final bCreated = (b['createdAt'] as Timestamp?)?.toDate();
      if (aCreated != null && bCreated != null) return bCreated.compareTo(aCreated);
      return 0;
    });

    final currentUid = _auth.currentUser!.uid;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDlgState) => AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          title: Row(
            children: [
              Icon(Icons.people_outlined, size: 20, color: _primary),
              const SizedBox(width: 10),
              Text('المستخدمين (${users.length})', style: GoogleFonts.amiri(fontSize: 16, fontWeight: FontWeight.w700)),
              const Spacer(),
              GestureDetector(
                onTap: () => Navigator.pop(ctx),
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF2F2F7),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(Icons.close_rounded, size: 18, color: AppColors.textSecondary),
                ),
              ),
            ],
          ),
          content: SizedBox(
            width: double.maxFinite,
            height: MediaQuery.of(context).size.height * 0.6,
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: users.length,
              itemBuilder: (_, i) {
                final u = users[i];
                final uid = u['uid'] as String;
                final name = u['name'] as String? ?? 'مستخدم';
                final email = u['email'] as String? ?? '';
                final isAdmin = u['role'] == 'admin';
                final isSelf = uid == currentUid;

                return Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: isAdmin ? _primary.withValues(alpha: 0.2) : const Color(0xFFEEEEEE),
                      width: isAdmin ? 1.5 : 1,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: isAdmin ? _primary.withValues(alpha: 0.06) : Colors.black.withValues(alpha: 0.02),
                        blurRadius: 12,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 44, height: 44,
                        decoration: BoxDecoration(
                          color: isAdmin ? _primary.withValues(alpha: 0.12) : const Color(0xFFF2F2F7),
                          borderRadius: BorderRadius.circular(22),
                        ),
                        child: Icon(
                          Icons.person_rounded,
                          size: 24,
                          color: isAdmin ? _primary : AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              name,
                              style: GoogleFonts.amiri(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              email,
                              style: GoogleFonts.inter(
                                fontSize: 12,
                                fontWeight: FontWeight.w400,
                                color: AppColors.textSecondary,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      if (!isSelf) ...[
                        const SizedBox(width: 8),
                        GestureDetector(
                          onTap: () async {
                            await widget.compService.setUserRole(
                              uid,
                              isAdmin ? 'user' : 'admin',
                              promotedBy: isAdmin ? null : currentUid,
                            );
                            users = await widget.compService.getAllUsers();
                            users.sort((a, b) {
                              final aLast = (a['lastSignIn'] as Timestamp?)?.toDate();
                              final bLast = (b['lastSignIn'] as Timestamp?)?.toDate();
                              if (aLast != null && bLast != null) return bLast.compareTo(aLast);
                              final aCreated = (a['createdAt'] as Timestamp?)?.toDate();
                              final bCreated = (b['createdAt'] as Timestamp?)?.toDate();
                              if (aCreated != null && bCreated != null) return bCreated.compareTo(aCreated);
                              return 0;
                            });
                            setDlgState(() {});
                          },
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 250),
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                            decoration: BoxDecoration(
                              gradient: isAdmin
                                  ? LinearGradient(colors: [_primary, _primary.withValues(alpha: 0.85)], begin: Alignment.topLeft, end: Alignment.bottomRight)
                                  : null,
                              color: isAdmin ? null : const Color(0xFFF2F2F7),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: isAdmin ? _primary : const Color(0xFFE0E0E0),
                                width: isAdmin ? 0 : 1,
                              ),
                              boxShadow: isAdmin
                                  ? [BoxShadow(color: _primary.withValues(alpha: 0.25), blurRadius: 10, offset: const Offset(0, 3))]
                                  : null,
                            ),
                            child: Text(
                              isAdmin ? 'مدير' : 'مستخدم',
                              style: GoogleFonts.amiri(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: isAdmin ? Colors.white : AppColors.textSecondary,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  void _showBlockSlotDialog(BuildContext ctx, Function setDlgState) {
    final firestore = FirestoreService();
    DateTime selectedDate = DateTime.now();
    final initialBlockedStatus = <String, bool>{};
    final blockedStatus = <String, bool>{};
    var saving = false;
    var hasLoaded = false;

    final classrooms = ['قاعة 1', 'قاعة 2', 'قاعة 3', 'أونلاين'];
    final hours = ['04:00','05:00','06:00','07:00','08:00','09:00','10:00','11:00','12:00','13:00','14:00','15:00','16:00','17:00','18:00','19:00','20:00','21:00','22:00','23:00'];

    String timeToRange(String time) {
      final h = int.parse(time.split(':')[0]);
      final next = h == 23 ? 0 : h + 1;
      return '$next-$h';
    }

    String formatDate(DateTime d) {
      return '${d.day} ${monthsAr[d.month - 1]} ${d.year}';
    }

    Future<void> loadExistingBlockedSlots() async {
      try {
        final dayStart = DateTime(selectedDate.year, selectedDate.month, selectedDate.day);
        final dayEnd = dayStart.add(const Duration(days: 1));
        final snapshots = await firestore.schedules
            .where('date', isGreaterThanOrEqualTo: Timestamp.fromDate(dayStart))
            .where('date', isLessThan: Timestamp.fromDate(dayEnd))
            .get();

        initialBlockedStatus.clear();
        blockedStatus.clear();

        for (final doc in snapshots.docs) {
          final data = doc.data() as Map<String, dynamic>;
          if (data['status'] == ScheduleStatus.blocked.index) {
            final date = (data['date'] as Timestamp).toDate();
            final startTime = data['startTime'] as String;
            final classroom = data['classroom'] as String;
            final key = '${date.year}-${date.month}-${date.day}|$startTime|$classroom';
            initialBlockedStatus[key] = true;
            blockedStatus[key] = true;
          }
        }
      } catch (e) {
        debugPrint('خطأ في تحميل الأوقات المحجوزة: $e');
        if (ctx.mounted) {
          PremiumSnackbar.show(ctx, 'فشل في تحميل الأوقات المحجوزة: $e', isError: true);
        }
        hasLoaded = false;
      }
    }

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDlgState) {
          if (!hasLoaded) {
            hasLoaded = true;
            loadExistingBlockedSlots().then((_) {
              if (ctx.mounted) setDlgState(() {});
            });
          }

          Widget buildBlockCell(DateTime date, String time, String classroom) {
            final key = '${date.year}-${date.month}-${date.day}|$time|$classroom';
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
                    ? Center(child: Icon(Icons.block_outlined, size: 12, color: Colors.white.withValues(alpha: 0.5)))
                    : Center(child: Icon(Icons.add_outlined, size: 14, color: AppColors.textDisabled)),
              ),
            );
          }

          void pickDate() {
            Navigator.of(ctx).push(PaperCalendarRoute(
              selectedDay: selectedDate.day,
              selectedMonth: selectedDate.month,
              selectedYear: selectedDate.year,
              pickerMonth: selectedDate.month,
              pickerYear: selectedDate.year,
              onDayPicked: (picked) {
                selectedDate = picked;
                hasLoaded = false;
                setDlgState(() {});
              },
            ));
          }

          return Dialog(
            backgroundColor: Colors.white,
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
                          color: _primary.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(Icons.access_time_outlined, size: 18, color: _primary),
                      ),
                      const SizedBox(width: 10),
                      Text('حجز الأوقات', style: GoogleFonts.amiri(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                      const Spacer(),
                      GestureDetector(
                        onTap: () => Navigator.pop(ctx),
                        child: Icon(Icons.close_outlined, size: 22, color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                ),
                SizedBox(
                  height: 42,
                  child: Center(
                    child: GestureDetector(
                      onTap: pickDate,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(
                          color: _primary.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: _primary.withValues(alpha: 0.15)),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.calendar_today_outlined, size: 16, color: _primary),
                            const SizedBox(width: 8),
                            Text(formatDate(selectedDate),
                              style: GoogleFonts.amiri(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                          ],
                        ),
                      ),
                    ),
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
                const Divider(height: 1, color: Color(0xFFE8E6E1)),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  constraints: const BoxConstraints(maxHeight: 360),
                  child: ListView.builder(
                    shrinkWrap: true,
                    itemCount: hours.length,
                    itemBuilder: (_, i) {
                      final date = selectedDate;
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
                        child: OutlinedButton(
                          onPressed: () => Navigator.pop(ctx),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                            side: BorderSide(color: AppColors.border),
                          ),
                          child: Text('إلغاء', style: GoogleFonts.amiri(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textSecondary)),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: saving ? null : () async {
                            bool hasChanges = false;
                            final allKeys = {...blockedStatus.keys, ...initialBlockedStatus.keys};
                            for (final key in allKeys) {
                              if ((blockedStatus[key] ?? false) != (initialBlockedStatus[key] ?? false)) {
                                hasChanges = true;
                                break;
                              }
                            }

                            if (!hasChanges) {
                              PremiumSnackbar.show(ctx, 'لا توجد تغييرات', isError: true);
                              return;
                            }

                            setDlgState(() => saving = true);
                            try {
                              final futures = <Future<void>>[];
                              for (final key in allKeys) {
                                final currentVal = blockedStatus[key] ?? false;
                                final initialVal = initialBlockedStatus[key] ?? false;
                                if (currentVal != initialVal) {
                                  final parts = key.split('|');
                                  final dateParts = parts[0].split('-');
                                  final date = DateTime(
                                    int.parse(dateParts[0]),
                                    int.parse(dateParts[1]),
                                    int.parse(dateParts[2]),
                                  );
                                  final time = parts[1];
                                  final classroom = parts[2];
                                  if (currentVal) {
                                    final h = int.parse(time.split(':')[0]);
                                    final nextH = h == 23 ? 0 : h + 1;
                                    futures.add(firestore.blockSlot(
                                      date: date,
                                      startTime: time,
                                      endTime: '${nextH.toString().padLeft(2, '0')}:00',
                                      classroom: classroom,
                                      adminId: _auth.currentUser!.uid,
                                    ));
                                  } else {
                                    futures.add(firestore.unblockSlot(date, time, classroom));
                                  }
                                }
                              }
                              await Future.wait(futures);
                              if (ctx.mounted) {
                                PremiumSnackbar.show(ctx, 'تم الحفظ بنجاح');
                                Navigator.pop(ctx);
                              }
                            } catch (e) {
                              setDlgState(() => saving = false);
                              if (ctx.mounted) {
                                PremiumSnackbar.show(ctx, 'فشل الحفظ: $e', isError: true);
                              }
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _primary,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                          ),
                          child: saving
                              ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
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

}
