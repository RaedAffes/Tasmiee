import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../theme/app_ui.dart';
import 'paper_calendar.dart';
import '../models/schedule_model.dart';

class ScheduleCalendar extends StatefulWidget {
  final DateTime weekStart;
  final DateTime selectedDate;
  final List<ScheduleModel> schedules;
  final String currentUserId;
  final Map<String, String> userNames;
  final void Function(DateTime date, String time, String classroom)? onBoxTap;
  final String mode;
  final ValueChanged<DateTime>? onDateChanged;
  final List<String> classrooms;
  final Map<String, int> places;

  const ScheduleCalendar({
    super.key,
    required this.weekStart,
    required this.selectedDate,
    required this.schedules,
    required this.currentUserId,
    this.userNames = const {},
    this.onBoxTap,
    required this.mode,
    this.onDateChanged,
    this.classrooms = const ['قاعة 1', 'قاعة 2', 'قاعة 3', 'أونلاين'],
    this.places = const {},
  });

  @override
  State<ScheduleCalendar> createState() => _ScheduleCalendarState();
}

class _ScheduleCalendarState extends State<ScheduleCalendar> {
  late PageController _pageController;
  final _dayScrollController = ScrollController();
  static const _dayItemExtent = 100.0;
  int _selectedPage = 0;

  static const dayNames = ['الاثنين', 'الثلاثاء', 'الأربعاء', 'الخميس', 'الجمعة', 'السبت', 'الأحد'];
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
    WidgetsBinding.instance.addPostFrameCallback((_) => _scrollSelectedDayIntoView());
  }

  void _scrollSelectedDayIntoView() {
    if (!_dayScrollController.hasClients) return;
    final pos = _dayScrollController.position;
    if (!pos.hasContentDimensions) return;
    final target = (_selectedPage * _dayItemExtent + _dayItemExtent / 2) - pos.viewportDimension / 2;
    final clamped = target.clamp(0.0, pos.maxScrollExtent);
    if ((clamped - pos.pixels).abs() < 1) return;
    _dayScrollController.animateTo(
      clamped,
      duration: const Duration(milliseconds: 320),
      curve: Curves.easeOutCubic,
    );
  }

  String _nameOf(String? uid) {
    if (uid == null) return '…';
    return widget.userNames[uid] ?? '…';
  }

  @override
  void dispose() {
    _pageController.dispose();
    _dayScrollController.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(ScheduleCalendar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selectedDate != widget.selectedDate ||
        oldWidget.weekStart != widget.weekStart) {
      final page = widget.selectedDate.weekday - 1;
      setState(() => _selectedPage = page);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _pageController.animateToPage(page, duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
          _scrollSelectedDayIntoView();
        }
      });
    }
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
        decoration: AppUI.button(color: AppColors.primary, radius: 12),
        child: Center(
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 260),
            switchInCurve: Curves.easeOutCubic,
            switchOutCurve: Curves.easeIn,
            transitionBuilder: (child, animation) => FadeTransition(
              opacity: animation,
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0, 0.25),
                  end: Offset.zero,
                ).animate(animation),
                child: child,
              ),
            ),
            child: Column(
              key: ValueKey(sel),
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  monthsAr[sel.month - 1],
                  style: GoogleFonts.cairo(fontSize: 11, fontWeight: FontWeight.w800, color: AppColors.textPrimary, height: 1.1),
                ),
                const SizedBox(height: 2),
                Text(
                  '${sel.day}',
                  style: GoogleFonts.cairo(fontSize: 22, fontWeight: FontWeight.w800, color: AppColors.textPrimary, height: 1.1),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showDayPicker() {
    final sel = widget.weekStart.add(Duration(days: _selectedPage));
    int pickerMonth = sel.month;
    int pickerYear = sel.year;

    Navigator.of(context).push(PaperCalendarRoute(
      selectedDay: sel.day,
      selectedMonth: sel.month,
      selectedYear: sel.year,
      pickerMonth: pickerMonth,
      pickerYear: pickerYear,
      onDayPicked: (date) => _onDayPicked(date),
    ));
  }

  void _onDayPicked(DateTime pickedDate) {
    widget.onDateChanged?.call(pickedDate);
  }


  // ── Day Selector Chips ────────────────────────────────────

  Widget _buildDaySelector() {
    return Center(
      child: SizedBox(
        height: 38,
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          controller: _dayScrollController,
          itemExtent: _dayItemExtent,
          shrinkWrap: true,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          itemCount: 7,
          itemBuilder: (context, index) {
            final page = index;
            final isSelected = page == _selectedPage;
            return Center(
              child: GestureDetector(
                onTap: () {
                  setState(() => _selectedPage = page);
                  _pageController.animateToPage(page, duration: const Duration(milliseconds: 250), curve: Curves.easeOut);
                  _scrollSelectedDayIntoView();
                  widget.onDateChanged?.call(widget.weekStart.add(Duration(days: page)));
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
                  decoration: AppUI.chip(
                    color: isSelected ? AppColors.primary : AppColors.surface,
                    radius: 12,
                  ),
                  child: Center(
                    child: Text(
                      dayNames[index],
                      style: AppTextStyles.calendarDay.copyWith(
                        color: isSelected ? AppColors.textPrimary : AppColors.textPrimary,
                        fontWeight: isSelected ? FontWeight.w800 : FontWeight.w700,
                      ),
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

  /// When more than 3 real classrooms exist (excluding أونلاين), the grid
  /// becomes horizontally swipeable with fixed-width columns instead of
  /// shrinking the tiles.
  bool get _needsHorizontalScroll => widget.classrooms.length > 4;

  Widget _buildTimeGrid() {
    final scrollable = _needsHorizontalScroll;
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12),
      decoration: AppUI.card(radius: 14),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Column(
          children: [
            if (!scrollable) _buildColumnHeaders(),
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: 7,
                onPageChanged: (i) {
                  setState(() => _selectedPage = i);
                  _scrollSelectedDayIntoView();
                },
                itemBuilder: (context, index) {
                  final date = widget.weekStart.add(Duration(days: index));
                  return _DayPageTransition(
                    controller: _pageController,
                    page: index,
                    child: scrollable
                        ? _buildScrollableDay(date)
                        : ListView.builder(
                            padding: const EdgeInsets.only(top: 4, bottom: 4),
                            itemCount: hours.length,
                            itemBuilder: (context, i) => _buildTimeRow(date, hours[i], i),
                          ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// One day's table as a horizontally scrollable grid. The header row and
  /// the columns live in the same scroll view, so each column name always
  /// stays exactly above its column while swiping.
  Widget _buildScrollableDay(DateTime date) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.only(top: 4, bottom: 4),
      child: SingleChildScrollView(
        scrollDirection: Axis.vertical,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildColumnHeaders(fixedWidth: true),
            for (var i = 0; i < hours.length; i++)
              _buildTimeRow(date, hours[i], i, fixedWidth: true),
          ],
        ),
      ),
    );
  }

  Widget _buildColumnHeaders({bool fixedWidth = false}) {
    return Container(
      padding: const EdgeInsets.fromLTRB(8, 12, 8, 10),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.borderLight, width: 2)),
      ),
      child: Row(
        children: [
          const SizedBox(width: 47),
          if (fixedWidth)
            Row(
              children: List.generate(widget.classrooms.length, (i) {
                return SizedBox(
                  width: 160,
                  child: Padding(
                    padding: EdgeInsets.only(left: i < widget.classrooms.length - 1 ? 6 : 0),
                    child: Center(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(widget.classrooms[i],
                          style: GoogleFonts.cairo(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                      ),
                    ),
                  ),
                );
              }),
            )
          else
            Expanded(
              child: Row(
                children: List.generate(widget.classrooms.length, (i) {
                  return Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(left: i < widget.classrooms.length - 1 ? 6 : 0),
                      child: Center(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(widget.classrooms[i],
                            style: GoogleFonts.cairo(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                        ),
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

  Widget _buildTimeRow(DateTime date, String time, int rowIndex, {bool fixedWidth = false}) {
    final isEvenRow = rowIndex % 2 == 0;
    final cells = Row(
      children: List.generate(widget.classrooms.length, (i) {
        final tile = Padding(
          padding: EdgeInsets.only(left: i < widget.classrooms.length - 1 ? 6 : 0),
          child: _buildRoomTile(date, time, widget.classrooms[i]),
        );
        return fixedWidth ? SizedBox(width: 160, child: tile) : Expanded(child: tile);
      }),
    );
    return Container(
      padding: const EdgeInsets.fromLTRB(8, 4, 8, 4),
      decoration: BoxDecoration(
        color: isEvenRow ? Colors.transparent : AppColors.background,
        border: rowIndex > 0
            ? Border(top: BorderSide(color: AppColors.borderLight))
            : null,
      ),
      child: Row(
        children: [
          SizedBox(
            width: 44,
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                child: Text(timeToRange(time),
                  style: GoogleFonts.cairo(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.textSecondary, height: 1),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ),
          const SizedBox(width: 3),
          if (fixedWidth) cells else Expanded(child: cells),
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

    // أونلاين and any classroom with more than one place behave like أونلاين:
    // multiple candidates can coexist and a picker is shown to choose one.
    final multi = classroom == 'أونلاين' || (widget.places[classroom] ?? 1) > 1;

    final mySchedule = schedules.where((s) => s.userId == uid).toList();
    final otherSchedules = schedules.where((s) => s.userId != uid).toList();
    final availableOthers = otherSchedules.where((s) => s.status == ScheduleStatus.available).toList();
    final bookedByOther = schedules.where((s) => s.bookedBy != null && s.bookedBy != uid).toList();

    Color bgColor;
    Color borderColor;
    Color iconColor = AppColors.textSecondary;
    late IconData icon;
    String? subtitleText;
    Color? subtitleColor;
    bool interactive = true;
    String? footerText;

    final blocked = schedules.where((s) => s.status == ScheduleStatus.blocked).toList();
    if (blocked.isNotEmpty) {
      return _buildBlockedTile(blocked.first);
    }

    if (isPresenter) {
      final confirmedInBox = schedules.where((s) => s.bookedBy != null).toList();
      final myConfirmed = confirmedInBox.where((s) => s.userId == uid || s.bookedBy == uid).toList();
      final cap = multi ? (widget.places[classroom] ?? 1) : 1;
      final full = confirmedInBox.isNotEmpty && confirmedInBox.length >= cap;
      if (myConfirmed.isNotEmpty) {
        final s = myConfirmed.first;
        bgColor = AppColors.confirmedGreen;
        borderColor = AppColors.border;
        icon = Icons.person_rounded;
        iconColor = AppColors.onSuccess;
        final presenterName = _nameOf(s.userId);
        final testerName = _nameOf(s.bookedBy);
        subtitleText = '$presenterName / $testerName محجوزة';
        subtitleColor = AppColors.onSuccess;
        footerText = 'موكد';
        interactive = false;
      } else if (full) {
        final s = confirmedInBox.first;
        bgColor = AppColors.confirmedGreen;
        borderColor = AppColors.border;
        icon = Icons.lock_rounded;
        iconColor = AppColors.onSuccess;
        final presenterName = _nameOf(s.userId);
        final testerName = _nameOf(s.bookedBy);
        subtitleText = '$presenterName / $testerName محجوزة';
        subtitleColor = AppColors.onSuccess;
        footerText = 'موكد';
        interactive = false;
      } else if (mySchedule.isNotEmpty) {
        bgColor = AppColors.primary;
        borderColor = AppColors.border;
        icon = Icons.check_circle_rounded;
        iconColor = AppColors.onPrimary;
        subtitleText = 'أنت حجزت هذا الوقت';
        subtitleColor = AppColors.onPrimary;
      } else if (otherSchedules.isNotEmpty) {
        if (!multi) {
          if (availableOthers.isNotEmpty) {
            final s = availableOthers.first;
            bgColor = AppColors.primary;
            borderColor = AppColors.border;
            icon = Icons.add_circle_outline_rounded;
            iconColor = AppColors.onPrimary;
            subtitleText = _nameOf(s.userId);
            subtitleColor = AppColors.onPrimary;
            footerText = 'قبول';
          } else {
            final s = otherSchedules.first;
            bgColor = AppColors.primary;
            borderColor = AppColors.border;
            icon = Icons.lock_rounded;
            iconColor = AppColors.onPrimary;
            subtitleText = _nameOf(s.userId);
            subtitleColor = AppColors.onPrimary;
            interactive = false;
          }
        } else {
          if (confirmedInBox.isNotEmpty) {
            final s = confirmedInBox.first;
            final presenterName = _nameOf(s.userId);
            final testerName = _nameOf(s.bookedBy);
            bgColor = AppColors.background;
            borderColor = AppColors.border;
            icon = Icons.people_rounded;
            iconColor = AppColors.textSecondary;
            subtitleText = '$presenterName / $testerName محجوزة';
            subtitleColor = AppColors.textSecondary;
            footerText = 'متاح';
          } else if (availableOthers.isNotEmpty) {
            bgColor = AppColors.background;
            borderColor = AppColors.border;
            icon = Icons.people_rounded;
            iconColor = AppColors.textSecondary;
            footerText = 'متاح';
          } else {
            bgColor = AppColors.background;
            borderColor = AppColors.border;
            icon = Icons.add_rounded;
            iconColor = AppColors.textSecondary;
            footerText = 'متاح';
          }
        }
      } else {
        bgColor = AppColors.background;
        borderColor = AppColors.border;
        icon = Icons.add_rounded;
        iconColor = AppColors.textSecondary;
        footerText = 'متاح';
      }
    } else {
      final myOwnSchedule = schedules.where((s) => s.userId == uid && s.status == ScheduleStatus.available).toList();
      final available = schedules.where((s) => s.status == ScheduleStatus.available && s.userId != uid).toList();
      final myBooking = schedules.where((s) => s.bookedBy == uid).toList();

      if (myBooking.isNotEmpty) {
        final s = myBooking.first;
        final presenterName = _nameOf(s.userId);
        final testerName = _nameOf(s.bookedBy);
        bgColor = AppColors.confirmedGreen;
        borderColor = AppColors.border;
        icon = Icons.person_rounded;
        iconColor = AppColors.onSuccess;
        subtitleText = '$presenterName / $testerName محجوزة';
        subtitleColor = AppColors.onSuccess;
        footerText = 'موكد';
      } else if (available.isNotEmpty) {
        bgColor = AppColors.primary;
        borderColor = AppColors.border;
        icon = Icons.add_circle_outline_rounded;
        iconColor = AppColors.onPrimary;
        final names = available.map((s) => _nameOf(s.userId)).toList();
        subtitleText = names.length > 1 ? names.join(' • ') : names.first;
        subtitleColor = AppColors.onPrimary;
      } else if (myOwnSchedule.isNotEmpty) {
        bgColor = AppColors.primary;
        borderColor = AppColors.border;
        icon = Icons.check_circle_rounded;
        iconColor = AppColors.onPrimary;
        subtitleText = 'أنت أضفت هذا الموعد';
        subtitleColor = AppColors.onPrimary;
        } else if (bookedByOther.isNotEmpty && !multi) {
           final s = bookedByOther.first;
           final presenterName = _nameOf(s.userId);
           final bookerName = _nameOf(s.bookedBy);
           bgColor = AppColors.confirmedGreen;
           borderColor = AppColors.border;
           icon = Icons.lock_rounded;
           iconColor = AppColors.onSuccess;
           subtitleText = '$presenterName / $bookerName محجوزة';
           subtitleColor = AppColors.onSuccess;
           footerText = 'موكد';
           interactive = false;
        } else if (bookedByOther.isNotEmpty) {
           final s = bookedByOther.first;
           final presenterName = _nameOf(s.userId);
           final bookerName = _nameOf(s.bookedBy);
           bgColor = AppColors.background;
           borderColor = AppColors.border;
           icon = Icons.people_rounded;
           iconColor = AppColors.textSecondary;
           subtitleText = '$presenterName / $bookerName محجوزة';
           subtitleColor = AppColors.textSecondary;
           footerText = 'متاح';
        } else {
          bgColor = AppColors.background;
          borderColor = AppColors.border;
          icon = Icons.add_circle_outline_rounded;
          iconColor = AppColors.textSecondary;
           subtitleText = null;
           subtitleColor = AppColors.textDisabled;
           footerText = 'إضافة موعد';
           interactive = true;
        }
     }

    final footerBg = _footerColor(bgColor);
    final showBorder = interactive ? borderColor : borderColor.withValues(alpha: 0.5);
    final contentColor = bgColor == AppColors.confirmedGreen
        ? AppColors.onSuccess
        : bgColor == AppColors.primary
            ? AppColors.onPrimary
            : AppColors.textPrimary;

    return GestureDetector(
      onTap: interactive ? () => widget.onBoxTap?.call(date, time, classroom) : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: showBorder, width: AppUI.borderWidth),
          boxShadow: [AppUI.hardShadow(offset: const Offset(0, 3))],
        ),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final compact = constraints.maxWidth < 140;
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: double.infinity,
                  padding: compact
                      ? EdgeInsets.fromLTRB(8, 10, 8, subtitleText != null ? 6 : 10)
                      : EdgeInsets.fromLTRB(12, 12, 12, subtitleText != null ? 6 : 12),
                  decoration: BoxDecoration(
                    color: bgColor,
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(9),
                      topRight: Radius.circular(9),
                    ),
                  ),
                  child: compact
                      ? _buildCompactTileContent(icon, iconColor, classroom, contentColor, subtitleText, subtitleColor)
                      : _buildWideTileContent(icon, iconColor, classroom, contentColor, subtitleText, subtitleColor),
                ),
                Container(
                  width: double.infinity,
                  padding: compact ? const EdgeInsets.fromLTRB(8, 6, 8, 8) : const EdgeInsets.fromLTRB(12, 8, 12, 10),
                  decoration: BoxDecoration(
                    color: footerBg,
                    borderRadius: const BorderRadius.only(
                      bottomLeft: Radius.circular(9),
                      bottomRight: Radius.circular(9),
                    ),
                    border: Border(top: BorderSide(color: borderColor.withValues(alpha: 0.25), width: 1)),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 6, height: 6,
                        decoration: BoxDecoration(
                          color: bgColor == AppColors.primary ? AppColors.onPrimaryDark : iconColor,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: AlignmentDirectional.centerStart,
                          child: Text(
                            footerText ??
                                (bgColor == AppColors.confirmedGreen
                                    ? 'موكد'
                                    : bgColor == AppColors.primary
                                        ? 'بالانتظار'
                                        : ''),
                            style: GoogleFonts.cairo(
                              fontSize: 11, fontWeight: FontWeight.w700,
                              color: bgColor == AppColors.primary ? AppColors.onPrimaryDark : iconColor,
                              height: 1.3,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildWideTileContent(IconData icon, Color iconColor, String classroom, Color contentColor, String? subtitleText, Color? subtitleColor) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 20, color: iconColor),
            const SizedBox(width: 8),
            Expanded(
              child: Text(classroom, style: GoogleFonts.cairo(
                fontSize: 15, fontWeight: FontWeight.w700,
                color: contentColor,
                height: 1.3,
              ), maxLines: 1, overflow: TextOverflow.ellipsis),
            ),
          ],
        ),
        if (subtitleText != null) ...[
          const SizedBox(height: 8),
          Text(subtitleText, style: GoogleFonts.cairo(
            fontSize: 13, fontWeight: FontWeight.w600,
            color: subtitleColor ?? AppColors.textSecondary,
            height: 1.4,
          ), maxLines: 2, overflow: TextOverflow.ellipsis),
        ],
      ],
    );
  }

  Widget _buildCompactTileContent(IconData icon, Color iconColor, String classroom, Color contentColor, String? subtitleText, Color? subtitleColor) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 18, color: iconColor),
        const SizedBox(height: 6),
        Text(classroom, style: GoogleFonts.cairo(
          fontSize: 13, fontWeight: FontWeight.w800,
          color: contentColor,
          height: 1.3,
        ), textAlign: TextAlign.center, maxLines: 2, overflow: TextOverflow.ellipsis),
        if (subtitleText != null) ...[
          const SizedBox(height: 6),
          Text(subtitleText, style: GoogleFonts.cairo(
            fontSize: 11, fontWeight: FontWeight.w600,
            color: subtitleColor ?? AppColors.textSecondary,
            height: 1.4,
          ), textAlign: TextAlign.center, maxLines: 3, overflow: TextOverflow.ellipsis),
        ],
      ],
    );
  }

  Color _footerColor(Color mainBg) {
    if (mainBg == AppColors.confirmedGreen) return const Color(0xFF2F6E41);
    if (mainBg == AppColors.primary) return AppColors.primaryDark;
    return AppColors.booked;
  }

  Widget _buildBlockedTile(ScheduleModel schedule) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.border, width: AppUI.borderWidth),
        boxShadow: [AppUI.hardShadow(offset: const Offset(0, 3))],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
            decoration: const BoxDecoration(
              color: AppColors.textPrimary,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(9),
                topRight: Radius.circular(9),
              ),
            ),
            child: Row(
              children: [
                Icon(Icons.block_rounded, size: 18, color: Colors.white.withValues(alpha: 0.55)),
                const SizedBox(width: 8),
                Expanded(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: AlignmentDirectional.centerStart,
                    child: Text(schedule.classroom, style: GoogleFonts.cairo(
                      fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.onInk, height: 1.3)),
                  ),
                ),
              ],
            ),
          ),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
            decoration: const BoxDecoration(
              color: Color(0xFF14110B),
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(9),
                bottomRight: Radius.circular(9),
              ),
            ),
            child: Row(
              children: [
                Container(width: 6, height: 6,
                  decoration: const BoxDecoration(color: Color(0xFF8A8072), shape: BoxShape.circle),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: AlignmentDirectional.centerStart,
                    child: Text('غير متاح', style: GoogleFonts.cairo(
                      fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.onInk, height: 1.3)),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DayPageTransition extends StatelessWidget {
  const _DayPageTransition({
    required this.controller,
    required this.page,
    required this.child,
  });

  final PageController controller;
  final int page;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      child: child,
      builder: (context, child) {
        final pos = controller.position;
        double delta = 0;
        if (pos.hasContentDimensions && pos.maxScrollExtent > 0) {
          delta = (controller.page ?? page.toDouble()) - page;
        }
        final d = delta.abs().clamp(0.0, 1.0).toDouble();
        return Opacity(
          opacity: 1 - d * 0.35,
          child: Transform.translate(
            offset: Offset(0, 10 * d),
            child: Transform.scale(scale: 1 - d * 0.06, child: child),
          ),
        );
      },
    );
  }
}
