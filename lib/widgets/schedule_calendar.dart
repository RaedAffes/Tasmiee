import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_colors.dart';
import '../models/schedule_model.dart';

class ScheduleCalendar extends StatelessWidget {
  final DateTime weekStart;
  final List<ScheduleModel> schedules;
  final Set<String> selectedClassrooms;
  final Function(String) onToggleClassroom;
  final void Function(DateTime date, String time)? onCellTap;
  final ScheduleModel? Function(DateTime date, String time)? getSchedule;

  static const daysAr = ['أحد', 'سبت', 'جمعة', 'خميس', 'أربعاء', 'ثلاثاء', 'اثنين'];
  static const classrooms = ['قاعة ١', 'قاعة ٢', 'قاعة ٣', 'أونلاين'];
  static const hours = [
    '00:00', '01:00', '02:00', '03:00', '04:00', '05:00',
    '06:00', '07:00', '08:00', '09:00', '10:00', '11:00',
    '12:00', '13:00', '14:00', '15:00', '16:00', '17:00',
    '18:00', '19:00', '20:00', '21:00', '22:00', '23:00',
  ];

  const ScheduleCalendar({
    super.key,
    required this.weekStart,
    required this.schedules,
    required this.selectedClassrooms,
    required this.onToggleClassroom,
    this.onCellTap,
    this.getSchedule,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _buildClassroomChips(),
        const SizedBox(height: 12),
        Expanded(child: _buildCalendar()),
      ],
    );
  }

  Widget _buildClassroomChips() {
    return SizedBox(
      height: 36,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: classrooms.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final c = classrooms[index];
          final selected = selectedClassrooms.contains(c);
          return GestureDetector(
            onTap: () => onToggleClassroom(c),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: selected ? AppColors.primary : AppColors.card,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: selected ? AppColors.primary : const Color(0xFFE2E2E1),
                  width: 1.5,
                ),
              ),
              child: Center(
                child: Text(
                  c,
                  style: GoogleFonts.amiri(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: selected ? Colors.white : AppColors.textPrimary,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildCalendar() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 30,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Column(
          children: [
            _buildHeader(),
            const Divider(height: 1, color: Color(0xFFF0EFEA)),
            Expanded(child: _buildTimeGrid()),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
      child: Row(
        children: [
          const SizedBox(width: 48),
          Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: daysAr.map((d) {
                return Text(
                  d,
                  style: GoogleFonts.inter(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textSecondary,
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTimeGrid() {
    return ListView.builder(
      itemCount: hours.length,
      itemBuilder: (context, index) {
        final time = hours[index];
        return _buildTimeRow(time);
      },
    );
  }

  Widget _buildTimeRow(String time) {
    return SizedBox(
      height: 42,
      child: Row(
        children: [
          SizedBox(
            width: 48,
            child: Center(
              child: Text(
                time,
                style: GoogleFonts.inter(
                  fontSize: 10,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
          ),
          Expanded(
            child: Row(
              children: List.generate(7, (dayIndex) {
                final date = weekStart.add(Duration(days: dayIndex));
                final schedule = getSchedule?.call(date, time);
                return Expanded(
                  child: GestureDetector(
                    onTap: () => onCellTap?.call(date, time),
                    child: Container(
                      margin: const EdgeInsets.all(1.5),
                      decoration: BoxDecoration(
                        color: _cellColor(schedule),
                        borderRadius: BorderRadius.circular(6),
                        border: schedule == null
                            ? Border.all(
                                color: AppColors.background,
                                width: 0.5,
                              )
                            : null,
                      ),
                      child: schedule != null
                          ? Center(
                              child: Text(
                                schedule.classroom,
                                style: GoogleFonts.inter(
                                  fontSize: 7,
                                  fontWeight: FontWeight.w600,
                                  color: _cellTextColor(schedule),
                                ),
                              ),
                            )
                          : null,
                    ),
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }

  Color _cellColor(ScheduleModel? s) {
    if (s == null) return Colors.transparent;
    switch (s.status) {
      case ScheduleStatus.available:
        return AppColors.calendarAvailable;
      case ScheduleStatus.booked:
        return AppColors.accent;
      case ScheduleStatus.confirmed:
        return AppColors.primaryLight;
      case ScheduleStatus.cancelled:
        return AppColors.calendarBooked;
    }
  }

  Color _cellTextColor(ScheduleModel s) {
    switch (s.status) {
      case ScheduleStatus.confirmed:
        return AppColors.primaryDark;
      case ScheduleStatus.booked:
        return AppColors.textPrimary;
      default:
        return AppColors.textSecondary;
    }
  }
}
