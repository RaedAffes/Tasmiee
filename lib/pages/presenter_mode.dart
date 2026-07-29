import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../theme/app_colors.dart';
import '../models/schedule_model.dart';
import '../services/firestore_service.dart';
import '../widgets/schedule_calendar.dart';

class PresenterMode extends StatefulWidget {
  const PresenterMode({super.key});

  @override
  State<PresenterMode> createState() => _PresenterModeState();
}

class _PresenterModeState extends State<PresenterMode> {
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
    final weekday = d.weekday; // 1=Mon ... 7=Sun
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
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              'عارض',
              style: GoogleFonts.amiri(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Text(
            'ضع أوقاتك المتاحة',
            style: GoogleFonts.amiri(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondary,
            ),
          ),
          const Spacer(),
          _NavArrow(
            icon: Icons.chevron_right_rounded,
            onTap: () => setState(() => _weekStart = _weekStart.subtract(const Duration(days: 7))),
          ),
          const SizedBox(width: 4),
          _NavArrow(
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
          s.startTime == time &&
          s.userId == _auth.currentUser!.uid) {
        return s;
      }
    }
    return null;
  }

  void _onCellTap(DateTime date, String time) {
    final existing = _getSchedule(date, time);
    if (existing != null) {
      if (existing.status == ScheduleStatus.available) {
        _service.cancelSchedule(existing.id);
      } else {
        _showSnack('لا يمكن تعديل هذا الوقت');
      }
      return;
    }
    _showClassroomPicker(date, time);
  }

  void _showClassroomPicker(DateTime date, String time) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40, height: 4,
              decoration: BoxDecoration(
                color: const Color(0xFFE2E2E1),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'اختر القاعة',
              style: GoogleFonts.amiri(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 20),
            ...ScheduleCalendar.classrooms.map((c) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: () {
                    final now = DateTime.now();
                    _service.addSchedule(ScheduleModel(
                      id: '',
                      userId: _auth.currentUser!.uid,
                      date: date,
                      startTime: time,
                      endTime:
                          '${int.parse(time.split(':')[0]) + 1}:${time.split(':')[1]}',
                      classroom: c,
                      status: ScheduleStatus.available,
                      createdAt: now,
                    ));
                    Navigator.pop(ctx);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.card,
                    foregroundColor: AppColors.textPrimary,
                    elevation: 0,
                    side: const BorderSide(color: Color(0xFFE2E2E1)),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: Text(
                    c,
                    style: GoogleFonts.amiri(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            )),
          ],
        ),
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

class _NavArrow extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _NavArrow({required this.icon, required this.onTap});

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
