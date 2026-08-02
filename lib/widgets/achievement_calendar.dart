import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_colors.dart';
import '../theme/app_ui.dart';
import 'paper_calendar.dart';

/// The orange month calendar used on the achievements page for the active
/// competition. It is a controlled component: the parent owns the selection
/// ([selectedDate]) and reports changes through [onSelected].
///
/// * Tapping an empty/other day selects it.
/// * Tapping the selected day again, or the "عرض الكل" chip, clears it.
/// * Days present in [activeDays] get a small dot.
class AchievementCalendar extends StatefulWidget {
  final Set<DateTime> activeDays;
  final DateTime? selectedDate;
  final ValueChanged<DateTime?> onSelected;
  final DateTime? initialDate;

  const AchievementCalendar({
    super.key,
    this.activeDays = const {},
    this.selectedDate,
    required this.onSelected,
    this.initialDate,
  });

  @override
  State<AchievementCalendar> createState() => _AchievementCalendarState();
}

class _AchievementCalendarState extends State<AchievementCalendar> {
  late int _calYear;
  late int _calMonth;

  @override
  void initState() {
    super.initState();
    final base = widget.initialDate ?? DateTime.now();
    _calYear = base.year;
    _calMonth = base.month;
  }

  static bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  static String _dayKey(DateTime d) => '${d.year}-${d.month}-${d.day}';

  static String _formatDate(DateTime d) =>
      '${d.day} ${monthsAr[d.month - 1]} ${d.year}';

  @override
  Widget build(BuildContext context) {
    final activeDays = widget.activeDays.map(_dayKey).toSet();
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
                _buildNavButton(Icons.chevron_left_rounded, () {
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
                _buildNavButton(Icons.chevron_right_rounded, () {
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
                    final isSelected = widget.selectedDate != null && _sameDay(date, widget.selectedDate!);
                    final hasActive = activeDays.contains(key);
                    return Expanded(
                      child: Center(
                        child: GestureDetector(
                          onTap: () => widget.onSelected(isSelected ? null : date),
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
            if (widget.selectedDate != null) ...[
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
                      child: Text('إنجازات يوم ${_formatDate(widget.selectedDate!)}', textAlign: TextAlign.center, style: GoogleFonts.cairo(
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

  Widget _buildNavButton(IconData icon, VoidCallback onTap) {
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
    final hasFilter = widget.selectedDate != null;
    return GestureDetector(
      onTap: hasFilter ? () => widget.onSelected(null) : null,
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
}
