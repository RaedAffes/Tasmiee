import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import 'paper_calendar.dart';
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
          const SizedBox(width: 4),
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
      if (mySchedule.isNotEmpty) {
        final s = mySchedule.first;
        if (s.bookedBy != null) {
          bgColor = AppColors.confirmedGreenLight;
          borderColor = AppColors.confirmedGreen;
          icon = Icons.person_rounded;
          iconColor = AppColors.confirmedGreen;
          final presenterName = widget.userNames[s.userId] ?? s.userId;
          final testerName = widget.userNames[s.bookedBy] ?? s.bookedBy!;
          subtitleText = '$presenterName / $testerName محجوزة';
          subtitleColor = AppColors.confirmedGreen;
          footerText = 'موكد';
          interactive = false;
        } else {
          bgColor = AppColors.pendingOrangeLight;
          borderColor = AppColors.pendingOrange;
          icon = Icons.check_circle_rounded;
          iconColor = AppColors.pendingOrange;
          subtitleText = 'أنت من حجزت هذا الوقت';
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
          subtitleText = '$presenterName / $testerName محجوزة';
          subtitleColor = AppColors.confirmedGreen;
          footerText = 'موكد';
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
        final presenterName = widget.userNames[s.userId] ?? s.userId;
        final myName = widget.userNames[uid] ?? 'أنت';
        bgColor = AppColors.confirmedGreenLight;
        borderColor = AppColors.confirmedGreen;
        icon = Icons.person_rounded;
        iconColor = AppColors.confirmedGreen;
        subtitleText = '$presenterName / $myName محجوزة';
        subtitleColor = AppColors.confirmedGreen;
        footerText = 'موكد';
      } else if (available.isNotEmpty) {
        bgColor = AppColors.pendingOrangeLight;
        borderColor = AppColors.pendingOrange;
        icon = Icons.add_circle_outline_rounded;
        iconColor = AppColors.pendingOrange;
        final firstName = widget.userNames[available.first.userId] ?? available.first.userId;
        subtitleText = firstName;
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
          final presenterName = widget.userNames[s.userId] ?? s.userId;
          final bookerName = widget.userNames[s.bookedBy] ?? s.bookedBy!;
          bgColor = AppColors.confirmedGreenLight;
          borderColor = AppColors.confirmedGreen;
          icon = Icons.lock_rounded;
          iconColor = AppColors.confirmedGreen;
          subtitleText = '$presenterName / $bookerName محجوزة';
          subtitleColor = AppColors.confirmedGreen;
          footerText = 'موكد';
          interactive = false;
       } else {
          bgColor = AppColors.background;
          borderColor = AppColors.border.withValues(alpha: 0.4);
          icon = Icons.block_rounded;
          iconColor = AppColors.textDisabled;
           subtitleText = null;
           subtitleColor = AppColors.textDisabled;
           footerText = 'لا يوجد';
           interactive = false;
        }
     }

    final footerBg = _footerColor(bgColor);
    final showBorder = interactive ? borderColor : borderColor.withValues(alpha: 0.5);

    return GestureDetector(
      onTap: interactive ? () => widget.onBoxTap?.call(date, time, classroom) : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: showBorder, width: 1),
          boxShadow: [
            BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 12, offset: const Offset(0, 4)),
            BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 24, offset: const Offset(0, 8)),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: double.infinity,
              padding: EdgeInsets.fromLTRB(12, 12, 12, subtitleText != null ? 6 : 12),
              decoration: BoxDecoration(
                color: bgColor,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(17),
                  topRight: Radius.circular(17),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(icon, size: 20, color: iconColor),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(classroom, style: GoogleFonts.amiri(
                          fontSize: 15, fontWeight: FontWeight.w700,
                          color: interactive ? AppColors.textPrimary : AppColors.textDisabled,
                          height: 1.3,
                        ), maxLines: 1, overflow: TextOverflow.ellipsis),
                      ),
                    ],
                  ),
                  if (subtitleText != null) ...[
                    const SizedBox(height: 8),
                    Text(subtitleText, style: GoogleFonts.amiri(
                      fontSize: 13, fontWeight: FontWeight.w500,
                      color: subtitleColor ?? AppColors.textSecondary,
                      height: 1.4,
                    ), maxLines: 2, overflow: TextOverflow.ellipsis),
                  ],
                ],
              ),
            ),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
              decoration: BoxDecoration(
                color: footerBg,
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(17),
                  bottomRight: Radius.circular(17),
                ),
                border: Border(top: BorderSide(color: borderColor.withValues(alpha: 0.12))),
              ),
              child: Row(
                children: [
                  Container(
                    width: 6, height: 6,
                    decoration: BoxDecoration(
                      color: iconColor,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    footerText ??
                        (bgColor == AppColors.confirmedGreenLight
                            ? 'موكد'
                            : bgColor == AppColors.pendingOrangeLight
                                ? 'بالانتظار'
                                : ''),
                    style: GoogleFonts.amiri(
                      fontSize: 11, fontWeight: FontWeight.w600,
                      color: iconColor,
                      height: 1.3,
                    ),
                  ),
                  const Spacer(),
                  if (interactive)
                    Icon(Icons.chevron_left_rounded, size: 14, color: AppColors.textDisabled.withValues(alpha: 0.5)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _footerColor(Color mainBg) {
    if (mainBg == AppColors.confirmedGreenLight) return const Color(0xFFC5E6CD);
    if (mainBg == AppColors.pendingOrangeLight) return const Color(0xFFFEE8CD);
    return const Color(0xFFF0F2F3);
  }

  Widget _buildBlockedTile(ScheduleModel schedule) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFF1A1A1A)),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 12, offset: const Offset(0, 4)),
          BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 24, offset: const Offset(0, 8)),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
            decoration: const BoxDecoration(
              color: Color(0xFF2D2D2D),
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(17),
                topRight: Radius.circular(17),
              ),
            ),
            child: Row(
              children: [
                Icon(Icons.block_rounded, size: 18, color: Colors.white.withValues(alpha: 0.5)),
                const SizedBox(width: 8),
                Text(schedule.classroom, style: GoogleFonts.amiri(
                  fontSize: 15, fontWeight: FontWeight.w700, color: Colors.white.withValues(alpha: 0.6), height: 1.3),
                  maxLines: 1, overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
            decoration: const BoxDecoration(
              color: Color(0xFF1A1A1A),
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(17),
                bottomRight: Radius.circular(17),
              ),
            ),
            child: Row(
              children: [
                Container(width: 6, height: 6,
                  decoration: const BoxDecoration(color: Color(0xFF6B6B6B), shape: BoxShape.circle),
                ),
                const SizedBox(width: 6),
                Text('غير متاح', style: GoogleFonts.amiri(
                  fontSize: 11, fontWeight: FontWeight.w500, color: Colors.white.withValues(alpha: 0.4), height: 1.3),
                  maxLines: 1, overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
