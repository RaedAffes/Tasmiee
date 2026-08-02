import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';
import '../services/competition_service.dart';
import '../services/classroom_controller.dart';
import '../models/competition_model.dart';
import '../models/schedule_model.dart';
import '../models/classroom_model.dart';
import '../theme/app_colors.dart';
import '../theme/app_ui.dart';
import '../widgets/premium_widgets.dart';
import '../widgets/paper_calendar.dart';

const _primary = AppColors.primary;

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
      backgroundColor: AppColors.background,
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
    final email = user?.email ?? '';
    final fallbackName = user?.displayName ?? 'مستخدم';

    return FutureBuilder<String>(
      future: _loadStoredName(),
      builder: (context, snap) {
        final name = (snap.data?.isNotEmpty ?? false) ? snap.data! : fallbackName;
        return Container(
          padding: const EdgeInsets.all(20),
          decoration: AppUI.card(radius: 14),
          child: Column(
            children: [
              Row(
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    decoration: AppUI.chip(
                      color: AppColors.primary,
                      borderColor: AppColors.border,
                      radius: 14,
                    ),
                    child: Center(
                      child: name.isNotEmpty
                          ? Text(
                              name[0].toUpperCase(),
                              style: GoogleFonts.cairo(
                                fontSize: 28,
                                fontWeight: FontWeight.w800,
                                color: AppColors.textPrimary,
                              ),
                            )
                          : const Icon(
                              Icons.person_outline_rounded,
                              size: 30,
                              color: AppColors.textPrimary,
                            ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name,
                          style: GoogleFonts.cairo(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          email,
                          style: GoogleFonts.cairo(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textSecondary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  Material(
                    color: Colors.transparent,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: () => _showEditNameDialog(context),
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: AppUI.chip(color: AppColors.primarySoft, radius: 12),
                        child: const Icon(
                          Icons.edit_outlined,
                          size: 18,
                          color: AppColors.primaryDark,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
                decoration: AppUI.chip(
                  color: widget.isAdmin ? AppColors.primary : AppColors.primarySoft,
                  radius: 12,
                ),
                child: Text(
                  widget.isAdmin ? 'مدير' : 'عضو',
                  style: GoogleFonts.cairo(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<String> _loadStoredName() async {
    try {
      final user = _auth.currentUser;
      if (user == null) return '';
      final doc = await FirebaseFirestore.instance.collection('users').doc(user.uid).get();
      final stored = doc.data()?['name'] as String?;
      if (stored != null && stored.isNotEmpty && stored != 'مستخدم') return stored;
    } catch (_) {}
    return '';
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
              style: GoogleFonts.cairo(
                fontSize: 28,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 28),
        if (widget.isAdmin) ...[
          _buildSettingTile(
            icon: Icons.emoji_events_outlined,
            iconBg: AppColors.primarySoft,
            iconColor: AppColors.primaryDark,
            title: widget.activeComp?.isActive == true ? 'إدارة المسابقة' : 'إنشاء مسابقة جديدة',
            subtitle: widget.activeComp != null ? widget.activeComp!.title : 'لم يتم إنشاء مسابقة بعد',
            onTap: _showCompetitionEditor,
          ),
          const SizedBox(height: 14),
          _buildSettingTile(
            icon: Icons.people_outlined,
            iconBg: AppColors.primarySoft,
            iconColor: AppColors.primaryDark,
            title: 'قائمة المستخدمين',
            subtitle: 'عرض وإدارة جميع المستخدمين المسجلين',
            onTap: _showUsersList,
          ),
          const SizedBox(height: 14),
          _buildSettingTile(
            icon: Icons.access_time_outlined,
            iconBg: AppColors.primarySoft,
            iconColor: AppColors.primaryDark,
            title: 'حجز الأوقات',
            subtitle: 'حجب أوقات محددة في التقويم',
            onTap: () => _showBlockSlotDialog(context, setState),
          ),
          const SizedBox(height: 14),
          _buildSettingTile(
            icon: Icons.meeting_room_outlined,
            iconBg: AppColors.primarySoft,
            iconColor: AppColors.primaryDark,
            title: 'إدارة القاعات',
            subtitle: 'إضافة وتعديل أسماء القاعات في التقويم',
            onTap: () => _showClassroomsDialog(context, setState),
          ),
          const SizedBox(height: 14),
        ],
        _buildSettingTile(
          icon: Icons.lock_open_outlined,
          iconBg: AppColors.primarySoft,
          iconColor: AppColors.primaryDark,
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
      decoration: AppUI.card(radius: 12),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          splashColor: Colors.black.withValues(alpha: 0.04),
          highlightColor: Colors.black.withValues(alpha: 0.02),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
            child: Row(
              children: [
                Container(
                  width: 42, height: 42,
                  decoration: AppUI.chip(color: iconBg, radius: 10),
                  child: Icon(icon, size: 20, color: iconColor),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: GoogleFonts.cairo(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: GoogleFonts.cairo(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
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
      decoration: AppUI.card(radius: 12),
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
          borderRadius: BorderRadius.circular(12),
          splashColor: Colors.black.withValues(alpha: 0.04),
          highlightColor: Colors.black.withValues(alpha: 0.02),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
            child: Row(
              children: [
                Container(
                  width: 42, height: 42,
                  decoration: AppUI.chip(color: AppColors.error.withValues(alpha: 0.12), radius: 10),
                  child: Icon(Icons.logout_rounded, size: 20, color: AppColors.error),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'تسجيل الخروج',
                        style: GoogleFonts.cairo(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'تسجيل الخروج من الحساب',
                        style: GoogleFonts.cairo(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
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

  Future<void> _showEditNameDialog(BuildContext ctx) async {
    final user = _auth.currentUser;
    var currentName = user?.displayName ?? '';
    try {
      final stored = await _loadStoredName();
      if (stored.isNotEmpty) currentName = stored;
    } catch (_) {}
    if (!ctx.mounted) return;
    final controller = TextEditingController(text: currentName);
    showDialog(
      context: ctx,
      builder: (dialogCtx) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppUI.cardRadius),
          side: const BorderSide(color: AppColors.border, width: AppUI.borderWidth),
        ),
        title: Text(
          'تعديل الاسم',
          textAlign: TextAlign.center,
          style: GoogleFonts.cairo(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.textPrimary),
        ),
        content: TextField(
          controller: controller,
          textAlign: TextAlign.right,
          textDirection: TextDirection.rtl,
          autofocus: true,
          decoration: InputDecoration(
            hintText: 'الاسم الجديد',
            hintStyle: GoogleFonts.cairo(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textSecondary),
            hintTextDirection: TextDirection.rtl,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppColors.border)),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppColors.borderLight)),
            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppColors.border, width: AppUI.borderWidth)),
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            filled: true,
            fillColor: AppColors.surface,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx),
            child: Text('إلغاء', style: GoogleFonts.cairo(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textSecondary)),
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
              foregroundColor: AppColors.textPrimary,
              elevation: 0,
              side: const BorderSide(color: AppColors.border, width: AppUI.borderWidth),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            ),
            child: Text('حفظ', style: GoogleFonts.cairo(fontSize: 15, color: AppColors.textPrimary, fontWeight: FontWeight.w800)),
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
    List<CompetitionModel> finishedComps = [];
    try {
      final allComps = await widget.compService.getAllCompetitions();
      finishedComps = allComps.where((c) => !c.isActive).toList();
    } catch (_) {
      finishedComps = [];
    }
    if (!mounted) return;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDlgState) => AlertDialog(
          backgroundColor: AppColors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppUI.cardRadius),
            side: const BorderSide(color: AppColors.border, width: AppUI.borderWidth),
          ),
          title: Text(
            existingComp != null ? 'إدارة المسابقة' : 'إنشاء مسابقة جديدة',
            style: GoogleFonts.cairo(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.textPrimary),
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
                        foregroundColor: AppColors.textPrimary,
                        elevation: 0,
                        side: const BorderSide(color: AppColors.border, width: AppUI.borderWidth),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      child: Text(
                        'إنهاء المسابقة',
                        style: GoogleFonts.cairo(color: AppColors.onError, fontWeight: FontWeight.w700, fontSize: 15),
                      ),
                    ),
                  ),
                ],
                if (finishedComps.isNotEmpty) ...[
                  const SizedBox(height: 20),
                  Container(
                    height: 2,
                    decoration: BoxDecoration(color: AppColors.borderLight),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      const Icon(Icons.history_rounded, size: 16, color: AppColors.primaryDark),
                      const SizedBox(width: 8),
                      Text('المسابقات المكتملة', style: GoogleFonts.cairo(fontSize: 13, fontWeight: FontWeight.w800, color: AppColors.textPrimary)),
                    ],
                  ),
                  const SizedBox(height: 12),
                  ...finishedComps.map((c) => _buildFinishedCompLabel(ctx, c)),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text('إلغاء', style: GoogleFonts.cairo(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textSecondary)),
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
                foregroundColor: AppColors.textPrimary,
                elevation: 0,
                side: const BorderSide(color: AppColors.border, width: AppUI.borderWidth),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              ),
              child: Text(
                existingComp != null ? 'حفظ' : 'إنشاء',
                style: GoogleFonts.cairo(fontSize: 15, color: AppColors.textPrimary, fontWeight: FontWeight.w800),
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
          border: Border.all(color: AppColors.borderLight, width: AppUI.borderWidth),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            Icon(Icons.calendar_today_outlined, size: 18, color: _primary),
            const SizedBox(width: 12),
            Text(label, style: GoogleFonts.cairo(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textSecondary)),
            const Spacer(),
            Text(
              '${current.day}/${current.month}/${current.year}',
              style: GoogleFonts.cairo(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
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
        hintStyle: GoogleFonts.cairo(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textSecondary),
        hintTextDirection: TextDirection.rtl,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppColors.border)),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppColors.borderLight)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppColors.border, width: AppUI.borderWidth)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        filled: true,
        fillColor: AppColors.surface,
      ),
    );
  }

  Widget _buildFinishedCompLabel(BuildContext ctx, CompetitionModel c) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border, width: AppUI.borderWidth),
        boxShadow: [AppUI.hardShadow(offset: const Offset(3, 3))],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 36, height: 36,
                decoration: BoxDecoration(
                  color: AppColors.primarySoft,
                  borderRadius: BorderRadius.circular(9),
                  border: Border.all(color: AppColors.border, width: AppUI.borderWidth),
                ),
                child: const Icon(Icons.emoji_events_rounded, size: 18, color: AppColors.primaryDark),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(c.title, maxLines: 1, overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.cairo(fontSize: 14, fontWeight: FontWeight.w800, color: AppColors.textPrimary)),
                    const SizedBox(height: 2),
                    Text(
                      '${c.startDate.day}/${c.startDate.month}/${c.startDate.year} — ${c.endDate.day}/${c.endDate.month}/${c.endDate.year}',
                      maxLines: 1, overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.cairo(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.textSecondary),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: () {
                    widget.compService.toggleCompetition(c.id, true);
                    Navigator.pop(ctx);
                  },
                  child: Container(
                    height: 36,
                    alignment: Alignment.center,
                    decoration: AppUI.button(color: AppColors.primary, radius: 8),
                    child: Text('أكمل البرنامج',
                      style: GoogleFonts.cairo(fontSize: 12, fontWeight: FontWeight.w800, color: AppColors.textPrimary)),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: () => _confirmDeleteCompetition(ctx, c),
                child: Container(
                  width: 36, height: 36,
                  decoration: AppUI.button(color: AppColors.error, radius: 8),
                  child: const Icon(Icons.delete_outline_rounded, size: 17, color: AppColors.onError),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _confirmDeleteCompetition(BuildContext ctx, CompetitionModel c) async {
    final confirmed = await PremiumDialog.show(
      ctx,
      title: 'حذف المسابقة',
      message: 'هل أنت متأكد من حذف «${c.title}» نهائياً؟ سيتم حذفها من كل مكان في التطبيق ولا يمكن التراجع.',
      confirmLabel: 'حذف',
      cancelLabel: 'إلغاء',
      confirmColor: AppColors.error,
    );
    if (confirmed != true || !ctx.mounted) return;
    try {
      await widget.compService.deleteCompetition(c.id);
      if (ctx.mounted) Navigator.pop(ctx);
    } catch (e) {
      if (ctx.mounted) PremiumSnackbar.show(ctx, 'فشل حذف المسابقة: $e', isError: true);
    }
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
          backgroundColor: AppColors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppUI.cardRadius),
            side: const BorderSide(color: AppColors.border, width: AppUI.borderWidth),
          ),
          title: Row(
            children: [
              Icon(Icons.people_outlined, size: 20, color: _primary),
              const SizedBox(width: 10),
              Text('المستخدمين (${users.length})', style: GoogleFonts.cairo(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.textPrimary)),
              const Spacer(),
              GestureDetector(
                onTap: () => Navigator.pop(ctx),
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: AppUI.chip(color: AppColors.primarySoft, radius: 8),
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
                final uid = u['uid'] as String? ?? '';
                final name = u['name'] as String? ?? 'مستخدم';
                final email = u['email'] as String? ?? '';
                final isAdmin = u['role'] == 'admin';
                final isSelf = uid == currentUid;

                return Container(
                  margin: const EdgeInsets.only(bottom: 14),
                  padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
                  decoration: AppUI.chip(
                    color: AppColors.surface,
                    borderColor: isAdmin ? AppColors.primary : AppColors.borderLight,
                    radius: 12,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Container(
                            width: 52, height: 52,
                            decoration: AppUI.chip(
                              color: isAdmin ? AppColors.primary : AppColors.primarySoft,
                              borderColor: AppColors.border,
                              radius: 12,
                            ),
                            child: Icon(
                              isAdmin ? Icons.admin_panel_settings_rounded : Icons.person_rounded,
                              size: 28,
                              color: isAdmin ? AppColors.textPrimary : AppColors.primaryDark,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  name,
                                  style: GoogleFonts.cairo(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.textPrimary,
                                    height: 1.25,
                                  ),
                                ),
                                if (email.isNotEmpty) ...[
                                  const SizedBox(height: 3),
                                  Text(
                                    email,
                                    style: GoogleFonts.cairo(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w500,
                                      color: AppColors.textSecondary,
                                      height: 1.3,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ],
                      ),
                      if (!isSelf) ...[
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            GestureDetector(
                              onTap: () async {
                                final updated = await _toggleUserRole(
                                  ctx,
                                  uid,
                                  name,
                                  isAdmin,
                                  currentUid,
                                );
                                if (updated != null) {
                                  users = updated;
                                  setDlgState(() {});
                                }
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                decoration: AppUI.chip(
                                  color: isAdmin ? AppColors.error : AppColors.primary,
                                  borderColor: AppColors.border,
                                  radius: 7,
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      isAdmin ? Icons.remove_moderator_rounded : Icons.admin_panel_settings_rounded,
                                      size: 13,
                                      color: isAdmin ? AppColors.onError : AppColors.textPrimary,
                                    ),
                                    const SizedBox(width: 5),
                                    Text(
                                      isAdmin ? 'إزالة الإدارة' : 'تعيين مدير',
                                      style: GoogleFonts.cairo(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w800,
                                        color: isAdmin ? AppColors.onError : AppColors.textPrimary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            GestureDetector(
                              onTap: () async {
                                final updated = await _deleteUser(
                                  ctx,
                                  uid,
                                  name,
                                );
                                if (updated != null) {
                                  users = updated;
                                  setDlgState(() {});
                                }
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                decoration: AppUI.chip(
                                  color: AppColors.error,
                                  borderColor: AppColors.border,
                                  radius: 7,
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Icons.delete_rounded, size: 13, color: AppColors.onError),
                                    const SizedBox(width: 5),
                                    Text(
                                      'حذف',
                                      style: GoogleFonts.cairo(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w800,
                                        color: AppColors.onError,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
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

  Future<List<Map<String, dynamic>>?> _deleteUser(
    BuildContext ctx,
    String uid,
    String name,
  ) async {
    final confirmed = await PremiumDialog.show(
      ctx,
      title: 'حذف المستخدم',
      message: 'هل تريد حذف «$name»؟ لا يمكن التراجع عن هذا الإجراء.',
      confirmLabel: 'حذف',
      cancelLabel: 'إلغاء',
      confirmColor: AppColors.error,
    );
    if (confirmed != true) return null;

    await widget.compService.removeUser(uid);

    final updated = await widget.compService.getAllUsers();
    updated.sort((a, b) {
      final aLast = (a['lastSignIn'] as Timestamp?)?.toDate();
      final bLast = (b['lastSignIn'] as Timestamp?)?.toDate();
      if (aLast != null && bLast != null) return bLast.compareTo(aLast);
      final aCreated = (a['createdAt'] as Timestamp?)?.toDate();
      final bCreated = (b['createdAt'] as Timestamp?)?.toDate();
      if (aCreated != null && bCreated != null) return bCreated.compareTo(aCreated);
      return 0;
    });
    return updated;
  }

  Future<List<Map<String, dynamic>>?> _toggleUserRole(
    BuildContext ctx,
    String uid,
    String name,
    bool isAdmin,
    String currentUid,
  ) async {
    final confirmed = await PremiumDialog.show(
      ctx,
      title: isAdmin ? 'إزالة صلاحية الإدارة' : 'تعيين كمدير',
      message: isAdmin
          ? 'هل تريد إزالة صلاحية الإدارة من «$name»؟'
          : 'هل تريد جعل «$name» مديراً؟',
      confirmLabel: isAdmin ? 'إزالة' : 'تعيين',
      cancelLabel: 'إلغاء',
      confirmColor: isAdmin ? AppColors.error : null,
    );
    if (confirmed != true) return null;

    await widget.compService.setUserRole(
      uid,
      isAdmin ? 'user' : 'admin',
      promotedBy: isAdmin ? null : currentUid,
    );

    final updated = await widget.compService.getAllUsers();
    updated.sort((a, b) {
      final aLast = (a['lastSignIn'] as Timestamp?)?.toDate();
      final bLast = (b['lastSignIn'] as Timestamp?)?.toDate();
      if (aLast != null && bLast != null) return bLast.compareTo(aLast);
      final aCreated = (a['createdAt'] as Timestamp?)?.toDate();
      final bCreated = (b['createdAt'] as Timestamp?)?.toDate();
      if (aCreated != null && bCreated != null) return bCreated.compareTo(aCreated);
      return 0;
    });
    return updated;
  }

  void _showClassroomsDialog(BuildContext ctx, Function setDlgState) {
    ClassroomController.instance.start();
    showDialog(
      context: context,
      builder: (_) => const _ClassroomsDialog(),
    );
  }

  void _showBlockSlotDialog(BuildContext ctx, Function setDlgState) {
    final firestore = FirestoreService();
    DateTime selectedDate = DateTime.now();
    final initialBlockedStatus = <String, bool>{};
    final blockedStatus = <String, bool>{};
    var saving = false;
    var hasLoaded = false;

    var classrooms = <String>['قاعة 1', 'قاعة 2', 'قاعة 3', 'أونلاين'];
    final hours = ['04:00','05:00','06:00','07:00','08:00','09:00','10:00','11:00','12:00','13:00','14:00','15:00','16:00','17:00','18:00','19:00','20:00','21:00','22:00','23:00'];

    String timeToRange(String time) {
      final h = int.parse(time.split(':')[0]);
      final next = h == 23 ? 0 : h + 1;
      return '$next-$h';
    }

    String formatDate(DateTime d) {
      return '${d.day} ${monthsAr[d.month - 1]} ${d.year}';
    }

    Future<void> loadClassrooms() async {
      try {
        final rooms = await firestore.getClassrooms();
        classrooms = [...rooms, 'أونلاين'];
      } catch (e) {
        debugPrint('فشل تحميل القاعات: $e');
      }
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
            final startTime = data['startTime'] as String? ?? '';
            final classroom = data['classroom'] as String? ?? '';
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
            Future.wait([loadExistingBlockedSlots(), loadClassrooms()]).then((_) {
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
            backgroundColor: AppColors.surface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppUI.cardRadius),
              side: const BorderSide(color: AppColors.border, width: AppUI.borderWidth),
            ),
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
                        decoration: AppUI.chip(color: AppColors.primarySoft, radius: 10),
                        child: Icon(Icons.access_time_outlined, size: 18, color: AppColors.primaryDark),
                      ),
                      const SizedBox(width: 10),
                      Text('حجز الأوقات', style: GoogleFonts.cairo(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.textPrimary)),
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
                        decoration: AppUI.chip(color: AppColors.primarySoft, radius: 10),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.calendar_today_outlined, size: 16, color: AppColors.primaryDark),
                            const SizedBox(width: 8),
                            Text(formatDate(selectedDate),
                              style: GoogleFonts.cairo(fontSize: 14, fontWeight: FontWeight.w800, color: AppColors.textPrimary)),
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
                        child: Center(child: Text(c, style: GoogleFonts.cairo(
                          fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.textPrimary))),
                      )),
                    ],
                  ),
                ),
                const Divider(height: 1, color: AppColors.borderLight),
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
                                style: GoogleFonts.cairo(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.textSecondary),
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
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                            side: const BorderSide(color: AppColors.border, width: AppUI.borderWidth),
                          ),
                          child: Text('إلغاء', style: GoogleFonts.cairo(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textSecondary)),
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
                            foregroundColor: AppColors.textPrimary,
                            elevation: 0,
                            side: const BorderSide(color: AppColors.border, width: AppUI.borderWidth),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          ),
                          child: saving
                              ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.textPrimary))
                              : Text('حفظ', style: GoogleFonts.cairo(fontSize: 15, fontWeight: FontWeight.w800, color: AppColors.textPrimary)),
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

class _ClassroomsDialog extends StatefulWidget {
  const _ClassroomsDialog();

  @override
  State<_ClassroomsDialog> createState() => _ClassroomsDialogState();
}

class _ClassroomsDialogState extends State<_ClassroomsDialog> {
  final controller = ClassroomController.instance;
  final addController = TextEditingController();
  final editController = TextEditingController();
  final editingId = <String>{};

  @override
  void initState() {
    super.initState();
    controller.addListener(_onChanged);
  }

  @override
  void dispose() {
    controller.removeListener(_onChanged);
    addController.dispose();
    editController.dispose();
    super.dispose();
  }

  void _onChanged() {
    if (mounted) setState(() {});
  }

  InputDecoration _fieldDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: GoogleFonts.cairo(fontSize: 14, color: AppColors.textSecondary),
      filled: true,
      fillColor: AppColors.background,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: AppColors.border, width: AppUI.borderWidth),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: AppColors.border, width: AppUI.borderWidth),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: _primary, width: 2),
      ),
    );
  }

  Future<void> _addRoom() async {
    final name = addController.text.trim();
    if (name.isEmpty) {
      PremiumSnackbar.show(context, 'أدخل اسم القاعة أولاً', isError: true);
      return;
    }
    if (name == 'أونلاين' || controller.rooms.any((r) => r.name == name)) {
      PremiumSnackbar.show(context, 'هذه القاعة موجودة بالفعل', isError: true);
      return;
    }
    try {
      await controller.add(name);
      addController.clear();
    } catch (e) {
      if (mounted) {
        PremiumSnackbar.show(context, 'فشل الإضافة: $e', isError: true);
      }
    }
  }

  Future<void> _saveRename(String id) async {
    final name = editController.text.trim();
    if (name.isEmpty) return;
    if (name == 'أونلاين' || controller.rooms.any((r) => r.id != id && r.name == name)) {
      PremiumSnackbar.show(context, 'هذه القاعة موجودة بالفعل', isError: true);
      return;
    }
    final oldName = controller.rooms.firstWhere((r) => r.id == id, orElse: () => ClassroomInfo(id: id, name: '')).name;
    if (oldName == name) {
      editingId.clear();
      editController.clear();
      setState(() {});
      return;
    }
    try {
      await controller.rename(id, name);
      editingId.clear();
      editController.clear();
    } catch (e) {
      if (mounted) {
        PremiumSnackbar.show(context, 'فشل التعديل: $e', isError: true);
      }
    }
  }

  Future<void> _deleteRoom(ClassroomInfo room) async {
    final confirmed = await PremiumDialog.show(
      context,
      title: 'حذف القاعة',
      message: 'هل أنت متأكد؟ سيتم حذف الأوقات المحجوزة (غير المؤكدة) في «${room.name}» فقط، بينما تبقى المواعيد المؤكدة محفوظة باسم هذه القاعة حتى بعد حذفها.',
      confirmLabel: 'حذف',
      cancelLabel: 'إلغاء',
      confirmColor: AppColors.error,
    );
    if (confirmed != true) return;
    try {
      await controller.delete(room.id, room.name);
      editingId.remove(room.id);
    } catch (e) {
      if (mounted) {
        PremiumSnackbar.show(context, 'فشل الحذف: $e', isError: true);
      }
    }
  }

  Future<void> _setPlaces(ClassroomInfo room, int delta) async {
    final next = room.places + delta;
    if (next < 1 || next > 20) return;
    try {
      await controller.setPlaces(room.id, next);
    } catch (e) {
      if (mounted) {
        PremiumSnackbar.show(context, 'فشل تعديل الأماكن: $e', isError: true);
      }
    }
  }

  Widget _buildRoomRow(ClassroomInfo room) {
    final isEditing = editingId.contains(room.id);
    final busy = controller.writing;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Container(
        padding: const EdgeInsets.fromLTRB(12, 6, 12, 6),
        decoration: AppUI.card(radius: 10),
        child: isEditing
            ? Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: editController,
                      autofocus: true,
                      textAlign: TextAlign.right,
                      decoration: _fieldDecoration('اسم القاعة'),
                      onSubmitted: (_) => _saveRename(room.id),
                    ),
                  ),
                  const SizedBox(width: 6),
                  GestureDetector(
                    onTap: busy ? null : () => _saveRename(room.id),
                    child: Container(
                      width: 36, height: 36,
                      decoration: AppUI.button(color: AppColors.primary, radius: 8),
                      child: const Icon(Icons.check_rounded, size: 20, color: AppColors.textPrimary),
                    ),
                  ),
                  const SizedBox(width: 6),
                  GestureDetector(
                    onTap: () {
                      editingId.clear();
                      editController.clear();
                      setState(() {});
                    },
                    child: Container(
                      width: 36, height: 36,
                      decoration: AppUI.button(color: AppColors.background, radius: 8),
                      child: const Icon(Icons.close_rounded, size: 19, color: AppColors.error),
                    ),
                  ),
                ],
              )
            : Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          color: _primary,
                          borderRadius: BorderRadius.circular(3),
                          border: Border.all(color: AppColors.border, width: 1.5),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          room.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.cairo(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
                        ),
                      ),
                      IconButton(
                        visualDensity: VisualDensity.compact,
                        onPressed: busy ? null : () {
                          editingId
                            ..clear()
                            ..add(room.id);
                          editController.text = room.name;
                          setState(() {});
                        },
                        icon: Icon(Icons.edit_outlined, size: 20, color: AppColors.primaryDark),
                      ),
                      IconButton(
                        visualDensity: VisualDensity.compact,
                        onPressed: busy ? null : () => _deleteRoom(room),
                        icon: const Icon(Icons.delete_outline_rounded, size: 20, color: AppColors.error),
                      ),
                    ],
                  ),
                  const Divider(height: 1, color: AppColors.borderLight),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(Icons.groups_rounded, size: 15, color: AppColors.textSecondary),
                      const SizedBox(width: 6),
                      Text('عدد الأماكن',
                        style: GoogleFonts.cairo(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.textSecondary)),
                      const Spacer(),
                      _placesStepperButton(
                        icon: Icons.remove_rounded,
                        color: AppColors.background,
                        iconColor: AppColors.error,
                        onTap: busy || room.places <= 1 ? null : () => _setPlaces(room, -1),
                      ),
                      const SizedBox(width: 8),
                      Text('${room.places}',
                        style: GoogleFonts.cairo(fontSize: 15, fontWeight: FontWeight.w800, color: AppColors.textPrimary)),
                      const SizedBox(width: 8),
                      _placesStepperButton(
                        icon: Icons.add_rounded,
                        color: AppColors.primary,
                        iconColor: AppColors.textPrimary,
                        onTap: busy || room.places >= 20 ? null : () => _setPlaces(room, 1),
                      ),
                    ],
                  ),
                ],
              ),
      ),
    );
  }

  Widget _placesStepperButton({
    required IconData icon,
    required Color color,
    required Color iconColor,
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 26, height: 26,
        decoration: AppUI.button(color: color, radius: 7),
        child: Icon(icon, size: 15, color: iconColor),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final rooms = controller.rooms;
    final busy = controller.writing;
    return Dialog(
      backgroundColor: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppUI.cardRadius),
        side: const BorderSide(color: AppColors.border, width: AppUI.borderWidth),
      ),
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
                  decoration: AppUI.chip(color: AppColors.primarySoft, radius: 10),
                  child: Icon(Icons.meeting_room_outlined, size: 18, color: AppColors.primaryDark),
                ),
                const SizedBox(width: 10),
                Text('إدارة القاعات', style: GoogleFonts.cairo(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.textPrimary)),
                const Spacer(),
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Icon(Icons.close_outlined, size: 22, color: AppColors.textSecondary),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: addController,
                    textAlign: TextAlign.right,
                    decoration: _fieldDecoration('اسم القاعة الجديدة'),
                    onSubmitted: (_) => _addRoom(),
                  ),
                ),
                const SizedBox(width: 10),
                ElevatedButton(
                  onPressed: busy ? null : _addRoom,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _primary,
                    foregroundColor: AppColors.textPrimary,
                    elevation: 0,
                    side: const BorderSide(color: AppColors.border, width: AppUI.borderWidth),
                    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  child: Text('إضافة', style: GoogleFonts.cairo(fontSize: 14, fontWeight: FontWeight.w800, color: AppColors.textPrimary)),
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: AppColors.borderLight),
          Flexible(
            child: Container(
              padding: const EdgeInsets.fromLTRB(12, 4, 12, 4),
              constraints: const BoxConstraints(maxHeight: 300),
              child: ListView(
                shrinkWrap: true,
                children: [
                  for (final room in rooms) _buildRoomRow(room),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                      decoration: AppUI.card(radius: 10, color: AppColors.primarySoft),
                      child: Row(
                        children: [
                          const Icon(Icons.lock_outline, size: 16, color: AppColors.primaryDark),
                          const SizedBox(width: 10),
                          Text('أونلاين',
                            style: GoogleFonts.cairo(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                          const Spacer(),
                          Text('دائمة لا يمكن تعديلها',
                            style: GoogleFonts.cairo(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.textSecondary)),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }
}
