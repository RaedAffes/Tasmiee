import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

class CalendarPreview extends StatelessWidget {
  const CalendarPreview({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(maxWidth: 380),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 40,
            offset: const Offset(0, 20),
          ),
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.05),
            blurRadius: 60,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(),
          const SizedBox(height: 8),
          _buildWeekDays(),
          const SizedBox(height: 4),
          _buildCalendarGrid(),
          const SizedBox(height: 8),
          _buildDivider(),
          const SizedBox(height: 8),
          _buildAvailableSlotsLabel(),
          const SizedBox(height: 6),
          _buildTimeSlots(),
          const SizedBox(height: 10),
          _buildConfirmButton(),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text('جوان 2026', style: AppTextStyles.calendarTitle),
        Row(
          children: [
            _NavArrow(icon: Icons.chevron_left_rounded),
            const SizedBox(width: 4),
            _NavArrow(icon: Icons.chevron_right_rounded),
          ],
        ),
      ],
    );
  }

  Widget _buildWeekDays() {
    final days = ['أحد', 'سبت', 'جمعة', 'خميس', 'أربعاء', 'ثلاثاء', 'اثنين'];
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: days
          .map((d) => Expanded(
                child: Center(
                  child: Text(d, style: AppTextStyles.calendarDayLabel),
                ),
              ))
          .toList(),
    );
  }

  Widget _buildCalendarGrid() {
    // June 2026 starts on Monday (index 6 in reversed order: Sun=0..Mon=6)
    final startOffset = 6;
    final daysInMonth = 30;
    final selectedDay = 15;
    final bookedDays = {3, 7, 12, 19, 22, 28};

    final cells = <Widget>[];

    // Empty cells before month starts
    for (var i = 0; i < startOffset; i++) {
      cells.add(const SizedBox());
    }

    // Day cells
    for (var day = 1; day <= daysInMonth; day++) {
      final isSelected = day == selectedDay;
      final isBooked = bookedDays.contains(day);
      cells.add(_CalendarDay(
        day: day,
        isSelected: isSelected,
        isBooked: isBooked,
      ));
    }

    // Fill remaining cells to complete last row
    final remaining = (7 - (cells.length % 7)) % 7;
    for (var i = 0; i < remaining; i++) {
      cells.add(const SizedBox());
    }

    final rows = <Widget>[];
    for (var i = 0; i < cells.length; i += 7) {
      rows.add(
        Padding(
          padding: const EdgeInsets.only(bottom: 1),
          child: Row(
            children: cells.sublist(i, i + 7).map((c) => Expanded(child: c)).toList(),
          ),
        ),
      );
    }

    return Column(children: rows);
  }

  Widget _buildDivider() {
    return Container(
      height: 1,
      color: const Color(0xFFE8E6E1),
    );
  }

  Widget _buildAvailableSlotsLabel() {
    return Row(
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: AppColors.primaryLight,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 8),
        Text('متاح', style: AppTextStyles.cardLabel),
        const SizedBox(width: 16),
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: AppColors.accent,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 8),
        Text('مختار', style: AppTextStyles.cardLabel),
        const SizedBox(width: 16),
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: AppColors.calendarBooked,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 8),
        Text('محجوز', style: AppTextStyles.cardLabel),
      ],
    );
  }

  Widget _buildTimeSlots() {
    return Row(
      children: [
        _TimeSlot(time: '09:00', available: true),
        const SizedBox(width: 10),
        _TimeSlot(time: '10:30', available: true, selected: true),
        const SizedBox(width: 10),
        _TimeSlot(time: '13:00', available: true),
        const SizedBox(width: 10),
        _TimeSlot(time: '15:00', available: false),
      ],
    );
  }

  Widget _buildConfirmButton() {
    return SizedBox(
      width: double.infinity,
      height: 40,
      child: ElevatedButton(
        onPressed: null,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primaryLight.withValues(alpha: 0.5),
          foregroundColor: Colors.white,
          disabledBackgroundColor: AppColors.primaryLight.withValues(alpha: 0.5),
          disabledForegroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: Text(
          'تأكيد الحجز',
          style: GoogleFonts.inter(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
      ),
    );
  }
}

class _NavArrow extends StatelessWidget {
  final IconData icon;

  const _NavArrow({required this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Icon(icon, size: 18, color: AppColors.textSecondary),
    );
  }
}

class _CalendarDay extends StatelessWidget {
  final int day;
  final bool isSelected;
  final bool isBooked;

  const _CalendarDay({
    required this.day,
    this.isSelected = false,
    this.isBooked = false,
  });

  @override
  Widget build(BuildContext context) {
    Color bgColor;
    Color textColor;

    if (isSelected) {
      bgColor = AppColors.accent;
      textColor = AppColors.textPrimary;
    } else if (isBooked) {
      bgColor = AppColors.calendarBooked;
      textColor = AppColors.textSecondary;
    } else {
      bgColor = Colors.transparent;
      textColor = AppColors.textPrimary;
    }

    return Center(
      child: Container(
        width: 28,
        height: 28,
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(10),
          border: !isBooked && !isSelected
              ? null
              : Border.all(
                  color: isSelected
                      ? AppColors.accent.withValues(alpha: 0.6)
                      : Colors.transparent,
                ),
        ),
        child: Center(
          child: Text(
            '$day',
            style: AppTextStyles.calendarDay.copyWith(
              color: textColor,
              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}

class _TimeSlot extends StatelessWidget {
  final String time;
  final bool available;
  final bool selected;

  const _TimeSlot({
    required this.time,
    required this.available,
    this.selected = false,
  });

  @override
  Widget build(BuildContext context) {
    final bgColor = !available
        ? AppColors.calendarBooked
        : selected
            ? AppColors.accent
            : AppColors.calendarAvailable;

    final textColor = !available
        ? AppColors.textSecondary
        : selected
            ? AppColors.primaryDark
            : AppColors.textPrimary;

    return Expanded(
      child: Container(
        height: 30,
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Center(
          child: Text(
            time,
            style: GoogleFonts.inter(
              fontSize: 13,
              fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
              color: textColor,
            ),
          ),
        ),
      ),
    );
  }
}
