import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_colors.dart';
import '../theme/app_ui.dart';

const List<String> monthsAr = [
  'جانفي', 'فيفري', 'مارس', 'أفريل', 'ماي', 'جوان',
  'جويلية', 'أوت', 'سبتمبر', 'أكتوبر', 'نوفمبر', 'ديسمبر',
];

class PaperCalendarRoute extends PopupRoute {
  @override
  final Duration transitionDuration = const Duration(milliseconds: 380);
  @override
  final Duration reverseTransitionDuration = const Duration(milliseconds: 320);

  final int selectedDay, selectedMonth, selectedYear;
  final int pickerMonth, pickerYear;
  final ValueChanged<DateTime> onDayPicked;

  PaperCalendarRoute({
    required this.selectedDay,
    required this.selectedMonth,
    required this.selectedYear,
    required this.pickerMonth,
    required this.pickerYear,
    required this.onDayPicked,
  });

  @override
  Color get barrierColor => Colors.black.withValues(alpha: 0.45);

  @override
  bool get barrierDismissible => true;

  @override
  String get barrierLabel => '';

  int _pm = 0;
  int _py = 0;

  @override
  Widget buildPage(BuildContext context, Animation<double> animation, Animation<double> secondaryAnimation) {
    _pm = pickerMonth;
    _py = pickerYear;
    return _PaperCalendarPage(
      route: this,
      selectedDay: selectedDay,
      selectedMonth: selectedMonth,
      selectedYear: selectedYear,
    );
  }

  @override
  Widget buildTransitions(BuildContext context, Animation<double> animation, Animation<double> secondaryAnimation, Widget child) {
    return _PaperTransition(
      animation: animation,
      child: child,
    );
  }
}

class _PaperTransition extends StatelessWidget {
  final Animation<double> animation;
  final Widget child;

  const _PaperTransition({required this.animation, required this.child});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animation,
      builder: (context, child) {
        final curved = Curves.easeOutBack.transform(animation.value);
        final reversed = Curves.easeIn.transform(animation.value);
        final t = animation.status == AnimationStatus.reverse ? reversed : curved;
        final translateY = (1.0 - t) * 240;
        final scale = 0.85 + (t * 0.15);
        return Transform.translate(
          offset: Offset(0, translateY),
          child: Transform.scale(
            scale: scale,
            child: Opacity(
              opacity: t.clamp(0.0, 1.0),
              child: child,
            ),
          ),
        );
      },
      child: child,
    );
  }
}

class _PaperCalendarPage extends StatefulWidget {
  final PaperCalendarRoute route;
  final int selectedDay, selectedMonth, selectedYear;

  const _PaperCalendarPage({
    required this.route,
    required this.selectedDay,
    required this.selectedMonth,
    required this.selectedYear,
  });

  @override
  State<_PaperCalendarPage> createState() => _PaperCalendarPageState();
}

class _PaperCalendarPageState extends State<_PaperCalendarPage> {
  late int _pm;
  late int _py;

  @override
  void initState() {
    super.initState();
    _pm = widget.route._pm;
    _py = widget.route._py;
  }

  @override
  Widget build(BuildContext context) {
    final firstDay = DateTime.utc(_py, _pm, 1);
    final lastDay = DateTime.utc(_py, _pm + 1, 0);
    final startWeekday = firstDay.weekday - 1;
    final totalDays = lastDay.day;

    List<int> daysGrid() {
      final days = <int>[];
      for (int i = 0; i < startWeekday; i++) {
        days.add(0);
      }
      for (int i = 1; i <= totalDays; i++) {
        days.add(i);
      }
      while (days.length % 7 != 0) {
        days.add(0);
      }
      return days;
    }

    final grid = daysGrid();

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Material(
          color: Colors.transparent,
          child: Container(
            width: double.infinity,
            constraints: const BoxConstraints(maxWidth: 380),
            decoration: AppUI.card(radius: 16),
            child: Directionality(
              textDirection: TextDirection.rtl,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        GestureDetector(
                          onTap: () {
                            if (_pm == 1) {
                              _pm = 12;
                              _py--;
                            } else {
                              _pm--;
                            }
                            setState(() {});
                          },
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: AppUI.chip(color: AppColors.surface),
                            child: Icon(Icons.chevron_left_rounded, size: 22, color: AppColors.textPrimary),
                          ),
                        ),
                        Text(
                          '${monthsAr[_pm - 1]} $_py',
                          style: GoogleFonts.cairo(fontSize: 22, fontWeight: FontWeight.w800, color: AppColors.textPrimary),
                        ),
                        GestureDetector(
                          onTap: () {
                            if (_pm == 12) {
                              _pm = 1;
                              _py++;
                            } else {
                              _pm++;
                            }
                            setState(() {});
                          },
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: AppUI.chip(color: AppColors.surface),
                            child: Icon(Icons.chevron_right_rounded, size: 22, color: AppColors.textPrimary),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: ['الإثنين', 'الثلاثاء', 'الأربعاء', 'الخميس', 'الجمعة', 'السبت', 'الأحد'].map((d) =>
                        Expanded(
                          child: Center(
                            child: Text(d, style: GoogleFonts.cairo(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.textSecondary)),
                          ),
                        ),
                      ).toList(),
                    ),
                    const SizedBox(height: 10),
                    ...List.generate(grid.length ~/ 7, (row) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: List.generate(7, (col) {
                            final day = grid[row * 7 + col];
                            if (day == 0) return const SizedBox(width: 40, height: 40);
                            final date = DateTime.utc(_py, _pm, day);
                            final isToday = date.day == DateTime.now().day && date.month == DateTime.now().month && date.year == DateTime.now().year;
                            final isSelected = date.day == widget.selectedDay && date.month == widget.selectedMonth && date.year == widget.selectedYear;
                            return GestureDetector(
                              onTap: () {
                                widget.route.onDayPicked(date);
                                Navigator.of(context).pop();
                              },
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                width: 40, height: 40,
                                decoration: BoxDecoration(
                                  color: isSelected ? AppColors.primary : (isToday ? AppColors.primaryLight : Colors.transparent),
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                    color: isSelected
                                        ? AppColors.border
                                        : isToday
                                            ? AppColors.primaryLight
                                            : Colors.transparent,
                                    width: AppUI.borderWidth,
                                  ),
                                ),
                                child: Center(
                                  child: Text('$day', style: GoogleFonts.cairo(
                                    fontSize: 13,
                                    fontWeight: isSelected ? FontWeight.w800 : FontWeight.w700,
                                    color: isSelected ? AppColors.textPrimary : (isToday ? AppColors.primaryDark : AppColors.textPrimary),
                                  )),
                                ),
                              ),
                            );
                          }),
                        ),
                      );
                    }),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
