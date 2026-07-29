import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../models/schedule_model.dart';

class ScheduleCalendar extends StatefulWidget {
  final DateTime weekStart;
  final List<ScheduleModel> schedules;
  final String currentUserId;
  final Map<String, String> userNames;
  final void Function(DateTime date, String time, String classroom)? onBoxTap;
  final String mode;
  final ValueChanged<DateTime>? onWeekChanged;

  const ScheduleCalendar({
    super.key,
    required this.weekStart,
    required this.schedules,
    required this.currentUserId,
    this.userNames = const {},
    this.onBoxTap,
    required this.mode,
    this.onWeekChanged,
  });

  @override
  State<ScheduleCalendar> createState() => _ScheduleCalendarState();
}

class _ScheduleCalendarState extends State<ScheduleCalendar> {
  late PageController _pageController;
  int _selectedPage = 0;
  int? _pendingSelectPage;

  static const dayNames = ['الاثنين', 'الثلاثاء', 'الأربعاء', 'الخميس', 'الجمعة', 'السبت', 'الأحد'];
  static const monthsAr = [
    'جانفي', 'فيفري', 'مارس', 'أفريل', 'ماي', 'جوان',
    'جويلية', 'أوت', 'سبتمبر', 'أكتوبر', 'نوفمبر', 'ديسمبر',
  ];
  static const classrooms = ['قاعة 1', 'قاعة 2', 'قاعة 3', 'أونلاين'];
  static const hours = [
    '04:00', '05:00', '06:00', '07:00', '08:00', '09:00',
    '10:00', '11:00', '12:00', '13:00', '14:00', '15:00',
    '16:00', '17:00', '18:00', '19:00', '20:00', '21:00',
    '22:00', '23:00',
  ];

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _selectedPage = now.weekday - 1;
    _pageController = PageController(initialPage: _selectedPage);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(ScheduleCalendar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.weekStart != widget.weekStart) {
      final page = _pendingSelectPage ?? 0;
      _pendingSelectPage = null;
      setState(() => _selectedPage = page);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _pageController.animateToPage(page, duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
      });
    }
  }

  DateTime _mondayOf(DateTime d) {
    final weekday = d.weekday;
    return DateTime.utc(d.year, d.month, d.day - (weekday - 1));
  }

  List<ScheduleModel> _schedulesFor(DateTime date, String time, String classroom) {
    return widget.schedules.where((s) =>
      s.date.day == date.day && s.date.month == date.month &&
      s.date.year == date.year && s.startTime == time && s.classroom == classroom
    ).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 0, 0),
          child: _buildDatePickerBar(),
        ),
        const SizedBox(height: 12),
        _buildDaySelector(),
        const SizedBox(height: 8),
        Expanded(child: _buildTimeGrid()),
      ],
    );
  }

  // ── Date Picker Bar (Calendly-style) ──────────────────────

  Widget _buildDatePickerBar() {
    final sel = widget.weekStart.add(Duration(days: _selectedPage));
    return GestureDetector(
      onTap: _showDayPicker,
      child: Container(
        width: 58, height: 58,
        decoration: BoxDecoration(
          color: AppColors.primary,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(color: AppColors.primary.withValues(alpha: 0.35), blurRadius: 14, offset: const Offset(0, 6)),
          ],
        ),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                monthsAr[sel.month - 1],
                style: GoogleFonts.inter(fontSize: 8, fontWeight: FontWeight.w700, color: Colors.white.withValues(alpha: 0.9), height: 1.1),
              ),
              const SizedBox(height: 2),
              Text(
                '${sel.day}',
                style: GoogleFonts.inter(fontSize: 22, fontWeight: FontWeight.w800, color: Colors.white, height: 1.1),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showDayPicker() {
    final sel = widget.weekStart.add(Duration(days: _selectedPage));
    int pickerMonth = sel.month;
    int pickerYear = sel.year;

    Navigator.of(context).push(_PaperCalendarRoute(
      selectedDay: sel.day,
      selectedMonth: sel.month,
      selectedYear: sel.year,
      pickerMonth: pickerMonth,
      pickerYear: pickerYear,
      monthsAr: monthsAr,
      onDayPicked: (date) => _onDayPicked(date),
    ));
  }

  void _onDayPicked(DateTime pickedDate) {
    final newPage = pickedDate.weekday - 1;
    final newWeekStart = _mondayOf(pickedDate);
    if (newWeekStart != widget.weekStart) {
      _pendingSelectPage = newPage;
      widget.onWeekChanged?.call(newWeekStart);
    } else {
      setState(() => _selectedPage = newPage);
      _pageController.animateToPage(newPage, duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
    }
  }


  // ── Day Selector Chips ────────────────────────────────────

  Widget _buildDaySelector() {
    return Center(
      child: SizedBox(
        height: 38,
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          shrinkWrap: true,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          itemCount: 7,
          itemBuilder: (context, index) {
            final page = index;
            final isSelected = page == _selectedPage;
            return GestureDetector(
              onTap: () {
                setState(() => _selectedPage = page);
                _pageController.animateToPage(page, duration: const Duration(milliseconds: 250), curve: Curves.easeOut);
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                margin: const EdgeInsets.symmetric(horizontal: 4),
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
                decoration: BoxDecoration(
                  color: isSelected ? AppColors.primary : AppColors.surface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: isSelected ? AppColors.primary : AppColors.border,
                    width: 1.5,
                  ),
                  boxShadow: isSelected
                      ? [BoxShadow(color: AppColors.primary.withValues(alpha: 0.25), blurRadius: 6, offset: const Offset(0, 2))]
                      : null,
                ),
                child: Center(
                  child: Text(
                    dayNames[index],
                    style: AppTextStyles.calendarDay.copyWith(
                      color: isSelected ? Colors.white : AppColors.textPrimary,
                      fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  // ── Time Grid ─────────────────────────────────────────────

  Widget _buildTimeGrid() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border.withValues(alpha: 0.5)),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 16, offset: const Offset(0, 6)),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(19),
        child: Column(
          children: [
            _buildColumnHeaders(),
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: 7,
                onPageChanged: (i) => setState(() => _selectedPage = i),
                itemBuilder: (context, index) {
                  final date = widget.weekStart.add(Duration(days: index));
                  return ListView.builder(
                    padding: const EdgeInsets.only(top: 4, bottom: 4),
                    itemCount: hours.length,
                    itemBuilder: (context, i) => _buildTimeRow(date, hours[i], i),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildColumnHeaders() {
    return Container(
      padding: const EdgeInsets.fromLTRB(64, 12, 12, 10),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.border.withValues(alpha: 0.6))),
      ),
      child: Row(
        children: List.generate(4, (i) {
          return Expanded(
            child: Center(
              child: Text(classrooms[i],
                style: GoogleFonts.amiri(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildTimeRow(DateTime date, String time, int rowIndex) {
    final isEvenRow = rowIndex % 2 == 0;
    return Container(
      padding: const EdgeInsets.fromLTRB(0, 4, 8, 4),
      decoration: BoxDecoration(
        color: isEvenRow ? Colors.transparent : AppColors.background,
        border: rowIndex > 0
            ? Border(top: BorderSide(color: AppColors.border.withValues(alpha: 0.3)))
            : null,
      ),
      child: Row(
        children: [
          Expanded(
            child: Row(
              children: List.generate(4, (i) {
                return Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(left: i < 3 ? 6 : 0),
                    child: _buildRoomTile(date, time, classrooms[i]),
                  ),
                );
              }),
            ),
          ),
          const SizedBox(width: 4),
            SizedBox(
              width: 56,
              child: Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                  child: Text(timeToRange(time),
                    style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.textSecondary, height: 1),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  String timeToRange(String time) {
    final h = int.parse(time.split(':')[0]);
    final next = h == 23 ? 0 : h + 1;
    return '$next-$h';
  }

  // ── Room Tile ─────────────────────────────────────────────

  Widget _buildRoomTile(DateTime date, String time, String classroom) {
    final schedules = _schedulesFor(date, time, classroom);
    final uid = widget.currentUserId;
    final isPresenter = widget.mode == 'presenter';

    final mySchedule = schedules.where((s) => s.userId == uid).toList();
    final otherSchedules = schedules.where((s) => s.userId != uid).toList();
    final availableOthers = otherSchedules.where((s) => s.status == ScheduleStatus.available).toList();
    final bookedByOther = schedules.where((s) => s.bookedBy != null && s.bookedBy != uid).toList();

    Color bgColor;
    Color borderColor;
    Color? iconColor;
    late IconData icon;
    String? subtitleText;
    Color? subtitleColor;
    bool interactive = true;

    final blocked = schedules.where((s) => s.status == ScheduleStatus.blocked).toList();
    if (blocked.isNotEmpty) {
      return _buildBlockedTile(blocked.first);
    }

    if (isPresenter) {
      if (mySchedule.isNotEmpty) {
        final s = mySchedule.first;
        if (s.bookedBy != null) {
          bgColor = AppColors.confirmedGreenLight;
          borderColor = AppColors.confirmedGreen;
          icon = Icons.person_rounded;
          iconColor = AppColors.confirmedGreen;
          final myName = widget.userNames[uid] ?? 'أنت';
          final testerName = widget.userNames[s.bookedBy] ?? s.bookedBy!;
          subtitleText = '$myName / $testerName محجوز';
          subtitleColor = AppColors.confirmedGreen;
          interactive = false;
        } else {
          bgColor = AppColors.pendingOrangeLight;
          borderColor = AppColors.pendingOrange;
          icon = Icons.check_circle_rounded;
          iconColor = AppColors.pendingOrange;
          subtitleText = 'متاح هذا الوقت ${widget.userNames[uid] ?? "أنت"}';
          subtitleColor = AppColors.pendingOrange;
        }
      } else if (otherSchedules.isNotEmpty) {
        final confirmedOther = otherSchedules.where((s) => s.bookedBy != null).toList();
        if (confirmedOther.isNotEmpty) {
          final s = confirmedOther.first;
          bgColor = AppColors.confirmedGreenLight;
          borderColor = AppColors.confirmedGreen;
          icon = Icons.person_rounded;
          iconColor = AppColors.confirmedGreen;
          final presenterName = widget.userNames[s.userId] ?? s.userId;
          final testerName = widget.userNames[s.bookedBy] ?? s.bookedBy!;
          subtitleText = '$presenterName / $testerName محجوز';
          subtitleColor = AppColors.confirmedGreen;
          interactive = false;
        } else if (classroom != 'أونلاين') {
          final s = otherSchedules.first;
          bgColor = AppColors.pendingOrangeLight;
          borderColor = AppColors.pendingOrange;
          icon = Icons.lock_rounded;
          iconColor = AppColors.pendingOrange;
          subtitleText = widget.userNames[s.userId] ?? s.userId;
          subtitleColor = AppColors.pendingOrange;
          interactive = false;
        } else {
          if (classroom == 'أونلاين' && availableOthers.isNotEmpty) {
            bgColor = AppColors.background;
            borderColor = AppColors.border;
            icon = Icons.people_rounded;
            iconColor = AppColors.textSecondary;
          } else {
            bgColor = AppColors.background;
            borderColor = AppColors.border;
            icon = Icons.add_rounded;
            iconColor = AppColors.textSecondary;
          }
        }
      } else {
        bgColor = AppColors.background;
        borderColor = AppColors.border;
        icon = Icons.add_rounded;
        iconColor = AppColors.textSecondary;
      }
    } else {
      final myOwnSchedule = schedules.where((s) => s.userId == uid && s.status == ScheduleStatus.available).toList();
      final available = schedules.where((s) => s.status == ScheduleStatus.available && s.userId != uid).toList();
      final myBooking = schedules.where((s) => s.bookedBy == uid).toList();

      if (myBooking.isNotEmpty) {
        final s = myBooking.first;
        bgColor = AppColors.confirmedGreenLight;
        borderColor = AppColors.confirmedGreen;
        icon = Icons.person_rounded;
        iconColor = AppColors.confirmedGreen;
        final presenterName = widget.userNames[s.userId] ?? s.userId;
        final myName = widget.userNames[uid] ?? 'أنت';
        subtitleText = '$presenterName / $myName محجوز';
        subtitleColor = AppColors.confirmedGreen;
      } else if (available.isNotEmpty) {
        bgColor = AppColors.pendingOrangeLight;
        borderColor = AppColors.pendingOrange;
        icon = Icons.add_circle_outline_rounded;
        iconColor = AppColors.pendingOrange;
        if (classroom == 'أونلاين' && available.length > 1) {
          subtitleText = '${available.length} متاح';
        } else {
          subtitleText = 'متاح هذا الوقت ${widget.userNames[available.first.userId] ?? "عارض"}';
        }
        subtitleColor = AppColors.pendingOrange;
      } else if (myOwnSchedule.isNotEmpty) {
        bgColor = AppColors.pendingOrangeLight;
        borderColor = AppColors.pendingOrange;
        icon = Icons.check_circle_rounded;
        iconColor = AppColors.pendingOrange;
        subtitleText = 'أنت حجزت هذا الوقت';
        subtitleColor = AppColors.pendingOrange;
      } else if (bookedByOther.isNotEmpty) {
        final s = bookedByOther.first;
        bgColor = AppColors.confirmedGreenLight;
        borderColor = AppColors.confirmedGreen;
        icon = Icons.lock_rounded;
        iconColor = AppColors.confirmedGreen;
        final presenterName = widget.userNames[s.userId] ?? s.userId;
        final testerName = widget.userNames[s.bookedBy] ?? s.bookedBy!;
        subtitleText = '$presenterName / $testerName محجوز';
        subtitleColor = AppColors.confirmedGreen;
        interactive = false;
      } else {
        bgColor = AppColors.background;
        borderColor = AppColors.border.withValues(alpha: 0.4);
        icon = Icons.block_rounded;
        iconColor = AppColors.textDisabled;
        subtitleText = 'لا يوجد';
        subtitleColor = AppColors.textDisabled;
        interactive = false;
      }
    }

    return GestureDetector(
      onTap: interactive ? () => widget.onBoxTap?.call(date, time, classroom) : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        height: 72,
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: borderColor, width: interactive ? 1.5 : 1),
          boxShadow: interactive
              ? [
                  BoxShadow(color: borderColor.withValues(alpha: 0.15), blurRadius: 6, offset: const Offset(0, 2)),
                  BoxShadow(color: borderColor.withValues(alpha: 0.08), blurRadius: 12, offset: const Offset(0, 4)),
                ]
              : null,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 18, color: iconColor),
            const SizedBox(height: 4),
            Text(classroom, style: AppTextStyles.roomName.copyWith(
              color: interactive ? AppColors.textPrimary : AppColors.textDisabled,
              fontSize: 10,
            ), maxLines: 1, overflow: TextOverflow.ellipsis, textAlign: TextAlign.center),
            if (subtitleText != null) ...[
              const SizedBox(height: 2),
              Text(subtitleText, style: AppTextStyles.roomStatus.copyWith(
                color: subtitleColor ?? AppColors.textSecondary,
                fontSize: 8,
              ), maxLines: 1, overflow: TextOverflow.ellipsis, textAlign: TextAlign.center),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildBlockedTile(ScheduleModel schedule) {
    return GestureDetector(
      child: Container(
        height: 72,
        decoration: BoxDecoration(
          color: const Color(0xFF2D2D2D),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFF1A1A1A)),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.block_rounded, size: 16, color: Colors.white.withValues(alpha: 0.5)),
            const SizedBox(height: 4),
            Text(schedule.classroom, style: GoogleFonts.amiri(
              fontSize: 10, fontWeight: FontWeight.w600, color: Colors.white.withValues(alpha: 0.4)),
              maxLines: 1, overflow: TextOverflow.ellipsis, textAlign: TextAlign.center),
            const SizedBox(height: 2),
            Text(schedule.blockReason ?? 'محظور', style: GoogleFonts.inter(
              fontSize: 8, fontWeight: FontWeight.w500, color: Colors.white.withValues(alpha: 0.35)),
              maxLines: 1, overflow: TextOverflow.ellipsis, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}

// ── Paper Calendar Route ─────────────────────────────────────────

class _PaperCalendarRoute extends PopupRoute {
  @override
  final Duration transitionDuration = const Duration(milliseconds: 380);
  @override
  final Duration reverseTransitionDuration = const Duration(milliseconds: 320);

  final int selectedDay, selectedMonth, selectedYear;
  final int pickerMonth, pickerYear;
  final List<String> monthsAr;
  final ValueChanged<DateTime> onDayPicked;

  _PaperCalendarRoute({
    required this.selectedDay,
    required this.selectedMonth,
    required this.selectedYear,
    required this.pickerMonth,
    required this.pickerYear,
    required this.monthsAr,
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
  final _PaperCalendarRoute route;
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
    final startWeekday = firstDay.weekday % 7;
    final totalDays = lastDay.day;

    List<int> daysGrid() {
      final days = <int>[];
      for (int i = 0; i < startWeekday; i++) days.add(0);
      for (int i = 1; i <= totalDays; i++) days.add(i);
      while (days.length % 7 != 0) days.add(0);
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
            decoration: BoxDecoration(
              color: const Color(0xFFFFFFFF),
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(color: Colors.black.withValues(alpha: 0.15), blurRadius: 60, offset: const Offset(0, 20)),
                BoxShadow(color: Colors.black.withValues(alpha: 0.08), blurRadius: 20, offset: const Offset(0, 8)),
              ],
            ),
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
                            if (_pm == 1) { _pm = 12; _py--; } else _pm--;
                            setState(() {});
                          },
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: AppColors.background.withValues(alpha: 0.7),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(Icons.chevron_left_rounded, size: 22, color: AppColors.textPrimary),
                          ),
                        ),
                        Text(
                          '${widget.route.monthsAr[_pm - 1]} $_py',
                          style: GoogleFonts.amiri(fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
                        ),
                        GestureDetector(
                          onTap: () {
                            if (_pm == 12) { _pm = 1; _py++; } else _pm++;
                            setState(() {});
                          },
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: AppColors.background.withValues(alpha: 0.7),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(Icons.chevron_right_rounded, size: 22, color: AppColors.textPrimary),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: ['الأحد', 'السبت', 'الجمعة', 'الخميس', 'الأربعاء', 'الثلاثاء', 'الإثنين'].map((d) =>
                        Expanded(
                          child: Center(
                            child: Text(d, style: GoogleFonts.amiri(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.textSecondary.withValues(alpha: 0.7))),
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
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Center(
                                  child: Text('$day', style: GoogleFonts.inter(
                                    fontSize: 15,
                                    fontWeight: isSelected ? FontWeight.w800 : (isToday ? FontWeight.w700 : FontWeight.w500),
                                    color: isSelected ? Colors.white : (isToday ? AppColors.primary : AppColors.textPrimary),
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
