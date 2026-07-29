import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../theme/app_colors.dart';
import '../models/schedule_model.dart';
import '../services/firestore_service.dart';
import '../widgets/schedule_calendar.dart';

class TesterMode extends StatefulWidget {
  const TesterMode({super.key});

  @override
  State<TesterMode> createState() => _TesterModeState();
}

class _TesterModeState extends State<TesterMode> {
  final _service = FirestoreService();
  final _auth = FirebaseAuth.instance;
  late DateTime _weekStart;
  Set<String> _selectedClassrooms = {'قاعة ١', 'قاعة ٢', 'قاعة ٣', 'أونلاين'};
  List<ScheduleModel> _schedules = [];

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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildTopBar(),
            Expanded(
              child: StreamBuilder<List<ScheduleModel>>(
                stream: _service.listenToSchedules(_weekStart),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  _schedules = snapshot.data ?? [];
                  return ScheduleCalendar(
                    weekStart: _weekStart,
                    schedules: _schedules,
                    selectedClassrooms: _selectedClassrooms,
                    onToggleClassroom: _toggleClassroom,
                    onCellTap: _onCellTap,
                    getSchedule: _getSchedule,
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.primaryDark,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              'مختبر',
              style: GoogleFonts.amiri(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Text(
            'احجز موعدك',
            style: GoogleFonts.amiri(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondary,
            ),
          ),
          const Spacer(),
          _TNavArrow(
            icon: Icons.chevron_right_rounded,
            onTap: () => setState(() => _weekStart = _weekStart.subtract(const Duration(days: 7))),
          ),
          const SizedBox(width: 4),
          _TNavArrow(
            icon: Icons.chevron_left_rounded,
            onTap: () => setState(() => _weekStart = _weekStart.add(const Duration(days: 7))),
          ),
        ],
      ),
    );
  }

  void _toggleClassroom(String classroom) {
    setState(() {
      if (_selectedClassrooms.contains(classroom)) {
        _selectedClassrooms.remove(classroom);
      } else {
        _selectedClassrooms.add(classroom);
      }
    });
  }

  ScheduleModel? _getSchedule(DateTime date, String time) {
    for (final s in _schedules) {
      if (s.date.day == date.day &&
          s.date.month == date.month &&
          s.date.year == date.year &&
          s.startTime == time) {
        return s;
      }
    }
    return null;
  }

  void _onCellTap(DateTime date, String time) {
    final existing = _getSchedule(date, time);
    if (existing == null) {
      _showSnack('لا يوجد موعد متاح في هذا الوقت');
      return;
    }
    final uid = _auth.currentUser!.uid;

    switch (existing.status) {
      case ScheduleStatus.available:
        if (existing.userId == uid) {
          _showSnack('هذا وقتك أنت، اختر وضع عارض');
          return;
        }
        _confirmBooking(existing);
      case ScheduleStatus.booked:
        if (existing.bookedBy == uid) {
          _cancelBooking(existing);
        } else {
          _showSnack('هذا الوقت محجوز من شخص آخر');
        }
      case ScheduleStatus.confirmed:
        _showSnack('هذا الموعد مؤكد');
      case ScheduleStatus.cancelled:
        _showSnack('تم إلغاء هذا الموعد');
    }
  }

  void _confirmBooking(ScheduleModel schedule) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          'تأكيد الحجز',
          textAlign: TextAlign.right,
          style: GoogleFonts.amiri(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        content: Text(
          '${schedule.date.day}/${schedule.date.month} - ${schedule.startTime} - ${schedule.classroom}',
          textAlign: TextAlign.right,
          style: GoogleFonts.amiri(
            fontSize: 16,
            color: AppColors.textSecondary,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(
              'إلغاء',
              style: GoogleFonts.amiri(
                color: AppColors.textSecondary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          TextButton(
            onPressed: () {
              _service.requestBooking(schedule.id, _auth.currentUser!.uid);
              Navigator.pop(ctx);
              _showSnack('تم إرسال طلب الحجز');
            },
            child: Text(
              'تأكيد',
              style: GoogleFonts.amiri(
                color: AppColors.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _cancelBooking(ScheduleModel schedule) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          'إلغاء الحجز',
          textAlign: TextAlign.right,
          style: GoogleFonts.amiri(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(
              'تراجع',
              style: GoogleFonts.amiri(
                color: AppColors.textSecondary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          TextButton(
            onPressed: () {
              _service.cancelBooking(schedule.id);
              Navigator.pop(ctx);
              _showSnack('تم إلغاء الحجز');
            },
            child: Text(
              'إلغاء',
              style: GoogleFonts.amiri(
                color: AppColors.error,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showSnack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg, textAlign: TextAlign.right, style: GoogleFonts.amiri(color: Colors.white)),
        backgroundColor: AppColors.primary,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}

class _TNavArrow extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _TNavArrow({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 36, height: 36,
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(10),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Icon(icon, size: 20, color: AppColors.textSecondary),
      ),
    );
  }
}
