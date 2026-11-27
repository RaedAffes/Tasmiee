import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../theme/app_ui.dart';

class CalendarPreview extends StatelessWidget {
  const CalendarPreview({super.key});

  @override 
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(maxWidth: 380),
      padding: const EdgeInsets.all(8),
      decoration: AppUI.card(radius: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(),
          _buildWeekDays(),
          const SizedBox(height: 1),
          _buildCalendarGrid(),
          const SizedBox(height: 2),
          _buildDivider(),
          const SizedBox(height: 2),
          _buildAvailableSlotsLabel(),
          const SizedBox(height: 2),
          _buildTimeSlots(),
          const SizedBox(height: 4),
          _buildConfirmButton(),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text('جوان 2026', style: AppTextStyles.sectionTitle),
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
    final days = ['اثنين', 'ثلاثاء', 'أربعاء', 'خميس', 'جمعة', 'سبت', 'أحد'];
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: days
          .map((d) => Expanded(
                child: Center(
                  child: Text(d, style: AppTextStyles.label),
                ),
              ))
          .toList(),
    );
  }

  Widget _buildCalendarGrid() {
    // June 2026 starts on Monday (index 0 in Monday-first order: Mon=0..Sun=6)
    final startOffset = 0;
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
        Row(
          children: cells.sublist(i, i + 7).map((c) => Expanded(child: c)).toList(),
        ),
      );
    }

    return Column(children: rows);
  }

  Widget _buildDivider() {
    return Container(
      height: 1,
      color: AppColors.borderLight,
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
        const SizedBox(width: 6),
        Text('متاح', style: AppTextStyles.label),
        const SizedBox(width: 10),
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: AppColors.accent,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 6),
        Text('مختار', style: AppTextStyles.label),
        const SizedBox(width: 10),
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: AppColors.booked,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 8),
        Text('محجوز', style: AppTextStyles.label),
      ],
    );
  }

  Widget _buildTimeSlots() {
    return Row(
      children: [
        _TimeSlot(time: '09:00', available: true),
        const SizedBox(width: 4),
        _TimeSlot(time: '10:30', available: true, selected: true),
        const SizedBox(width: 4),
        _TimeSlot(time: '13:00', available: true),
        const SizedBox(width: 4),
        _TimeSlot(time: '15:00', available: false),
      ],
    );
  }

  Widget _buildConfirmButton() {
    return Container(
      width: double.infinity,
      height: 30,
      decoration: AppUI.button(color: AppColors.primaryLight, pressed: false),
      child: Center(
        child: Text(
          'تأكيد الحجز',
          style: GoogleFonts.cairo(
            fontSize: 14,
            fontWeight: FontWeight.w800,
            color: AppColors.textPrimary,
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
      width: 28,
      height: 28,
      decoration: AppUI.chip(color: AppColors.surface),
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
      bgColor = AppColors.booked;
      textColor = AppColors.bookedText;
    } else {
      bgColor = Colors.transparent;
      textColor = AppColors.textPrimary;
    }

    return Center(
      child: Container(
        width: 24,
        height: 24,
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(
            color: isSelected
                ? AppColors.border
                : isBooked
                    ? AppColors.borderLight
                    : Colors.transparent,
            width: AppUI.borderWidth,
          ),
        ),
        child: Center(
          child: Text(
            '$day',
            style: AppTextStyles.calendarDay.copyWith(
              color: textColor,
              fontWeight: isSelected ? FontWeight.w800 : FontWeight.w700,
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
        ? AppColors.booked
        : selected
            ? AppColors.accent
            : AppColors.available;

    final textColor = !available
        ? AppColors.bookedText
        : selected
            ? AppColors.textPrimary
            : AppColors.textPrimary;

    final borderColor = !available
        ? AppColors.borderLight
        : selected
            ? AppColors.border
            : AppColors.border;

    return Expanded(
      child: Container(
        height: 24,
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: borderColor, width: AppUI.borderWidth),
        ),
        child: Center(
          child: Text(
            time,
            style: GoogleFonts.cairo(
              fontSize: 11,
              fontWeight: selected ? FontWeight.w800 : FontWeight.w700,
              color: textColor,
            ),
          ),
        ),
      ),
    );
  }
}
