import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../theme/app_colors.dart';
import '../models/competition_model.dart';
import '../models/schedule_model.dart';
import '../services/firestore_service.dart';
import '../widgets/schedule_calendar.dart';
import '../widgets/premium_widgets.dart';
import '../widgets/paper_calendar.dart';

class PresenterMode extends StatefulWidget {
  final CompetitionModel? activeComp;
  final DateTime weekStart;
  final ValueChanged<DateTime>? onWeekChanged;

  const PresenterMode({
    super.key,
    this.activeComp,
    required this.weekStart,
    this.onWeekChanged,
  });

  @override
  State<PresenterMode> createState() => _PresenterModeState();
}

class _PresenterModeState extends State<PresenterMode> {
  final _service = FirestoreService();
  final _auth = FirebaseAuth.instance;
  List<ScheduleModel> _schedules = [];
  Map<String, String> _userNames = {};
  bool _loadingNames = true;

  bool get _canSchedule => widget.activeComp?.isActive == true;

  Future<void> _loadUserNames() async {
    final uids = <String>{};
    for (final s in _schedules) {
      if (s.bookedBy != null) uids.add(s.bookedBy!);
      uids.add(s.userId);
    }
    if (uids.isEmpty) {
      if (mounted && _loadingNames) setState(() => _loadingNames = false);
      return;
    }
    final missing = uids.where((u) => !_userNames.containsKey(u)).toList();
    if (missing.isEmpty) {
      if (mounted && _loadingNames) setState(() => _loadingNames = false);
      return;
    }
    final names = await _service.getUserNames(missing);
    if (mounted) setState(() {
      _userNames.addAll(names);
      _loadingNames = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            Expanded(
              child: StreamBuilder<List<ScheduleModel>>(
                stream: _service.listenToSchedules(widget.weekStart).timeout(
                  const Duration(seconds: 15),
                  onTimeout: (sink) {
                    _service.getSchedulesOnce(widget.weekStart).then((list) {
                      sink.add(list);
                    });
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
                  _schedules = snapshot.data ?? [];
                  _loadUserNames();
                  if (_loadingNames) {
                    return const Center(child: CircularProgressIndicator(color: AppColors.primary));
                  }
                  return ScheduleCalendar(
                    weekStart: widget.weekStart,
                    schedules: _schedules,
                    currentUserId: _auth.currentUser!.uid,
                    userNames: _userNames,
                    mode: 'presenter',
                    onBoxTap: _onBoxTap,
                    onWeekChanged: _onWeekChanged,
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    final comp = widget.activeComp;
    if (comp == null || !comp.isActive) {
      return Container(
        width: double.infinity,
        margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
        decoration: BoxDecoration(
          color: AppColors.pendingOrangeLight,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.pendingOrange.withValues(alpha: 0.4)),
        ),
        child: Row(
          children: [
            Icon(Icons.info_outline_rounded, size: 18, color: AppColors.pendingOrange),
            const SizedBox(width: 8),
            Text('لا توجد مسابقة نشطة، انتظر حتى يبدأ المسؤول', style: GoogleFonts.amiri(
              fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.pendingOrange)),
          ],
        ),
      );
    }
    final start = comp.startDate;
    final end = comp.endDate;
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: CompetitionColors.gradient(comp.colorIndex),
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(color: CompetitionColors.gradient(comp.colorIndex).first.withValues(alpha: 0.35), blurRadius: 20, offset: const Offset(0, 8)),
        ],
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
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(Icons.emoji_events_rounded, size: 22, color: Colors.white),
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
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.date_range_rounded, size: 16, color: Colors.white.withValues(alpha: 0.9)),
                  const SizedBox(width: 8),
                  Text(
                    '${start.day} ${monthsAr[start.month - 1]} ${start.year} — ${end.day} ${monthsAr[end.month - 1]} ${end.year}',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.amiri(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.white.withValues(alpha: 0.9)),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _onWeekChanged(DateTime weekStart) {
    widget.onWeekChanged?.call(weekStart);
  }

  void _onBoxTap(DateTime date, String time, String classroom) {
    if (!_canSchedule) {
      PremiumSnackbar.show(context, 'التسجيل غير متاح حالياً، انتظر بدء المسابقة', isError: true);
      return;
    }

    final comp = widget.activeComp;
    if (comp != null) {
      final day = DateTime(date.year, date.month, date.day);
      final startDay = DateTime(comp.startDate.year, comp.startDate.month, comp.startDate.day);
      final endDay = DateTime(comp.endDate.year, comp.endDate.month, comp.endDate.day);
      if (day.isBefore(startDay) || day.isAfter(endDay)) {
        PremiumSnackbar.show(context, 'يمكنك الحجز فقط في الفترة المحددة في المسابقة', isError: true);
        return;
      }
    }

    final uid = _auth.currentUser!.uid;

    final mySchedules = _schedules.where((s) =>
      s.date.day == date.day && s.date.month == date.month &&
      s.date.year == date.year && s.startTime == time &&
      s.classroom == classroom && s.userId == uid
    ).toList();

    if (mySchedules.isNotEmpty) {
      final s = mySchedules.first;
      if (s.bookedBy != null) {
        PremiumSnackbar.show(context, 'هذا الموعد محجوز بالفعل', isError: true);
      } else {
        _confirmCancel(s);
      }
      return;
    }

    if (classroom != 'أونلاين') {
      final others = _schedules.where((s) =>
        s.date.day == date.day && s.date.month == date.month &&
        s.date.year == date.year && s.startTime == time &&
        s.classroom == classroom && s.userId != uid
      ).toList();
      if (others.isNotEmpty) {
        PremiumSnackbar.show(context, 'هذه القاعة محجوزة من شخص آخر', isError: true);
        return;
      }
    }

    final now = DateTime.now();
    _service.addSchedule(ScheduleModel(
      id: '', userId: uid,
      date: date, startTime: time,
      endTime: '${int.parse(time.split(':')[0]) + 1}:${time.split(':')[1]}',
      classroom: classroom, status: ScheduleStatus.available,
      competitionId: widget.activeComp?.id,
      createdAt: now,
    ));
  }

  void _confirmCancel(ScheduleModel schedule) {
    PremiumDialog.show(
      context,
      title: 'إلغاء الموعد',
      message: 'هل أنت متأكد من إلغاء هذا الموعد؟',
      confirmLabel: 'إلغاء',
      cancelLabel: 'تراجع',
      confirmColor: AppColors.error,
      onConfirm: () {
        _service.cancelSchedule(schedule.id);
        PremiumSnackbar.show(context, 'تم إلغاء الموعد');
      },
    );
  }
}
