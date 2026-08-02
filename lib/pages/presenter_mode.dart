import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../theme/app_colors.dart';
import '../theme/app_ui.dart';
import '../models/competition_model.dart';
import '../models/schedule_model.dart';
import '../services/firestore_service.dart';
import '../services/classroom_controller.dart';
import '../widgets/schedule_calendar.dart';
import '../widgets/premium_widgets.dart';
import '../widgets/paper_calendar.dart';

class PresenterMode extends StatefulWidget {
  final CompetitionModel? activeComp;
  final DateTime weekStart;
  final DateTime selectedDate;
  final ValueChanged<DateTime>? onDateChanged;

  const PresenterMode({
    super.key,
    this.activeComp,
    required this.weekStart,
    required this.selectedDate,
    this.onDateChanged,
  });

  @override
  State<PresenterMode> createState() => _PresenterModeState();
}

class _PresenterModeState extends State<PresenterMode> {
  final _service = FirestoreService();
  final _auth = FirebaseAuth.instance;
  final _entranceTween = Tween<double>(begin: 0, end: 1);
  List<ScheduleModel> _schedules = [];
  Map<String, String> _userNames = {};
  bool _schedulesFallbackUsed = false;

  bool get _canSchedule => widget.activeComp?.isActive == true;

  @override
  void initState() {
    super.initState();
    ClassroomController.instance.start();
    ClassroomController.instance.addListener(_onClassroomsChanged);
  }

  void _onClassroomsChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    ClassroomController.instance.removeListener(_onClassroomsChanged);
    super.dispose();
  }

  Future<void> _loadUserNames() async {
    final uids = <String>{};
    for (final s in _schedules) {
      if (s.bookedBy != null) uids.add(s.bookedBy!);
      uids.add(s.userId);
    }
    final missing = uids.where((u) => !_userNames.containsKey(u)).toList();
    if (missing.isEmpty) return;
    final names = await _service.getUserNames(missing);
    if (mounted) setState(() => _userNames.addAll(names));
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
                stream: _service.listenToSchedules(widget.weekStart).map((data) {
                  _schedulesFallbackUsed = true;
                  return data;
                }).timeout(
                  const Duration(seconds: 15),
                  onTimeout: (sink) {
                    if (_schedulesFallbackUsed) return;
                    _service.getSchedulesOnce(widget.weekStart).then(sink.add);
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
                              textAlign: TextAlign.center, style: GoogleFonts.cairo(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
                          ],
                        ),
                      ),
                    );
                  }
                  _schedules = snapshot.data ?? [];
                  _loadUserNames();
                  return TweenAnimationBuilder<double>(
                    tween: _entranceTween,
                    duration: const Duration(milliseconds: 420),
                    curve: Curves.easeOutCubic,
                    builder: (context, t, child) => Opacity(
                      opacity: t,
                      child: Transform.translate(
                        offset: Offset(0, (1 - t) * 28),
                        child: child,
                      ),
                    ),
                    child: ScheduleCalendar(
                      weekStart: widget.weekStart,
                      selectedDate: widget.selectedDate,
                      schedules: _schedules,
                      currentUserId: _auth.currentUser!.uid,
                      userNames: _userNames,
                      classrooms: ClassroomController.instance.names,
                      places: ClassroomController.instance.places,
                      mode: 'presenter',
                      onBoxTap: _onBoxTap,
                      onDateChanged: widget.onDateChanged,
                    ),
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
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border, width: AppUI.borderWidth),
        ),
        child: Row(
          children: [
            Icon(Icons.info_outline_rounded, size: 18, color: AppColors.pendingOrange),
            const SizedBox(width: 8),
            Text('لا توجد مسابقة نشطة، انتظر حتى يبدأ المسؤول', style: GoogleFonts.cairo(
              fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.pendingOrange)),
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
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border, width: AppUI.borderWidth),
        boxShadow: [AppUI.hardShadow(offset: const Offset(5, 5))],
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
                  style: GoogleFonts.cairo(fontSize: 20, fontWeight: FontWeight.w800, color: AppColors.textPrimary, height: 1.3),
                  maxLines: 2, overflow: TextOverflow.ellipsis),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.border, width: AppUI.borderWidth),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.date_range_rounded, size: 16, color: AppColors.textPrimary),
                const SizedBox(width: 8),
                Text(
                  '${start.day} ${monthsAr[start.month - 1]} ${start.year} — ${end.day} ${monthsAr[end.month - 1]} ${end.year}',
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

    final othersAvailable = _schedules.where((s) =>
      s.date.day == date.day && s.date.month == date.month &&
      s.date.year == date.year && s.startTime == time &&
      s.classroom == classroom && s.userId != uid &&
      s.status == ScheduleStatus.available
    ).toList();

    final cap = _placesOf(classroom);
    final confirmed = _confirmedCount(date, time, classroom);

    if (othersAvailable.isNotEmpty) {
      if (confirmed >= cap) {
        PremiumSnackbar.show(context, 'لا توجد أماكن متاحة في هذه القاعة', isError: true);
        return;
      }
      if (_isMulti(classroom) && othersAvailable.length > 1) {
        _showTesterPicker(othersAvailable);
      } else {
        _confirmAccept(othersAvailable.first);
      }
      return;
    }

    if (!_isMulti(classroom)) {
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

    if (confirmed >= cap) {
      PremiumSnackbar.show(context, 'لا توجد أماكن متاحة في هذه القاعة', isError: true);
      return;
    }

    final now = DateTime.now();
    final endTime = '${int.parse(time.split(':')[0]) + 1}:${time.split(':')[1]}';
    PremiumDialog.show(
      context,
      title: 'تأكيد الحجز',
      message: 'القاعة: $classroom\nالوقت: $time - $endTime${_remainingPlacesLine(classroom, confirmed)}',
      confirmLabel: 'تأكيد',
      cancelLabel: 'تراجع',
      onConfirm: () {
        _service.addSchedule(ScheduleModel(
          id: '', userId: uid,
          date: date, startTime: time,
          endTime: endTime,
          classroom: classroom, status: ScheduleStatus.available,
          competitionId: widget.activeComp?.id,
          createdAt: now,
        ));
        PremiumSnackbar.show(context, 'تم الحجز بنجاح');
      },
    );
  }

  int _placesOf(String classroom) {
    if (classroom == 'أونلاين') return 1 << 30;
    return ClassroomController.instance.places[classroom] ?? 1;
  }

  bool _isMulti(String classroom) {
    return classroom == 'أونلاين' || (ClassroomController.instance.places[classroom] ?? 1) > 1;
  }

  int _confirmedCount(DateTime date, String time, String classroom) {
    return _schedules.where((s) =>
      s.date.day == date.day && s.date.month == date.month &&
      s.date.year == date.year && s.startTime == time &&
      s.classroom == classroom && s.bookedBy != null
    ).length;
  }

  String _remainingPlacesLine(String classroom, int confirmed) {
    if (classroom == 'أونلاين') return '';
    final cap = ClassroomController.instance.places[classroom] ?? 1;
    if (cap < 2) return '';
    final left = cap - confirmed;
    if (left < 1) return '';
    return '\nالأماكن المتبقية: $left';
  }

  void _showTesterPicker(List<ScheduleModel> testers) {
    PremiumBottomSheet.show(
      context,
      title: 'اختر المسمع',
      items: testers.map((s) {
        final name = _userNames[s.userId] ?? s.userId;
        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: PremiumButton(
            label: name,
            onPressed: () {
              debugPrint('[picker] selected id=${s.id} user=${s.userId} comp=${s.competitionId} status=${s.status}');
              Navigator.pop(context);
              _confirmAccept(s);
            },
            backgroundColor: AppColors.primary,
            foregroundColor: AppColors.textPrimary,
            icon: Icons.person_rounded,
          ),
        );
      }).toList(),
    );
  }

  void _confirmAccept(ScheduleModel schedule) {
    PremiumDialog.show(
      context,
      title: 'تأكيد الحجز',
      message: '${schedule.date.day}/${schedule.date.month} - ${schedule.startTime} - ${schedule.classroom}',
      confirmLabel: 'تأكيد',
      onConfirm: () async {
        debugPrint('[picker] accepting id=${schedule.id} room=${schedule.classroom} date=${schedule.date} time=${schedule.startTime}');
        final ok = await _service.requestBooking(schedule.id, _auth.currentUser!.uid, competitionId: widget.activeComp?.id);
        debugPrint('[picker] accept result=$ok');
        if (!mounted) return;
        if (ok) {
          PremiumSnackbar.show(context, 'تم الحجز');
        } else {
          PremiumSnackbar.show(context, 'تعذر الحجز، هذا الموعد محجوز بالفعل', isError: true);
        }
      },
    );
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
