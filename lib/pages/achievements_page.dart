import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../theme/app_colors.dart';
import '../models/competition_model.dart';
import '../models/schedule_model.dart';
import '../services/competition_service.dart';
import '../services/firestore_service.dart';
import '../widgets/premium_widgets.dart';
import '../widgets/paper_calendar.dart';

class AchievementsPage extends StatefulWidget {
  final CompetitionModel? activeComp;
  final CompetitionService compService;

  const AchievementsPage({
    super.key,
    this.activeComp,
    required this.compService,
  });

  @override
  State<AchievementsPage> createState() => _AchievementsPageState();
}

class _AchievementsPageState extends State<AchievementsPage> {
  final _service = FirestoreService();
  final _auth = FirebaseAuth.instance;
  final Map<String, String> _userNames = {};
  bool _loadingNames = true;

  String get _uid => _auth.currentUser?.uid ?? '';

  String _timeRange(String time) {
    final h = int.parse(time.split(':')[0]);
    final next = h == 23 ? 0 : h + 1;
    return '$next-$h';
  }

  String _formatDate(DateTime d) => '${d.day} ${monthsAr[d.month - 1]} ${d.year}';

  int _calcHours(ScheduleModel s) {
    final parts1 = s.startTime.split(':');
    final parts2 = s.endTime.split(':');
    if (parts1.length != 2 || parts2.length != 2) return 1;
    final h1 = int.tryParse(parts1[0]) ?? 0;
    final m1 = int.tryParse(parts1[1]) ?? 0;
    final h2 = int.tryParse(parts2[0]) ?? 0;
    final m2 = int.tryParse(parts2[1]) ?? 0;
    final totalMinutes = (h2 * 60 + m2) - (h1 * 60 + m1);
    return totalMinutes ~/ 60;
  }

  Future<void> _loadNames(List<String> uids) async {
    final missing = uids.toSet().where((u) => !_userNames.containsKey(u)).toList();
    if (missing.isEmpty) {
      if (mounted && _loadingNames) {
        setState(() => _loadingNames = false);
      }
      return;
    }
    final names = await _service.getUserNames(missing);
    if (mounted) {
      setState(() {
        _userNames.addAll(names);
        _loadingNames = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final comp = widget.activeComp;
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              if (comp != null && comp.isActive) ...[
                _buildBanner(comp),
                const SizedBox(height: 24),
                _buildActiveContent(comp),
              ] else ...[
                _buildNoActiveBanner(),
              ],
              const SizedBox(height: 36),
              _buildHistorySection(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNoActiveBanner() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(24, 40, 24, 32),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.primary.withValues(alpha: 0.08), AppColors.primary.withValues(alpha: 0.02)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.1)),
      ),
      child: Column(
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.primary.withValues(alpha: 0.1),
            ),
            child: Icon(Icons.emoji_events_rounded, size: 36, color: AppColors.primary.withValues(alpha: 0.6)),
          ),
          const SizedBox(height: 16),
          Text(
            'لا يوجد برنامج تسميع حالي',
            textAlign: TextAlign.center,
            style: GoogleFonts.amiri(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'ستظهر إنجازاتك هنا عند بدء مسابقة جديدة',
            textAlign: TextAlign.center,
            style: GoogleFonts.amiri(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBanner(CompetitionModel comp) {
    final colors = CompetitionColors.gradient(comp.colorIndex);
    return Container(
      width: double.infinity,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: colors,
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(color: colors.first.withValues(alpha: 0.35), blurRadius: 24, offset: const Offset(0, 10)),
        ],
      ),
      child: Stack(
        children: [
          Positioned(top: -30, right: -30,
            child: Container(width: 110, height: 110,
              decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white.withValues(alpha: 0.07)))),
          Positioned(bottom: -24, left: -24,
            child: Container(width: 90, height: 90,
              decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white.withValues(alpha: 0.05)))),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 22, 24, 22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.emoji_events_rounded, size: 22, color: Colors.white),
                    ),
                    const SizedBox(width: 12),
                    Flexible(
                      child: Text(comp.title,
                        textAlign: TextAlign.center,
                        style: GoogleFonts.amiri(fontSize: 20, fontWeight: FontWeight.w800, color: Colors.white, height: 1.3),
                        maxLines: 2, overflow: TextOverflow.ellipsis),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.date_range_rounded, size: 16, color: Colors.white.withValues(alpha: 0.9)),
                        const SizedBox(width: 8),
                        Text(
                          '${_formatDate(comp.startDate)} — ${_formatDate(comp.endDate)}',
                          textAlign: TextAlign.center,
                          style: GoogleFonts.amiri(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.white.withValues(alpha: 0.9)),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── Active competition content ──────────────────────────────

  Widget _buildActiveContent(CompetitionModel comp) {
    return StreamBuilder<List<ScheduleModel>>(
      stream: _service.listenConfirmedSchedules(comp.id).timeout(
        const Duration(seconds: 15),
        onTimeout: (sink) {
          _service.getConfirmedSchedulesOnce(comp.id).then(sink.add);
        },
      ),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.cloud_off_rounded, size: 48, color: AppColors.textSecondary.withValues(alpha: 0.3)),
                  const SizedBox(height: 16),
                  Text('تعذر الاتصال بقاعدة البيانات',
                    textAlign: TextAlign.center, style: GoogleFonts.amiri(fontSize: 16, color: AppColors.textSecondary)),
                ],
              ),
            ),
          );
        }
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator(color: AppColors.primary));
        }
        final schedules = snapshot.data ?? [];
        final uid = _uid;
        final mySlots = schedules.where((s) => s.userId == uid).toList();
        final mySessions = schedules.where((s) => s.bookedBy == uid).toList();
        _loadNames([...mySlots.map((s) => s.userId), ...mySessions.map((s) => s.userId), ...mySessions.map((s) => s.bookedBy ?? '')]);
        if (_loadingNames) {
          return const Center(child: CircularProgressIndicator(color: AppColors.primary));
        }

        final presenterPoints = mySlots.fold<int>(0, (sum, s) => sum + _calcHours(s));
        final testerPoints = mySessions.fold<int>(0, (sum, s) => sum + s.successfulParties);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            _buildPointsRow(presenterPoints, testerPoints),
            const SizedBox(height: 28),
            _buildSectionTitle('إنجازاتي كعارض', 'المواعيد المقبولة — نقطة عن كل ساعة'),
            const SizedBox(height: 12),
            if (mySlots.isEmpty)
              _buildEmptyState('لا توجد مواعيد مقبولة بعد')
            else
              _buildCardsWrap(mySlots.map((s) => _buildSlotCard(s)).toList()),
            const SizedBox(height: 28),
            _buildSectionTitle('إنجازاتي كمختبر', 'الجلسات المقبولة — نقطة عن كل حزب ناجح'),
            const SizedBox(height: 12),
            if (mySessions.isEmpty)
              _buildEmptyState('لا توجد جلسات مقبولة بعد')
            else
              _buildCardsWrap(mySessions.map((s) => _buildSessionCard(s)).toList()),
          ],
        );
      },
    );
  }

  Widget _buildSectionTitle(String title, String subtitle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(title, textAlign: TextAlign.center, style: GoogleFonts.amiri(
          fontSize: 17, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
        const SizedBox(height: 3),
        Text(subtitle, textAlign: TextAlign.center, style: GoogleFonts.inter(
          fontSize: 11, fontWeight: FontWeight.w400, color: AppColors.textSecondary)),
      ],
    );
  }

  Widget _buildEmptyState(String message) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 24),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Center(
        child: Text(message, style: GoogleFonts.amiri(
          fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textSecondary)),
      ),
    );
  }

  Widget _buildPointsRow(int presenterPoints, int testerPoints) {
    return Row(
      children: [
        Expanded(
          child: _buildPointCard(
            icon: Icons.record_voice_over_rounded,
            iconBg: AppColors.primary.withValues(alpha: 0.12),
            iconColor: AppColors.primary,
            label: 'نقاط العارض',
            value: '$presenterPoints',
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: _buildPointCard(
            icon: Icons.headphones_rounded,
            iconBg: AppColors.confirmedGreen.withValues(alpha: 0.12),
            iconColor: AppColors.confirmedGreen,
            label: 'نقاط المختبر',
            value: '$testerPoints',
          ),
        ),
      ],
    );
  }

  Widget _buildPointCard({
    required IconData icon,
    required Color iconBg,
    required Color iconColor,
    required String label,
    required String value,
  }) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 16, offset: const Offset(0, 6)),
        ],
      ),
      child: Column(
        children: [
          Container(
            width: 44, height: 44,
            decoration: BoxDecoration(color: iconBg, borderRadius: BorderRadius.circular(14)),
            child: Icon(icon, size: 22, color: iconColor),
          ),
          const SizedBox(height: 10),
          Text(value, style: GoogleFonts.inter(fontSize: 26, fontWeight: FontWeight.w800, color: AppColors.textPrimary, height: 1)),
          const SizedBox(height: 6),
          Text(label, textAlign: TextAlign.center, style: GoogleFonts.amiri(
            fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.textSecondary)),
        ],
      ),
    );
  }

  Widget _buildCardsWrap(List<Widget> cards) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final cardWidth = (constraints.maxWidth - 12) / 2;
        return Wrap(
          spacing: 12,
          runSpacing: 12,
          children: cards.map((c) => SizedBox(width: cardWidth, child: c)).toList(),
        );
      },
    );
  }

  Widget _buildSlotCard(ScheduleModel s) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.confirmedGreenLight, AppColors.confirmedGreenLight.withValues(alpha: 0.5)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.confirmedGreen.withValues(alpha: 0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: AppColors.confirmedGreen.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(_timeRange(s.startTime), style: GoogleFonts.inter(
                  fontSize: 12, fontWeight: FontWeight.w800, color: AppColors.confirmedGreen)),
              ),
              const Spacer(),
              Icon(Icons.check_circle_rounded, size: 18, color: AppColors.confirmedGreen),
            ],
          ),
          const SizedBox(height: 10),
          Text(s.classroom, maxLines: 1, overflow: TextOverflow.ellipsis, style: GoogleFonts.amiri(
            fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
          const SizedBox(height: 2),
          Text(_formatDate(s.date), maxLines: 1, overflow: TextOverflow.ellipsis, style: GoogleFonts.inter(
            fontSize: 11, fontWeight: FontWeight.w500, color: AppColors.textSecondary)),
        ],
      ),
    );
  }

  Widget _buildSessionCard(ScheduleModel s) {
    final presenterName = _userNames[s.userId] ?? (s.userId.isEmpty ? 'عارض' : s.userId);
    return GestureDetector(
      onTap: () => _showPartiesDialog(s),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [AppColors.primarySoft, AppColors.primaryUltraLight],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.primary.withValues(alpha: 0.35)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(_timeRange(s.startTime), style: GoogleFonts.inter(
                    fontSize: 12, fontWeight: FontWeight.w800, color: AppColors.primary)),
                ),
                const Spacer(),
                Icon(Icons.chevron_left_rounded, size: 18, color: AppColors.textDisabled),
              ],
            ),
            const SizedBox(height: 10),
            Text(s.classroom, maxLines: 1, overflow: TextOverflow.ellipsis, style: GoogleFonts.amiri(
              fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
            const SizedBox(height: 2),
            Text('جلسة مع: $presenterName', maxLines: 1, overflow: TextOverflow.ellipsis, style: GoogleFonts.inter(
              fontSize: 11, fontWeight: FontWeight.w500, color: AppColors.textSecondary)),
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 7),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.7),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Center(
                child: Text('${s.successfulParties} حزب ناجح', style: GoogleFonts.amiri(
                  fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.primary)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Parties dialog ──────────────────────────────────────────

  Future<void> _showPartiesDialog(ScheduleModel s) async {
    final presenterName = _userNames[s.userId] ?? (s.userId.isEmpty ? 'عارض' : s.userId);
    var count = s.successfulParties;
    var saving = false;

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDlgState) {
          return AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
            backgroundColor: AppColors.surface,
            title: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.headphones_rounded, size: 22, color: AppColors.primary),
                const SizedBox(width: 10),
                Text('تسجيل الأحزاب الناجحة', textAlign: TextAlign.center, style: GoogleFonts.amiri(
                  fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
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
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.primary.withValues(alpha: 0.2)),
                  ),
                  child: Column(
                    children: [
                      Text('${_formatDate(s.date)} — ${_timeRange(s.startTime)} — ${s.classroom}',
                        textAlign: TextAlign.center, style: GoogleFonts.amiri(
                          fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                      const SizedBox(height: 3),
                      Text('العارض: $presenterName', textAlign: TextAlign.center, style: GoogleFonts.inter(
                        fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.textSecondary)),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  decoration: BoxDecoration(
                    color: AppColors.pendingOrangeLight,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.pendingOrange.withValues(alpha: 0.3)),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.info_outline_rounded, size: 18, color: AppColors.pendingOrange),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text('الحزب الناجح هو الذي لم يتجاوز 10 اشعارات',
                          style: GoogleFonts.amiri(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.pendingOrange)),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                Text('عدد الأحزاب الناجحة', style: GoogleFonts.amiri(
                  fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _buildStepperButton(
                      icon: Icons.remove_rounded,
                      onTap: count > 0 ? () => setDlgState(() => count--) : null,
                    ),
                    SizedBox(
                      width: 110,
                      child: Center(
                        child: Text('$count', style: GoogleFonts.inter(
                          fontSize: 40, fontWeight: FontWeight.w800, color: AppColors.primary, height: 1)),
                      ),
                    ),
                    _buildStepperButton(
                      icon: Icons.add_rounded,
                      onTap: count < 99 ? () => setDlgState(() => count++) : null,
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
                          side: BorderSide(color: AppColors.border),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        ),
                        child: Text('إلغاء', style: GoogleFonts.amiri(fontSize: 15, fontWeight: FontWeight.w600, color: AppColors.textSecondary)),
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
                                await _service.updateSuccessfulParties(s.id, count);
                                if (ctx.mounted) {
                                  Navigator.pop(ctx);
                                  PremiumSnackbar.show(ctx, 'تم تسجيل الأحزاب الناجحة');
                                }
                              },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        ),
                        child: saving
                            ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                            : Text('حفظ', style: GoogleFonts.amiri(fontSize: 15, fontWeight: FontWeight.w700, color: Colors.white)),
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
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 52, height: 52,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: onTap == null
                ? [AppColors.disabled, AppColors.disabled]
                : [AppColors.primary, AppColors.primary.withValues(alpha: 0.8)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          shape: BoxShape.circle,
          boxShadow: onTap == null
              ? null
              : [BoxShadow(color: AppColors.primary.withValues(alpha: 0.3), blurRadius: 10, offset: const Offset(0, 4))],
        ),
        child: Icon(icon, size: 26, color: onTap == null ? AppColors.textDisabled : Colors.white),
      ),
    );
  }

  // ── History section ─────────────────────────────────────────

  Widget _buildHistorySection() {
    return StreamBuilder<List<CompetitionModel>>(
      stream: widget.compService.listenCompetitions(),
      builder: (context, compSnap) {
        final allComps = compSnap.data ?? [];
        final oldComps = allComps.where((c) => !c.isActive).toList();
        if (oldComps.isEmpty) return const SizedBox.shrink();

        return StreamBuilder<List<AchievementHistory>>(
          stream: widget.compService.listenAchievementsHistory(),
          builder: (context, histSnap) {
            final history = histSnap.data ?? [];
            final byCompId = <String, AchievementHistory>{};
            for (final h in history) {
              byCompId.putIfAbsent(h.competitionId, () => h);
            }

            return Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text(
                  oldComps.length > 1 ? 'إنجازات سابقة' : 'إنجاز سابق',
                  style: GoogleFonts.amiri(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textSecondary),
                ),
                const SizedBox(height: 12),
                ...oldComps.map((comp) {
                  final snapshot = byCompId[comp.id];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: _AchievementBadge(
                      comp: comp,
                      history: snapshot,
                      colors: CompetitionColors.gradient(comp.colorIndex),
                      onTap: snapshot != null ? () => _showHistoryDialog(comp, snapshot) : null,
                    ),
                  );
                }),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _showHistoryDialog(CompetitionModel comp, AchievementHistory history) async {
    final uid = _uid;
    final colors = CompetitionColors.gradient(comp.colorIndex);
    final myPresenter = history.presenterAchievements[uid] ?? 0;
    final myTester = history.testerAchievements[uid] ?? 0;
    final myPresenterSessions = history.presenterSessions[uid] ?? [];
    final myTesterSessions = history.testerSessions[uid] ?? [];

    await _loadNames(myTesterSessions.map((s) => s.presenterId).toList());
    if (!mounted) return;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [colors[0].withValues(alpha: 0.04), AppColors.background],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Center(
                  child: Container(
                    width: 40, height: 4,
                    margin: const EdgeInsets.only(bottom: 16),
                    decoration: BoxDecoration(
                      color: colors[0].withValues(alpha: 0.3),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                Center(
                  child: Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(colors: colors, begin: Alignment.topLeft, end: Alignment.bottomRight),
                    ),
                    child: const Center(
                      child: Icon(Icons.emoji_events_rounded, size: 32, color: Colors.white),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  comp.title,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.amiri(fontSize: 22, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
                ),
                const SizedBox(height: 4),
                Text(
                  '${_formatDate(comp.startDate)} — ${_formatDate(comp.endDate)}',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w500, color: AppColors.textSecondary),
                ),
                const SizedBox(height: 24),
                _buildHistoryStat(
                  icon: Icons.record_voice_over_rounded,
                  color: AppColors.primary,
                  label: 'إنجازي كعارض',
                  value: myPresenter,
                  unit: 'نقطة',
                  detail: myPresenterSessions.isNotEmpty ? '${myPresenterSessions.length} موعد مقبول' : null,
                ),
                if (myPresenterSessions.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  ...myPresenterSessions.map((s) => _buildHistorySessionRow(s, colors, isTester: false)),
                ],
                const SizedBox(height: 14),
                _buildHistoryStat(
                  icon: Icons.headphones_rounded,
                  color: AppColors.confirmedGreen,
                  label: 'إنجازي كمختبر',
                  value: myTester,
                  unit: 'نقطة',
                  detail: myTesterSessions.isNotEmpty ? '${myTesterSessions.length} جلسة' : null,
                ),
                if (myTesterSessions.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  ...myTesterSessions.map((s) => _buildHistorySessionRow(s, colors, isTester: true)),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHistorySessionRow(AchievementSession s, List<Color> colors, {required bool isTester}) {
    final presenterName = isTester ? (_userNames[s.presenterId] ?? (s.presenterId.isEmpty ? 'عارض' : s.presenterId)) : null;
    final accent = isTester ? AppColors.confirmedGreen : AppColors.primary;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colors[0].withValues(alpha: 0.15)),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 12, offset: const Offset(0, 4)),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 40, height: 40,
            decoration: BoxDecoration(color: accent.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(12)),
            child: Icon(
              isTester ? Icons.headphones_rounded : Icons.record_voice_over_rounded,
              size: 20, color: accent,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${_formatDate(s.date)} — ${_timeRange(s.startTime)} — ${s.classroom}',
                  maxLines: 2, overflow: TextOverflow.ellipsis, style: GoogleFonts.amiri(
                    fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                if (isTester) ...[
                  const SizedBox(height: 2),
                  Text('جلسة مع: $presenterName', maxLines: 1, overflow: TextOverflow.ellipsis, style: GoogleFonts.inter(
                    fontSize: 11, fontWeight: FontWeight.w500, color: AppColors.textSecondary)),
                ],
              ],
            ),
          ),
          if (isTester) ...[
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(color: accent.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(10)),
              child: Text('${s.parties} حزب', style: GoogleFonts.amiri(
                fontSize: 12, fontWeight: FontWeight.w700, color: accent)),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildHistoryStat({
    required IconData icon,
    required Color color,
    required String label,
    required int value,
    required String unit,
    String? detail,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: color.withValues(alpha: 0.2)),
        boxShadow: [
          BoxShadow(color: color.withValues(alpha: 0.06), blurRadius: 16, offset: const Offset(0, 6)),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 44, height: 44,
            decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(14)),
            child: Icon(icon, size: 22, color: color),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: GoogleFonts.amiri(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                if (detail != null) ...[
                  const SizedBox(height: 2),
                  Text(detail, style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.w500, color: AppColors.textSecondary)),
                ],
              ],
            ),
          ),
          Text('$value $unit', style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w800, color: color)),
        ],
      ),
    );
  }
}

// ── History badge ──────────────────────────────────────────────

class _AchievementBadge extends StatelessWidget {
  final CompetitionModel comp;
  final AchievementHistory? history;
  final List<Color> colors;
  final VoidCallback? onTap;

  const _AchievementBadge({
    required this.comp,
    required this.history,
    required this.colors,
    this.onTap,
  });

  String _formatDate(DateTime dt) => '${dt.day}/${dt.month}/${dt.year}';

  @override
  Widget build(BuildContext context) {
    final hasHistory = history != null;
    return GestureDetector(
      onTap: hasHistory ? onTap : null,
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: colors,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(22),
          boxShadow: [
            BoxShadow(color: colors[0].withValues(alpha: 0.3), blurRadius: 20, offset: const Offset(0, 8)),
          ],
        ),
        child: Stack(
          children: [
            Positioned(
              top: -24,
              right: -24,
              child: Container(
                width: 90,
                height: 90,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.08),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 16),
              child: Row(
                children: [
                  Container(
                    width: 46, height: 46,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withValues(alpha: 0.2),
                    ),
                    child: Icon(
                      Icons.emoji_events_rounded,
                      size: 22,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(comp.title, maxLines: 2, overflow: TextOverflow.ellipsis, style: GoogleFonts.amiri(
                          fontSize: 17, fontWeight: FontWeight.w800, color: Colors.white, height: 1.25)),
                        const SizedBox(height: 4),
                        Text(
                          '${_formatDate(comp.startDate)} — ${_formatDate(comp.endDate)}',
                          style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.w500, color: Colors.white.withValues(alpha: 0.8)),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  if (hasHistory)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text('إنجازاتي', style: GoogleFonts.amiri(
                        fontSize: 12, fontWeight: FontWeight.w700, color: Colors.white)),
                    )
                  else
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text('لا توجد إنجازات', style: GoogleFonts.amiri(
                        fontSize: 11, fontWeight: FontWeight.w600, color: Colors.white.withValues(alpha: 0.6))),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
