import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../theme/app_colors.dart';
import '../theme/app_ui.dart';
import '../models/competition_model.dart';
import '../models/schedule_model.dart';
import '../services/competition_service.dart';
import '../services/firestore_service.dart';
import '../widgets/premium_widgets.dart';
import '../widgets/paper_calendar.dart';
import '../widgets/competition_day_calendar.dart';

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

  DateTime? _selectedDate;
  int _calMonth = 0;
  int _calYear = 0;

  String get _uid => _auth.currentUser?.uid ?? '';

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _calMonth = now.month;
    _calYear = now.year;
    _selectedDate = DateTime(now.year, now.month, now.day);
  }

  bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  String _dayKey(DateTime d) => '${d.year}-${d.month}-${d.day}';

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

  int _calcSessionHours(AchievementSession s) {
    final parts1 = s.startTime.split(':');
    final parts2 = s.endTime.split(':');
    if (parts1.length != 2 || parts2.length != 2) return 1;
    final h1 = int.tryParse(parts1[0]) ?? 0;
    final m1 = int.tryParse(parts1[1]) ?? 0;
    final h2 = int.tryParse(parts2[0]) ?? 0;
    final m2 = int.tryParse(parts2[1]) ?? 0;
    return ((h2 * 60 + m2) - (h1 * 60 + m1)) ~/ 60;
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
      padding: const EdgeInsets.fromLTRB(24, 32, 24, 28),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border, width: AppUI.borderWidth),
        boxShadow: [AppUI.hardShadow(offset: const Offset(5, 5))],
      ),
      child: Column(
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: AppColors.primarySoft,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.border, width: AppUI.borderWidth),
            ),
            child: const Icon(Icons.emoji_events_rounded, size: 36, color: AppColors.primaryDark),
          ),
          const SizedBox(height: 16),
          Text(
            'لا يوجد برنامج تسميع حالي',
            textAlign: TextAlign.center,
            style: GoogleFonts.cairo(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'ستظهر إنجازاتك هنا عند بدء مسابقة جديدة',
            textAlign: TextAlign.center,
            style: GoogleFonts.cairo(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBanner(CompetitionModel comp) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(24, 22, 24, 22),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.border, width: AppUI.borderWidth),
        boxShadow: [AppUI.hardShadow(offset: const Offset(6, 6))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.border, width: AppUI.borderWidth),
                ),
                child: const Icon(Icons.emoji_events_rounded, size: 22, color: AppColors.primary),
              ),
              const SizedBox(width: 12),
              Flexible(
                child: Text(comp.title,
                  textAlign: TextAlign.center,
                      style: GoogleFonts.cairo(fontSize: 22, fontWeight: FontWeight.w800, color: AppColors.textPrimary, height: 1.3),
                  maxLines: 2, overflow: TextOverflow.ellipsis),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.border, width: AppUI.borderWidth),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.date_range_rounded, size: 16, color: AppColors.textPrimary),
                const SizedBox(width: 8),
                Text(
                  '${_formatDate(comp.startDate)} — ${_formatDate(comp.endDate)}',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.cairo(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── Active competition content ──────────────────────────────

  Stream<List<ScheduleModel>> _confirmedStream(CompetitionModel comp) {
    var fallbackUsed = false;
    return _service.listenConfirmedSchedules(comp.id).map((data) {
      fallbackUsed = true;
      return data;
    }).timeout(
      const Duration(seconds: 15),
      onTimeout: (sink) {
        if (fallbackUsed) return;
        _service.getConfirmedSchedulesOnce(comp.id).then(sink.add);
      },
    );
  }

  Widget _buildActiveContent(CompetitionModel comp) {
    return StreamBuilder<List<ScheduleModel>>(
      stream: _confirmedStream(comp),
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
                    textAlign: TextAlign.center, style: GoogleFonts.cairo(fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.textSecondary)),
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
        final mySlotsAll = schedules.where((s) => s.presenterUid == uid).toList();
        final mySessionsAll = schedules.where((s) => s.testerUid == uid).toList();
        final mySlots = _selectedDate == null
            ? mySlotsAll
            : mySlotsAll.where((s) => _sameDay(s.date, _selectedDate!)).toList();
        final mySessions = _selectedDate == null
            ? mySessionsAll
            : mySessionsAll.where((s) => _sameDay(s.date, _selectedDate!)).toList();
        debugPrint('[ach] comp=${comp.id} confirmedCount=${schedules.length} mySlots=${mySlots.length} mySessions=${mySessions.length}');
        for (final s in schedules) {
          debugPrint('[ach] sched id=${s.id} status=${s.status} comp=${s.competitionId} user=${s.userId} bookedBy=${s.bookedBy} room=${s.classroom}');
        }
        _loadNames([
          ...mySlots.map((s) => s.userId),
          ...mySlots.map((s) => s.bookedBy ?? ''),
          ...mySessions.map((s) => s.userId),
          ...mySessions.map((s) => s.bookedBy ?? ''),
        ]);
        if (_loadingNames) {
          return const Center(child: CircularProgressIndicator(color: AppColors.primary));
        }

        final presenterPoints = mySlots.fold<int>(0, (sum, s) => sum + _calcHours(s));
        final testerPoints = mySessions.fold<int>(0, (sum, s) => sum + s.successfulParties);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            _buildAchievementCalendar(mySlotsAll, mySessionsAll),
            const SizedBox(height: 26),
            _buildPointsRow(presenterPoints, testerPoints),
            const SizedBox(height: 28),
            _buildSectionTitle('إنجازاتي كعارض', 'نقطة عن كل ساعة'),
            const SizedBox(height: 12),
            _buildHoursBox(presenterPoints),
            const SizedBox(height: 12),
            if (mySlots.isEmpty)
              _buildEmptyState('لا توجد مواعيد مقبولة بعد')
            else
              _buildCardsWrap(mySlots.map((s) => _buildSlotCard(s)).toList()),
            const SizedBox(height: 28),
            _buildSectionTitle('إنجازاتي كمسمع', 'نقطة عن كل حزب ناجح'),
            const SizedBox(height: 12),
            if (mySessions.isEmpty)
              _buildEmptyState('لا توجد جلسات مقبولة بعد')
            else
              _buildCardsWrap(mySessions.map((s) => _buildSessionCard(s, readOnly: true)).toList()),
          ],
        );
      },
    );
  }

  // ── Orange achievement calendar ────────────────────────────

  Widget _buildAchievementCalendar(List<ScheduleModel> mySlots, List<ScheduleModel> mySessions) {
    final activeDays = <String>{};
    for (final s in mySlots) {
      activeDays.add(_dayKey(s.date));
    }
    for (final s in mySessions) {
      activeDays.add(_dayKey(s.date));
    }
    final today = DateTime.now();

    final firstDay = DateTime(_calYear, _calMonth, 1);
    final totalDays = DateTime(_calYear, _calMonth + 1, 0).day;
    final startWeekday = firstDay.weekday - 1;

    final cells = <int>[];
    for (var i = 0; i < startWeekday; i++) {
      cells.add(0);
    }
    for (var i = 1; i <= totalDays; i++) {
      cells.add(i);
    }
    while (cells.length % 7 != 0) {
      cells.add(0);
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
      decoration: AppUI.card(radius: 12),
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildCalNavButton(Icons.chevron_left_rounded, () {
                  setState(() {
                    if (_calMonth == 1) {
                      _calMonth = 12;
                      _calYear--;
                    } else {
                      _calMonth--;
                    }
                  });
                }),
                Text('${monthsAr[_calMonth - 1]} $_calYear', style: GoogleFonts.cairo(
                  fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.textPrimary)),
                _buildCalNavButton(Icons.chevron_right_rounded, () {
                  setState(() {
                    if (_calMonth == 12) {
                      _calMonth = 1;
                      _calYear++;
                    } else {
                      _calMonth++;
                    }
                  });
                }),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: ['الإثنين', 'الثلاثاء', 'الأربعاء', 'الخميس', 'الجمعة', 'السبت', 'الأحد'].map((d) =>
                Expanded(
                  child: Center(
                    child: Text(d, style: GoogleFonts.cairo(
                      fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.textSecondary)),
                  ),
                ),
              ).toList(),
            ),
            const SizedBox(height: 4),
            ...List.generate(cells.length ~/ 7, (row) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 2),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: List.generate(7, (col) {
                    final day = cells[row * 7 + col];
                    if (day == 0) return const Expanded(child: SizedBox(height: 34));
                    final date = DateTime(_calYear, _calMonth, day);
                    final key = _dayKey(date);
                    final isToday = _sameDay(date, today);
                    final isSelected = _selectedDate != null && _sameDay(date, _selectedDate!);
                    final hasActive = activeDays.contains(key);
                    return Expanded(
                      child: Center(
                        child: GestureDetector(
                          onTap: () => setState(() {
                            _selectedDate = isSelected ? null : DateTime(_calYear, _calMonth, day);
                          }),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            width: 30,
                            height: 34,
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? AppColors.primary
                                  : (isToday ? AppColors.primaryLight : Colors.transparent),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: isSelected
                                    ? AppColors.border
                                    : (isToday ? AppColors.primaryLight : Colors.transparent),
                                width: AppUI.borderWidth,
                              ),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text('$day', style: GoogleFonts.cairo(
                                  fontSize: 12,
                                  fontWeight: isSelected ? FontWeight.w800 : FontWeight.w700,
                                  color: isSelected
                                      ? AppColors.textPrimary
                                      : (isToday ? AppColors.primaryDark : AppColors.textPrimary),
                                )),
                                const SizedBox(height: 2),
                                Container(
                                  width: 4,
                                  height: 4,
                                  decoration: BoxDecoration(
                                    color: hasActive
                                        ? (isSelected ? AppColors.surface : AppColors.primaryDark)
                                        : Colors.transparent,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  }),
                ),
              );
            }),
            if (_selectedDate != null) ...[
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.primarySoft,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.border, width: AppUI.borderWidth),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.event_available_rounded, size: 16, color: AppColors.primaryDark),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text('إنجازات يوم ${_formatDate(_selectedDate!)}', textAlign: TextAlign.center, style: GoogleFonts.cairo(
                        fontSize: 13, fontWeight: FontWeight.w800, color: AppColors.textPrimary)),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 8),
            _buildShowAllChip(),
          ],
        ),
      ),
    );
  }

  Widget _buildCalNavButton(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(5),
        decoration: AppUI.chip(color: AppColors.surface),
        child: Icon(icon, size: 16, color: AppColors.textPrimary),
      ),
    );
  }

  Widget _buildShowAllChip() {
    final hasFilter = _selectedDate != null;
    return GestureDetector(
      onTap: hasFilter ? () => setState(() => _selectedDate = null) : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: AppUI.button(
          color: AppColors.primary,
          radius: 12,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              hasFilter ? Icons.view_agenda_rounded : Icons.event_note_rounded,
              size: 16,
              color: AppColors.textPrimary,
            ),
            const SizedBox(width: 8),
            Text(
              hasFilter ? 'عرض كل الإنجازات' : 'أنت تشاهد كل الإنجازات',
              style: GoogleFonts.cairo(
                fontSize: 13,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHoursBox(int hours) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.blue,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border, width: AppUI.borderWidth),
        boxShadow: [AppUI.hardShadow(offset: const Offset(3, 3))],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.schedule_rounded, size: 20, color: AppColors.onInk),
          const SizedBox(width: 10),
          Text('$hours', style: GoogleFonts.cairo(
            fontSize: 26, fontWeight: FontWeight.w800, color: AppColors.onInk, height: 1)),
          const SizedBox(width: 8),
          Text('ساعة', style: GoogleFonts.cairo(
            fontSize: 14, fontWeight: FontWeight.w800, color: AppColors.onInk)),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title, String subtitle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(title, textAlign: TextAlign.center, style: GoogleFonts.cairo(
          fontSize: 17, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
        const SizedBox(height: 3),
        Text(subtitle, textAlign: TextAlign.center, style: GoogleFonts.cairo(
          fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textSecondary)),
      ],
    );
  }

  Widget _buildEmptyState(String message) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 24),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border, width: AppUI.borderWidth),
      ),
      child: Center(
        child: Text(message, style: GoogleFonts.cairo(
          fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textSecondary)),
      ),
    );
  }

  Widget _buildPointsRow(int presenterPoints, int testerPoints) {
    return Row(
      children: [
        Expanded(
          child: _buildPointCard(
            icon: Icons.record_voice_over_rounded,
            iconBg: AppColors.blueLight,
            iconColor: AppColors.blueDark,
            label: 'نقاط العارض',
            value: '$presenterPoints',
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: _buildPointCard(
            icon: Icons.headphones_rounded,
            iconBg: AppColors.yellow,
            iconColor: AppColors.yellowDark,
            label: 'نقاط المسمع',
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
        border: Border.all(color: AppColors.border, width: AppUI.borderWidth),
        boxShadow: [AppUI.hardShadow(offset: const Offset(4, 4))],
      ),
      child: Column(
        children: [
          Container(
            width: 44, height: 44,
            decoration: BoxDecoration(
              color: iconBg,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.border, width: AppUI.borderWidth),
            ),
            child: Icon(icon, size: 22, color: iconColor),
          ),
          const SizedBox(height: 10),
          Text(value, style: GoogleFonts.cairo(fontSize: 26, fontWeight: FontWeight.w800, color: AppColors.textPrimary, height: 1)),
          const SizedBox(height: 6),
          Text(label, textAlign: TextAlign.center, style: GoogleFonts.cairo(
            fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textSecondary)),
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
    final testerName = _userNames[s.testerUid] ?? (s.testerUid.isEmpty ? '…' : s.testerUid);
    final isBooked = s.bookedBy != null && s.bookedBy!.isNotEmpty;
    return GestureDetector(
      onTap: isBooked ? () => _showPartiesDialog(s) : null,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.blue,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border, width: AppUI.borderWidth),
          boxShadow: [AppUI.hardShadow(offset: const Offset(3, 3))],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppColors.border, width: AppUI.borderWidth),
                  ),
                  child: Text(_timeRange(s.startTime), style: GoogleFonts.cairo(
                    fontSize: 12, fontWeight: FontWeight.w800, color: AppColors.blueDark)),
                ),
                const Spacer(),
                Icon(Icons.check_circle_rounded, size: 18, color: AppColors.onInk),
              ],
            ),
            const SizedBox(height: 10),
            Text(s.classroom, maxLines: 1, overflow: TextOverflow.ellipsis, style: GoogleFonts.cairo(
              fontSize: 15, fontWeight: FontWeight.w800, color: AppColors.onInk)),
            const SizedBox(height: 2),
            Text('مع: $testerName', maxLines: 1, overflow: TextOverflow.ellipsis, style: GoogleFonts.cairo(
              fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.onInk.withValues(alpha: 0.85))),
            const SizedBox(height: 2),
            Text(_formatDate(s.date), maxLines: 1, overflow: TextOverflow.ellipsis, style: GoogleFonts.cairo(
              fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.onInk.withValues(alpha: 0.75))),
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 7),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.border, width: AppUI.borderWidth),
              ),
              child: Center(
                child: Text(
                  isBooked ? '${s.successfulParties} حزب ناجح' : 'بانتظار المسمع',
                  style: GoogleFonts.cairo(
                    fontSize: 12, fontWeight: FontWeight.w800, color: AppColors.blueDark),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSessionCard(ScheduleModel s, {bool readOnly = false}) {
    final presenterName = _userNames[s.presenterUid] ?? (s.presenterUid.isEmpty ? 'عارض' : s.presenterUid);
    final testerName = _userNames[s.testerUid] ?? (s.testerUid.isEmpty ? 'مسمع' : s.testerUid);
    return GestureDetector(
      onTap: readOnly ? null : () => _showPartiesDialog(s),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.yellow,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border, width: AppUI.borderWidth),
          boxShadow: [AppUI.hardShadow(offset: const Offset(3, 3))],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppColors.border, width: AppUI.borderWidth),
                  ),
                  child: Text(_timeRange(s.startTime), style: GoogleFonts.cairo(
                    fontSize: 12, fontWeight: FontWeight.w800, color: AppColors.yellowDark)),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(s.classroom, maxLines: 1, overflow: TextOverflow.ellipsis, style: GoogleFonts.cairo(
              fontSize: 15, fontWeight: FontWeight.w800, color: AppColors.textPrimary)),
            const SizedBox(height: 2),
            Text(readOnly ? 'جلسة مع: $presenterName' : 'المسمع: $testerName', maxLines: 1, overflow: TextOverflow.ellipsis, style: GoogleFonts.cairo(
              fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.textSecondary)),
            const SizedBox(height: 2),
            Text(_formatDate(s.date), maxLines: 1, overflow: TextOverflow.ellipsis, style: GoogleFonts.cairo(
              fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.textSecondary)),
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 7),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.border, width: AppUI.borderWidth),
              ),
              child: Center(
                child: Text('${s.successfulParties} حزب ناجح', style: GoogleFonts.cairo(
                  fontSize: 12, fontWeight: FontWeight.w800, color: AppColors.yellowDark)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Parties dialog ──────────────────────────────────────────

  Future<void> _showPartiesDialog(ScheduleModel s) async {
    final testerName = _userNames[s.testerUid] ?? (s.testerUid.isEmpty ? 'مسمع' : s.testerUid);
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
                      onTap: count > 0 ? () => setDlgState(() => count--) : null,
                    ),
                    SizedBox(
                      width: 110,
                      child: Center(
                        child: Text('$count', style: GoogleFonts.cairo(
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
                                await _service.updateSuccessfulParties(s.id, count);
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
                AppUI.sectionHeader(
                  oldComps.length > 1 ? 'إنجازات سابقة' : 'إنجاز سابق',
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
    final myPresenterSessions = (history.presenterSessions[uid] ?? []).toList();
    final myTesterSessions = (history.testerSessions[uid] ?? []).toList();

    await _loadNames(myTesterSessions.map((s) => s.presenterId).toList());
    if (!mounted) return;

    showDialog<void>(
      context: context,
      builder: (_) {
        DateTime? day;
        return StatefulBuilder(
          builder: (ctx, setDlgState) {
            final shownPresenter = day == null
                ? myPresenterSessions
                : myPresenterSessions.where((s) => _sameDay(s.date, day!)).toList();
            final shownTester = day == null
                ? myTesterSessions
                : myTesterSessions.where((s) => _sameDay(s.date, day!)).toList();
            final presenterPoints = shownPresenter.fold<int>(0, (sum, s) => sum + _calcSessionHours(s));
            final testerPoints = shownTester.fold<int>(0, (sum, s) => sum + s.parties);
            final activeDates = <DateTime>{
              for (final s in [...myPresenterSessions, ...myTesterSessions])
                DateTime(s.date.year, s.date.month, s.date.day),
            };

            return Dialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppUI.cardRadius),
                side: const BorderSide(color: AppColors.border, width: AppUI.borderWidth),
              ),
              backgroundColor: AppColors.surface,
              insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
              child: ConstrainedBox(
                constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.88),
                child: SafeArea(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Container(
                          width: 64,
                          height: 64,
                          decoration: BoxDecoration(
                            color: AppColors.primary,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: AppColors.border, width: AppUI.borderWidth),
                            boxShadow: [AppUI.hardShadow(offset: const Offset(3, 3))],
                          ),
                          child: const Icon(Icons.emoji_events_rounded, size: 32, color: AppColors.surface),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          comp.title,
                          textAlign: TextAlign.center,
                          style: GoogleFonts.cairo(fontSize: 22, fontWeight: FontWeight.w800, color: AppColors.textPrimary),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${_formatDate(comp.startDate)} — ${_formatDate(comp.endDate)}',
                          textAlign: TextAlign.center,
                          style: GoogleFonts.cairo(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textSecondary),
                        ),
                        const SizedBox(height: 16),
                        AppUI.sectionHeader('أداء يوم محدد'),
                        const SizedBox(height: 12),
                        CompetitionDayCalendar(
                          start: comp.startDate,
                          end: comp.endDate,
                          activeDates: activeDates,
                          selected: day ?? DateTime(comp.startDate.year, comp.startDate.month, comp.startDate.day),
                          onSelected: (d) => setDlgState(() => day = d),
                        ),
                        const SizedBox(height: 16),
                        if (day != null) ...[
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
                            decoration: BoxDecoration(
                              color: AppColors.primarySoft,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: AppColors.border, width: AppUI.borderWidth),
                            ),
                            child: Text(
                              'أداء يوم ${_formatDate(day!)}',
                              textAlign: TextAlign.center,
                              style: GoogleFonts.cairo(
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                                color: AppColors.primaryDark,
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                        ],
                        _buildHistoryStat(
                          icon: Icons.record_voice_over_rounded,
                          color: AppColors.primary,
                          label: day == null ? 'إنجازي كعارض' : 'إنجازي كعارض في هذا اليوم',
                          value: presenterPoints,
                          unit: 'نقطة',
                          detail: shownPresenter.isNotEmpty ? '${shownPresenter.length} موعد مقبول' : null,
                        ),
                        if (shownPresenter.isNotEmpty) ...[
                          const SizedBox(height: 12),
                          ...shownPresenter.map((s) => _buildHistorySessionRow(s, isTester: false)),
                        ],
                        const SizedBox(height: 14),
                        _buildHistoryStat(
                          icon: Icons.headphones_rounded,
                          color: AppColors.gold,
                          label: day == null ? 'إنجازي كمسمع' : 'إنجازي كمسمع في هذا اليوم',
                          value: testerPoints,
                          unit: 'نقطة',
                          detail: shownTester.isNotEmpty ? '${shownTester.length} جلسة' : null,
                        ),
                        if (shownTester.isNotEmpty) ...[
                          const SizedBox(height: 12),
                          ...shownTester.map((s) => _buildHistorySessionRow(s, isTester: true)),
                        ],
                        const SizedBox(height: 16),
                        GestureDetector(
                          onTap: day != null ? () => setDlgState(() => day = null) : null,
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                            decoration: AppUI.button(
                              color: AppColors.primary,
                              radius: 12,
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  day != null ? Icons.view_agenda_rounded : Icons.event_note_rounded,
                                  size: 16,
                                  color: AppColors.textPrimary,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  day != null ? 'عرض كل الإنجازات' : 'أنت تشاهد كل الإنجازات',
                                  style: GoogleFonts.cairo(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildHistorySessionRow(AchievementSession s, {required bool isTester}) {
    final presenterName = isTester ? (_userNames[s.presenterId] ?? (s.presenterId.isEmpty ? 'عارض' : s.presenterId)) : null;
    final accent = isTester ? AppColors.gold : AppColors.primary;
    final accentBg = isTester ? accent : accent.withValues(alpha: 0.12);
    final accentContent = isTester ? AppColors.textPrimary : accent;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border, width: AppUI.borderWidth),
        boxShadow: [AppUI.hardShadow(offset: const Offset(3, 3))],
      ),
      child: Row(
        children: [
          Container(
            width: 40, height: 40,
            decoration: BoxDecoration(
              color: accentBg,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.border, width: AppUI.borderWidth),
            ),
            child: Icon(
              isTester ? Icons.headphones_rounded : Icons.record_voice_over_rounded,
              size: 20, color: accentContent,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${_formatDate(s.date)} — ${_timeRange(s.startTime)} — ${s.classroom}',
                  maxLines: 2, overflow: TextOverflow.ellipsis, style: GoogleFonts.cairo(
                    fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                if (isTester) ...[
                  const SizedBox(height: 2),
                  Text('جلسة مع: $presenterName', maxLines: 1, overflow: TextOverflow.ellipsis, style: GoogleFonts.cairo(
                    fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.textSecondary)),
                ],
              ],
            ),
          ),
          if (isTester) ...[
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: accentBg,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.border, width: AppUI.borderWidth),
              ),
              child: Text('${s.parties} حزب', style: GoogleFonts.cairo(
                fontSize: 12, fontWeight: FontWeight.w800, color: accentContent)),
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
    final isGold = color == AppColors.gold;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border, width: AppUI.borderWidth),
        boxShadow: [AppUI.hardShadow(offset: const Offset(4, 4))],
      ),
      child: Row(
        children: [
          Container(
            width: 44, height: 44,
            decoration: BoxDecoration(
              color: isGold ? color : color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.border, width: AppUI.borderWidth),
            ),
            child: Icon(icon, size: 22, color: isGold ? AppColors.textPrimary : color),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: GoogleFonts.cairo(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                if (detail != null) ...[
                  const SizedBox(height: 2),
                  Text(detail, style: GoogleFonts.cairo(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.textSecondary)),
                ],
              ],
            ),
          ),
          Text('$value $unit', style: GoogleFonts.cairo(fontSize: 16, fontWeight: FontWeight.w800, color: color)),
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
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 16),
        decoration: BoxDecoration(
          color: colors[0],
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.border, width: AppUI.borderWidth),
          boxShadow: [AppUI.hardShadow(offset: const Offset(5, 5))],
        ),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  width: 54, height: 54,
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.border, width: AppUI.borderWidth),
                  ),
                  child: const Icon(
                    Icons.emoji_events_rounded,
                    size: 30,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(comp.title, maxLines: 2, overflow: TextOverflow.ellipsis, style: GoogleFonts.cairo(
                        fontSize: 19, fontWeight: FontWeight.w800, color: AppColors.textPrimary, height: 1.25)),
                      const SizedBox(height: 4),
                      Text(
                        '${_formatDate(comp.startDate)} — ${_formatDate(comp.endDate)}',
                        style: GoogleFonts.cairo(fontSize: 12, fontWeight: FontWeight.w800, color: AppColors.textPrimary),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.border, width: AppUI.borderWidth),
                boxShadow: [AppUI.hardShadow(offset: const Offset(3, 3))],
              ),
              child: Center(
                child: hasHistory
                    ? Text('إنجازاتي', style: GoogleFonts.cairo(
                        fontSize: 13, fontWeight: FontWeight.w800, color: AppColors.primaryDark))
                    : Text('لا توجد إنجازات', style: GoogleFonts.cairo(
                        fontSize: 13, fontWeight: FontWeight.w800, color: AppColors.textSecondary)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
