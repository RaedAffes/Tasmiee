import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_colors.dart';
import '../theme/app_ui.dart';
import 'paper_calendar.dart';

/// Month calendar constrained to a competition's date range.
///
/// Days outside `[start, end]` are disabled, days listed in [activeDates] get
/// a small dot, and tapping an enabled day calls [onSelected].
class CompetitionDayCalendar extends StatefulWidget {
  final DateTime start;
  final DateTime end;
  final Set<DateTime> activeDates;
  final DateTime selected;
  final ValueChanged<DateTime> onSelected;

  const CompetitionDayCalendar({
    super.key,
    required this.start,
    required this.end,
    required this.activeDates,
    required this.selected,
    required this.onSelected,
  });

  @override
  State<CompetitionDayCalendar> createState() => _CompetitionDayCalendarState();
}

class _CompetitionDayCalendarState extends State<CompetitionDayCalendar> {
  static const _weekdayLabels = ['س', 'ح', 'ن', 'ث', 'ر', 'خ', 'ج'];

  late int _year;
  late int _month;

  @override
  void initState() {
    super.initState();
    _year = widget.start.year;
    _month = widget.start.month;
  }

  int get _currentMonthIndex => _year * 12 + (_month - 1);
  int get _startMonthIndex => widget.start.year * 12 + (widget.start.month - 1);
  int get _endMonthIndex => widget.end.year * 12 + (widget.end.month - 1);

  bool get _canGoPrev => _currentMonthIndex > _startMonthIndex;
  bool get _canGoNext => _currentMonthIndex < _endMonthIndex;

  void _shift(int delta) {
    setState(() {
      var m = _year * 12 + (_month - 1) + delta;
      _year = m ~/ 12;
      _month = (m % 12) + 1;
    });
  }

  @override
  Widget build(BuildContext context) {
    final first = DateTime(_year, _month, 1);
    final daysInMonth = DateTime(_year, _month + 1, 0).day;
    final offset = (first.weekday + 1) % 7;

    final cells = <Widget>[
      for (var i = 0; i < offset; i++) const SizedBox.shrink(),
      for (var d = 1; d <= daysInMonth; d++)
        _buildDayCell(DateTime(_year, _month, d), d),
    ];

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border, width: AppUI.borderWidth),
        boxShadow: [AppUI.hardShadow(offset: const Offset(4, 4))],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                onPressed: _canGoPrev ? () => _shift(-1) : null,
                icon: const Icon(Icons.chevron_right_rounded),
                color: _canGoPrev ? AppColors.textPrimary : AppColors.textDisabled,
              ),
              Text(
                '${monthsAr[_month - 1]} $_year',
                style: GoogleFonts.cairo(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                ),
              ),
              IconButton(
                onPressed: _canGoNext ? () => _shift(1) : null,
                icon: const Icon(Icons.chevron_left_rounded),
                color: _canGoNext ? AppColors.textPrimary : AppColors.textDisabled,
              ),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              for (final l in _weekdayLabels)
                Expanded(
                  child: Center(
                    child: Text(l, style: GoogleFonts.cairo(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textSecondary,
                    )),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 6),
          GridView.count(
            crossAxisCount: 7,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            childAspectRatio: 1.15,
            children: cells,
          ),
        ],
      ),
    );
  }

  Widget _buildDayCell(DateTime date, int dayNum) {
    final inRange = !date.isBefore(widget.start) && !date.isAfter(widget.end);
    final active = widget.activeDates.contains(date);
    final isSelected = date.year == widget.selected.year &&
        date.month == widget.selected.month &&
        date.day == widget.selected.day;

    final bg = isSelected
        ? AppColors.primary
        : inRange
            ? AppColors.background
            : AppColors.disabled;
    final fg = isSelected
        ? AppColors.textPrimary
        : inRange
            ? AppColors.textPrimary
            : AppColors.textDisabled;

    return GestureDetector(
      onTap: inRange ? () => widget.onSelected(date) : null,
      child: Container(
        margin: const EdgeInsets.all(2),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(8),
          border: isSelected || (inRange && active)
              ? Border.all(
                  color: AppColors.border,
                  width: isSelected ? 2 : 1.5,
                )
              : Border.all(color: Colors.transparent),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('$dayNum', style: GoogleFonts.cairo(
                fontSize: 13,
                fontWeight: isSelected ? FontWeight.w800 : FontWeight.w700,
                color: fg,
              )),
              if (active && !isSelected) ...[
                const SizedBox(height: 2),
                Container(
                  width: 5,
                  height: 5,
                  decoration: const BoxDecoration(
                    color: AppColors.primaryDark,
                    shape: BoxShape.circle,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
