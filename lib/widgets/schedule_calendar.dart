import 'dart:async';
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

  /// When [targetVersion] changes, the calendar jumps straight to the box
  /// described by [targetDate] / [targetTime] / [targetClassroom] and flashes
  /// it in [targetColor], so a slot picked from a category list is reached
  /// directly.
  final DateTime? targetDate;
  final String? targetTime;
  final String? targetClassroom;
  final Color targetColor;
  final int targetVersion;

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
    this.targetDate,
    this.targetTime,
    this.targetClassroom,
    this.targetColor = AppColors.blue,
    this.targetVersion = 0,
  });

  @override
  State<ScheduleCalendar> createState() => _ScheduleCalendarState();
}

class _ScheduleCalendarState extends State<ScheduleCalendar> {
  final _dayScrollController = ScrollController();
  final Map<String, GlobalKey> _roomKeys = {};
  Timer? _highlightTimer;
  bool _highlightActive = false;
  static const _dayItemExtent = 100.0;
  int _selectedPage = 0;
  late String _selectedTime;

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
    final hh = '${now.hour.toString().padLeft(2, '0')}:00';
    _selectedTime = hours.contains(hh) ? hh : hours.first;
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

  String _roleLabel(String? role) {
    if (role == null) return 'عارض';
    return role == 'عارض' ? 'عارض' : 'مسمع';
  }

  /// Subtitle for a confirmed pair, e.g. "عارض: أحمد + مسمع: سارة".
  String _pairLabel(ScheduleModel s) =>
      'عارض: ${_nameOf(s.presenterUid)} + مسمع: ${_nameOf(s.testerUid)}';

  /// Subtitle for an available candidate, showing the creator's role when
  /// known so the acceptor knows which mode matches.
  String _candidateLabel(ScheduleModel s) {
    final name = _nameOf(s.userId);
    final role = s.role;
    return role == null ? name : '$name (${_roleLabel(role)})';
  }

  @override
  void dispose() {
    _highlightTimer?.cancel();
    _dayScrollController.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(ScheduleCalendar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selectedDate != widget.selectedDate ||
        oldWidget.weekStart != widget.weekStart) {
      setState(() => _selectedPage = widget.selectedDate.weekday - 1);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _scrollSelectedDayIntoView();
      });
    }
    if (oldWidget.targetVersion != widget.targetVersion &&
        widget.targetDate != null) {
      _applyTarget();
    }
  }

  void _applyTarget() {
    final t = widget.targetDate!;
    _selectedPage = t.weekday - 1;
    _selectedTime = widget.targetTime ?? _selectedTime;
    _highlightActive = true;
    _highlightTimer?.cancel();
    _highlightTimer = Timer(const Duration(seconds: 3), () {
      if (mounted) setState(() => _highlightActive = false);
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _scrollSelectedDayIntoView();
      final room = widget.targetClassroom;
      if (room != null) _scrollRoomIntoView(room);
    });
  }

  void _scrollRoomIntoView(String classroom) {
    final ctx = _roomKeys[classroom]?.currentContext;
    if (ctx == null) return;
    Scrollable.ensureVisible(
      ctx,
      duration: const Duration(milliseconds: 360),
      curve: Curves.easeOutCubic,
      alignment: 0.35,
    );
  }

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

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
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              _buildTimeSelectorButton(),
              const SizedBox(width: 8),
              _buildDatePickerBar(),
            ],
          ),
        ),
        const SizedBox(height: 12),
        _buildHeaderRow(),
        const SizedBox(height: 8),
        Expanded(child: _buildSelectedTimeView()),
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
        child: Stack(
          alignment: Alignment.center,
          children: [
            AnimatedSwitcher(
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
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(
                    monthsAr[sel.month - 1],
                    style: GoogleFonts.cairo(fontSize: 12, fontWeight: FontWeight.w800, color: AppColors.textPrimary, height: 1.1),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${sel.day}',
                    style: GoogleFonts.cairo(fontSize: 20, fontWeight: FontWeight.w800, color: AppColors.textPrimary, height: 1.1),
                  ),
                ],
              ),
            ),
            Align(
              alignment: Alignment.centerLeft,
              child: Padding(
                padding: const EdgeInsets.only(left: 2),
                child: const Icon(Icons.arrow_drop_down_rounded, size: 18, color: AppColors.textPrimary),
              ),
            ),
          ],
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

  // ── Time Selector + Selected-Time View ─────────────────────

  Widget _buildHeaderRow() {
    return Row(
      children: [
        const SizedBox(width: 16),
        Expanded(child: _buildDaySelector()),
        const SizedBox(width: 16),
      ],
    );
  }

  Widget _buildTimeSelectorButton() {
    return GestureDetector(
      onTap: _showTimePicker,
      child: Container(
        height: 38,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: AppUI.chip(color: AppColors.primary, radius: 12),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.schedule_rounded, size: 16, color: AppColors.textPrimary),
            const SizedBox(width: 6),
            Text(_rangeLabel(_selectedTime),
              style: GoogleFonts.cairo(fontSize: 13, fontWeight: FontWeight.w800, color: AppColors.textPrimary)),
            const Icon(Icons.arrow_drop_down_rounded, size: 20, color: AppColors.textPrimary),
          ],
        ),
      ),
    );
  }

  String _rangeLabel(String time) {
    final h = int.parse(time.split(':')[0]);
    final next = h == 23 ? 0 : h + 1;
    return '$next-$h';
  }

  void _showTimePicker() {
    showDialog<void>(
      context: context,
      builder: (ctx) => Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppUI.cardRadius),
          side: const BorderSide(color: AppColors.border, width: AppUI.borderWidth),
        ),
        backgroundColor: AppColors.surface,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: MediaQuery.of(ctx).size.height * 0.7),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('اختر الوقت',
                  style: GoogleFonts.cairo(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.textPrimary)),
                const SizedBox(height: 16),
                Flexible(
                  child: SingleChildScrollView(
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      alignment: WrapAlignment.center,
                      children: hours.map((h) => _buildTimeChip(ctx, h)).toList(),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTimeChip(BuildContext ctx, String h) {
    final isSelected = h == _selectedTime;
    return GestureDetector(
      onTap: () {
        Navigator.pop(ctx);
        setState(() => _selectedTime = h);
      },
      child: Container(
        width: 88,
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: AppUI.chip(
          color: isSelected ? AppColors.primary : AppColors.surface,
          radius: 10,
        ),
        child: Text(_rangeLabel(h),
          textAlign: TextAlign.center,
          style: GoogleFonts.cairo(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
      ),
    );
  }

  Widget _buildSelectedTimeView() {
    final date = widget.weekStart.add(Duration(days: _selectedPage));
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12),
      decoration: AppUI.card(radius: 14),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: ListView.builder(
          padding: const EdgeInsets.all(12),
          itemCount: widget.classrooms.length,
          itemBuilder: (context, i) =>
              _buildClassroomRow(date, widget.classrooms[i], i == widget.classrooms.length - 1),
        ),
      ),
    );
  }

  Widget _buildClassroomRow(DateTime date, String classroom, bool isLast) {
    return Padding(
      key: _roomKeys.putIfAbsent(classroom, () => GlobalKey()),
      padding: EdgeInsets.only(bottom: isLast ? 0 : 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SizedBox(
            width: 96,
            child: Center(
              child: Text(classroom,
                textAlign: TextAlign.center,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.cairo(
                  fontSize: 15, fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary, height: 1.4)),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _buildRoomTile(date, _selectedTime, classroom, showClassroom: false),
          ),
        ],
      ),
    );
  }

  // ── Room Tile ─────────────────────────────────────────────

  Widget _buildRoomTile(DateTime date, String time, String classroom, {bool showClassroom = true}) {
    final schedules = _schedulesFor(date, time, classroom);
    final uid = widget.currentUserId;
    final isPresenter = widget.mode == 'presenter';

    final isTarget = _highlightActive &&
        widget.targetClassroom == classroom &&
        widget.targetTime == time &&
        widget.targetDate != null &&
        _isSameDay(widget.targetDate!, date);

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
      if (full) {
        bgColor = AppColors.confirmedGreen;
        borderColor = AppColors.border;
        icon = Icons.lock_rounded;
        iconColor = AppColors.onSuccess;
        subtitleText = confirmedInBox.map(_pairLabel).join(' / ');
        subtitleColor = AppColors.onSuccess;
        footerText = 'محجوزة';
        interactive = false;
      } else if (myConfirmed.isNotEmpty) {
        final s = myConfirmed.first;
        bgColor = AppColors.primary;
        borderColor = AppColors.border;
        icon = Icons.person_rounded;
        iconColor = AppColors.onPrimary;
        subtitleText = _pairLabel(s);
        subtitleColor = AppColors.onPrimary;
        footerText = 'متاح';
        interactive = false;
      } else if (mySchedule.isNotEmpty) {
        final s = mySchedule.first;
        bgColor = AppColors.primary;
        borderColor = AppColors.border;
        icon = Icons.check_circle_rounded;
        iconColor = AppColors.onPrimary;
        subtitleText = s.role == null ? 'أنت حجزت هذا الوقت' : 'أنت حجزت هذا الوقت (${s.role})';
        subtitleColor = AppColors.onPrimary;
      } else if (otherSchedules.isNotEmpty) {
        if (!multi) {
          if (availableOthers.isNotEmpty) {
            final s = availableOthers.first;
            bgColor = AppColors.primary;
            borderColor = AppColors.border;
            icon = Icons.add_circle_outline_rounded;
            iconColor = AppColors.onPrimary;
            subtitleText = _candidateLabel(s);
            subtitleColor = AppColors.onPrimary;
            footerText = 'متاح';
          } else {
            final s = otherSchedules.first;
            bgColor = AppColors.primary;
            borderColor = AppColors.border;
            icon = Icons.lock_rounded;
            iconColor = AppColors.onPrimary;
            subtitleText = _candidateLabel(s);
            subtitleColor = AppColors.onPrimary;
            interactive = false;
          }
        } else {
          if (confirmedInBox.isNotEmpty) {
            subtitleText = confirmedInBox.map(_pairLabel).join(' / ');
            bgColor = AppColors.primary;
            borderColor = AppColors.border;
            icon = Icons.people_rounded;
            iconColor = AppColors.onPrimary;
            subtitleColor = AppColors.onPrimary;
            footerText = 'متاح';
          } else if (availableOthers.isNotEmpty) {
            final names = availableOthers.map(_candidateLabel).toList();
            subtitleText = names.length > 1 ? names.join(' • ') : names.first;
            bgColor = AppColors.background;
            borderColor = AppColors.border;
            icon = Icons.people_rounded;
            iconColor = AppColors.textSecondary;
            subtitleColor = AppColors.textSecondary;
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
      final myConfirmed = schedules.where((s) => s.bookedBy == uid).toList();
      final myAccepted = schedules
          .where((s) => s.userId == uid && s.bookedBy != null && s.bookedBy != uid)
          .toList();
      final myWaiting = schedules.where((s) =>
          s.userId == uid && s.bookedBy == null && s.status == ScheduleStatus.available).toList();
      final available = schedules.where((s) => s.status == ScheduleStatus.available && s.userId != uid).toList();
      final confirmedPairs = schedules.where((s) => s.bookedBy != null).toList();
      final cap = multi ? (widget.places[classroom] ?? 1) : 1;
      final full = confirmedPairs.isNotEmpty && confirmedPairs.length >= cap;

      String pairText(List<ScheduleModel> list) => list.map(_pairLabel).join(' / ');
      String waitingText(List<ScheduleModel> list) =>
          list.isEmpty ? '' : 'بالانتظار: ${list.map(_candidateLabel).join(' • ')}';

      if (myConfirmed.isNotEmpty || myAccepted.isNotEmpty) {
        final s = myConfirmed.isNotEmpty ? myConfirmed.first : myAccepted.first;
        final myRole = myConfirmed.isNotEmpty
            ? (s.bookedByRole ??
                (s.role != null ? (s.role == 'عارض' ? 'مسمع' : 'عارض') : null))
            : s.role;
        final accepted = myConfirmed.isNotEmpty || s.status == ScheduleStatus.confirmed;
        bgColor = accepted ? AppColors.confirmedGreen : AppColors.primary;
        borderColor = AppColors.border;
        icon = Icons.person_rounded;
        iconColor = accepted ? AppColors.onSuccess : AppColors.onPrimary;
        subtitleText = [
          'أنت حجزت${myRole == null ? '' : ' ($myRole)'}',
          pairText(confirmedPairs),
          waitingText(available),
        ].where((t) => t.isNotEmpty).join('\n');
        subtitleColor = accepted ? AppColors.onSuccess : AppColors.onPrimary;
        footerText = 'متاح';
        interactive = true;
      } else if (full) {
        bgColor = AppColors.confirmedGreen;
        borderColor = AppColors.border;
        icon = Icons.lock_rounded;
        iconColor = AppColors.onSuccess;
        subtitleText = [
          pairText(confirmedPairs),
          waitingText(available),
        ].where((t) => t.isNotEmpty).join('\n');
        subtitleColor = AppColors.onSuccess;
        footerText = 'محجوزة';
        interactive = true;
      } else if (myWaiting.isNotEmpty) {
        final s = myWaiting.first;
        bgColor = AppColors.primary;
        borderColor = AppColors.border;
        icon = Icons.check_circle_rounded;
        iconColor = AppColors.onPrimary;
        subtitleText = [
          'أنت حجزت${s.role == null ? '' : ' (${s.role})'}',
          pairText(confirmedPairs),
          waitingText(available),
        ].where((t) => t.isNotEmpty).join('\n');
        subtitleColor = AppColors.onPrimary;
        footerText = 'متاح';
      } else if (bookedByOther.isNotEmpty) {
        final text = [pairText(bookedByOther), waitingText(available)]
            .where((t) => t.isNotEmpty)
            .join('\n');
        bgColor = AppColors.primary;
        borderColor = AppColors.border;
        icon = Icons.people_rounded;
        iconColor = AppColors.onPrimary;
        subtitleText = text;
        subtitleColor = AppColors.onPrimary;
        footerText = 'متاح';
      } else if (available.isNotEmpty) {
        bgColor = AppColors.primary;
        borderColor = AppColors.border;
        icon = Icons.add_circle_outline_rounded;
        iconColor = AppColors.onPrimary;
        final names = available.map(_candidateLabel).toList();
        subtitleText = names.length > 1 ? names.join(' • ') : names.first;
        subtitleColor = AppColors.onPrimary;
        footerText = 'متاح';
      } else {
        bgColor = AppColors.background;
        borderColor = AppColors.border;
        icon = Icons.add_circle_outline_rounded;
        iconColor = AppColors.textSecondary;
        subtitleText = null;
        subtitleColor = AppColors.textDisabled;
        footerText = 'متاح';
        interactive = true;
      }
    }

    if (classroom == 'أونلاين') {
      final hasSign = schedules.isNotEmpty;
      final orange = hasSign;
      final mineConfirmed = schedules.any((s) =>
          s.bookedBy != null && (s.userId == uid || s.bookedBy == uid));
      bgColor = mineConfirmed
          ? AppColors.confirmedGreen
          : orange
              ? AppColors.primary
              : AppColors.background;
      borderColor = AppColors.border;
      icon = Icons.add_rounded;
      iconColor = mineConfirmed
          ? AppColors.onSuccess
          : orange
              ? AppColors.onPrimary
              : AppColors.textSecondary;
      subtitleColor = mineConfirmed
          ? AppColors.onSuccess
          : orange
              ? AppColors.onPrimary
              : AppColors.textSecondary;
      footerText = 'متاح';
      interactive = true;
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
          border: Border.all(
            color: isTarget ? widget.targetColor : showBorder,
            width: isTarget ? 3.0 : AppUI.borderWidth,
          ),
          boxShadow: isTarget
              ? [AppUI.hardShadow(color: widget.targetColor.withValues(alpha: 0.33), offset: const Offset(0, 3))]
              : [AppUI.hardShadow(offset: const Offset(0, 3))],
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
                      ? _buildCompactTileContent(icon, iconColor, classroom, contentColor, subtitleText, subtitleColor, showClassroom)
                      : _buildWideTileContent(icon, iconColor, classroom, contentColor, subtitleText, subtitleColor, showClassroom),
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
                                    ? 'محجوزة'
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

  Widget _buildWideTileContent(IconData icon, Color iconColor, String classroom, Color contentColor, String? subtitleText, Color? subtitleColor, bool showClassroom) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (showClassroom)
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
          )
        else
          Row(
            children: [
              Icon(icon, size: 20, color: iconColor),
              const SizedBox(width: 8),
              Text(_selectedTime, style: GoogleFonts.cairo(
                fontSize: 15, fontWeight: FontWeight.w800,
                color: contentColor,
                height: 1.3,
              )),
            ],
          ),
        if (subtitleText != null) ...[
          const SizedBox(height: 8),
          Text(subtitleText, style: GoogleFonts.cairo(
            fontSize: 13, fontWeight: FontWeight.w600,
            color: subtitleColor ?? AppColors.textSecondary,
            height: 1.4,
          ), maxLines: 20, overflow: TextOverflow.ellipsis),
        ],
      ],
    );
  }

  Widget _buildCompactTileContent(IconData icon, Color iconColor, String classroom, Color contentColor, String? subtitleText, Color? subtitleColor, bool showClassroom) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 18, color: iconColor),
        const SizedBox(height: 6),
        if (showClassroom)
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
          ), textAlign: TextAlign.center, maxLines: 20, overflow: TextOverflow.ellipsis),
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
