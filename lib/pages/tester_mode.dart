import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../theme/app_colors.dart';
import '../models/competition_model.dart';
import '../models/schedule_model.dart';
import '../services/firestore_service.dart';
import '../widgets/schedule_calendar.dart';
import '../widgets/premium_widgets.dart';

class TesterMode extends StatefulWidget {
  final CompetitionModel? activeComp;

  const TesterMode({super.key, this.activeComp});

  @override
  State<TesterMode> createState() => _TesterModeState();
}

class _TesterModeState extends State<TesterMode> {
  final _service = FirestoreService();
  final _auth = FirebaseAuth.instance;
  late DateTime _weekStart;
  List<ScheduleModel> _schedules = [];
  Map<String, String> _userNames = {};

  @override
  void initState() {
    super.initState();
    _weekStart = _getWeekStart(DateTime.now());
  }

  DateTime _getWeekStart(DateTime date) {
    final d = date.toUtc();
    final weekday = d.weekday;
    return DateTime.utc(d.year, d.month, d.day - (weekday - 1));
  }

  bool get _canSchedule => widget.activeComp?.isActive == true;

  Future<void> _loadUserNames() async {
    final uids = <String>{};
    for (final s in _schedules) {
      if (s.bookedBy != null) uids.add(s.bookedBy!);
      uids.add(s.userId);
    }
    if (uids.isEmpty) return;
    final names = await _service.getUserNames(uids.toList());
    if (mounted) setState(() => _userNames = names);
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
                stream: _service.listenToSchedules(_weekStart),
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
                  return ScheduleCalendar(
                    weekStart: _weekStart,
                    schedules: _schedules,
                    currentUserId: _auth.currentUser!.uid,
                    userNames: _userNames,
                    mode: 'tester',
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
    if (!_canSchedule) {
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
            Expanded(child: Text('لا توجد مسابقة نشطة، انتظر حتى يبدأ المسؤول', style: GoogleFonts.amiri(
              fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.pendingOrange))),
          ],
        ),
      );
    }
    return const SizedBox.shrink();
  }

  void _onWeekChanged(DateTime weekStart) {
    setState(() => _weekStart = weekStart);
  }

  void _onBoxTap(DateTime date, String time, String classroom) {
    if (!_canSchedule) {
      PremiumSnackbar.show(context, 'التسجيل غير متاح حالياً، انتظر بدء المسابقة', isError: true);
      return;
    }

    final uid = _auth.currentUser!.uid;

    final myBooking = _schedules.where((s) =>
      s.date.day == date.day && s.date.month == date.month &&
      s.date.year == date.year && s.startTime == time &&
      s.classroom == classroom && s.bookedBy == uid
    ).toList();

    if (myBooking.isNotEmpty) {
      _cancelBooking(myBooking.first);
      return;
    }

    final myOwnSchedule = _schedules.where((s) =>
      s.date.day == date.day && s.date.month == date.month &&
      s.date.year == date.year && s.startTime == time &&
      s.classroom == classroom && s.userId == uid &&
      s.status == ScheduleStatus.available
    ).toList();

    final available = _schedules.where((s) =>
      s.date.day == date.day && s.date.month == date.month &&
      s.date.year == date.year && s.startTime == time &&
      s.classroom == classroom && s.status == ScheduleStatus.available &&
      s.userId != uid
    ).toList();

    if (myOwnSchedule.isNotEmpty && available.isEmpty) {
      PremiumSnackbar.show(context, 'لا يمكنك حجز وقتك', isError: true);
      return;
    }

    if (available.isEmpty) {
      PremiumSnackbar.show(context, 'لا يوجد موعد متاح', isError: true);
      return;
    }

    if (classroom == 'أونلاين' && available.length > 1) {
      _showPresenterPicker(available);
    } else {
      _confirmBooking(available.first);
    }
  }

  void _showPresenterPicker(List<ScheduleModel> presenters) {
    PremiumBottomSheet.show(
      context,
      title: 'اختر العارض',
      items: presenters.map((s) {
        final name = _userNames[s.userId] ?? s.userId;
        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: PremiumButton(
            label: name,
            onPressed: () {
              Navigator.pop(context);
              _confirmBooking(s);
            },
            backgroundColor: AppColors.available,
            foregroundColor: AppColors.textPrimary,
          ),
        );
      }).toList(),
    );
  }

  void _confirmBooking(ScheduleModel schedule) {
    PremiumDialog.show(
      context,
      title: 'تأكيد الحجز',
      message: '${schedule.date.day}/${schedule.date.month} - ${schedule.startTime} - ${schedule.classroom}',
      confirmLabel: 'تأكيد',
      onConfirm: () {
        _service.requestBooking(schedule.id, _auth.currentUser!.uid);
        PremiumSnackbar.show(context, 'تم الحجز');
      },
    );
  }

  void _cancelBooking(ScheduleModel schedule) {
    PremiumDialog.show(
      context,
      title: 'إلغاء الحجز',
      message: 'سيتم إلغاء هذا الحجز',
      confirmLabel: 'إلغاء',
      cancelLabel: 'تراجع',
      confirmColor: AppColors.error,
      onConfirm: () {
        _service.cancelBooking(schedule.id);
        PremiumSnackbar.show(context, 'تم إلغاء الحجز');
      },
    );
  }
}
