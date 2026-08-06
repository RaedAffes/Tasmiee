import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/schedule_model.dart';
import '../theme/app_colors.dart';
import '../theme/app_ui.dart';
import 'paper_calendar.dart';

/// The three groups shown by the "جميع المواعيد المحجوزة" overview.
enum BookingCategory { presentersWaiting, testersWaiting, confirmed }

const List<String> _dayNames = [
  'الاثنين', 'الثلاثاء', 'الأربعاء', 'الخميس', 'الجمعة', 'السبت', 'الأحد',
];

String _dayLabel(DateTime d) =>
    '${_dayNames[d.weekday - 1]} ${d.day} ${monthsAr[d.month - 1]}';

DateTime _asDay(DateTime d) => DateTime(d.year, d.month, d.day);

DateTime _slotTime(ScheduleModel s, String time) {
  final p = time.split(':');
  return DateTime(
    s.date.year,
    s.date.month,
    s.date.day,
    int.tryParse(p[0]) ?? 0,
    int.tryParse(p[1]) ?? 0,
  );
}

DateTime _slotEndDateTime(ScheduleModel s) => _slotTime(s, s.endTime);

bool _inCompetition(ScheduleModel s, DateTime? start, DateTime? end) {
  if (start != null && _asDay(s.date).isBefore(_asDay(start))) return false;
  if (end != null && _asDay(s.date).isAfter(_asDay(end))) return false;
  return true;
}

/// Picks the slots that belong to a category, restricted to the competition
/// interval and to times that are still ahead (never yesterday or earlier).
/// Includes the current user's own slots so their bookings show up in the
/// labels too.
List<ScheduleModel> filterCategory(
  List<ScheduleModel> all,
  BookingCategory category, {
  required String currentUid,
  DateTime? compStart,
  DateTime? compEnd,
  DateTime? now,
}) {
  final nowValue = now ?? DateTime.now();
  final result = all.where((s) {
    if (!_inCompetition(s, compStart, compEnd)) return false;
    if (!_slotEndDateTime(s).isAfter(nowValue)) return false;
    switch (category) {
      case BookingCategory.presentersWaiting:
        return s.status == ScheduleStatus.available &&
            (s.role == null || s.role == 'عارض');
      case BookingCategory.testersWaiting:
        return s.status == ScheduleStatus.available &&
            s.role == 'مسمع';
      case BookingCategory.confirmed:
        return s.status == ScheduleStatus.confirmed;
    }
  }).toList();
  result.sort((a, b) {
    final c = a.date.compareTo(b.date);
    return c != 0 ? c : a.startTime.compareTo(b.startTime);
  });
  return result;
}

/// The umbrella sheet that lets the user pick one of the three groups:
/// العارضون / المسمعون / المواعيد المتفق عليها.
class BookedSlotsSheet {
  static void showAll(
    BuildContext context, {
    required int presentersCount,
    required int testersCount,
    required int confirmedCount,
    required VoidCallback onPresenters,
    required VoidCallback onTesters,
    required VoidCallback onConfirmed,
  }) {
    showDialog<void>(
      context: context,
      builder: (ctx) => _SheetFrame(
        title: 'جميع المواعيد المحجوزة',
        icon: Icons.event_available_rounded,
        children: [
          _CategoryTile(
            icon: Icons.school_rounded,
            color: AppColors.primary,
            foreground: AppColors.textPrimary,
            label: 'العارضون',
            subtitle: 'عرضوا مواعيدهم بانتظار القبول',
            count: presentersCount,
            onTap: () {
              Navigator.pop(ctx);
              WidgetsBinding.instance.addPostFrameCallback((_) => onPresenters());
            },
          ),
          _CategoryTile(
            icon: Icons.headphones_rounded,
            color: AppColors.blue,
            foreground: Colors.white,
            label: 'المسمعون',
            subtitle: 'عرضوا مواعيدهم بانتظار القبول',
            count: testersCount,
            onTap: () {
              Navigator.pop(ctx);
              WidgetsBinding.instance.addPostFrameCallback((_) => onTesters());
            },
          ),
          _CategoryTile(
            icon: Icons.handshake_rounded,
            color: AppColors.confirmedGreen,
            foreground: AppColors.onSuccess,
            label: 'المواعيد المتفق عليها',
            subtitle: 'مواعيد تم تأكيدها بالكامل',
            count: confirmedCount,
            onTap: () {
              Navigator.pop(ctx);
              WidgetsBinding.instance.addPostFrameCallback((_) => onConfirmed());
            },
          ),
        ],
      ),
    );
  }

  /// Shows every slot inside a category with full details. Tapping a slot
  /// hands it back so the caller can jump straight to its place in the
  /// calendar.
  static void showCategory(
    BuildContext context, {
    required String title,
    required IconData icon,
    required List<ScheduleModel> slots,
    required Map<String, String> userNames,
    required void Function(ScheduleModel) onSlotTap,
  }) {
    showDialog<void>(
      context: context,
      builder: (ctx) => _SheetFrame(
        title: title,
        icon: icon,
        trailing: Text(
          '${slots.length}',
          style: GoogleFonts.cairo(
            fontSize: 15,
            fontWeight: FontWeight.w900,
            color: AppColors.textPrimary,
          ),
        ),
        children: [
          if (slots.isEmpty)
            const _EmptyState()
          else
            ...slots.map(
              (s) => _SlotTile(
                slot: s,
                userNames: userNames,
                onTap: () {
                  Navigator.pop(ctx);
                  WidgetsBinding.instance.addPostFrameCallback((_) => onSlotTap(s));
                },
              ),
            ),
        ],
      ),
    );
  }
}

// ── Sheet frame ──────────────────────────────────────────────────

class _SheetFrame extends StatelessWidget {
  final String title;
  final IconData icon;
  final Widget? trailing;
  final List<Widget> children;

  const _SheetFrame({
    required this.title,
    required this.icon,
    this.trailing,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppUI.cardRadius),
        side: const BorderSide(color: AppColors.border, width: AppUI.borderWidth),
      ),
      backgroundColor: AppColors.surface,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.75,
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(7),
                    decoration: AppUI.chip(color: AppColors.primary, radius: 8),
                    child: Icon(icon, size: 18, color: AppColors.textPrimary),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      title,
                      style: GoogleFonts.cairo(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                  ?trailing,
                ],
              ),
              const SizedBox(height: 14),
              const Divider(height: 2, thickness: 2, color: AppColors.border),
              const SizedBox(height: 14),
              Flexible(
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: children,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Category tile ────────────────────────────────────────────────

class _CategoryTile extends StatelessWidget {
  final IconData icon;
  final Color color;
  final Color foreground;
  final String label;
  final String subtitle;
  final int count;
  final VoidCallback onTap;

  const _CategoryTile({
    required this.icon,
    required this.color,
    required this.foreground,
    required this.label,
    required this.subtitle,
    required this.count,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: AppUI.button(color: color, radius: 12),
        child: Row(
          children: [
            Icon(icon, size: 22, color: foreground),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: GoogleFonts.cairo(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: foreground,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: GoogleFonts.cairo(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: foreground.withValues(alpha: 0.75),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: AppUI.chip(color: AppColors.surface, radius: 8),
              child: Text(
                '$count',
                style: GoogleFonts.cairo(
                  fontSize: 14,
                  fontWeight: FontWeight.w900,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            const SizedBox(width: 6),
            Icon(Icons.chevron_right_rounded, size: 20, color: foreground),
          ],
        ),
      ),
    );
  }
}

// ── Slot tile ────────────────────────────────────────────────────

class _SlotTile extends StatelessWidget {
  final ScheduleModel slot;
  final Map<String, String> userNames;
  final VoidCallback onTap;

  const _SlotTile({
    required this.slot,
    required this.userNames,
    required this.onTap,
  });

  String _nameOf(String? uid) {
    if (uid == null) return '…';
    return userNames[uid] ?? '…';
  }

  @override
  Widget build(BuildContext context) {
    final confirmed = slot.status == ScheduleStatus.confirmed;
    final title = confirmed
        ? 'عارض: ${_nameOf(slot.presenterUid)} + مسمع: ${_nameOf(slot.testerUid)}'
        : '${_nameOf(slot.userId)} (${slot.role == 'مسمع' ? 'مسمع' : 'عارض'})';
    final statusText = confirmed ? 'متفق عليه' : 'بانتظار القبول';
    final statusColor = confirmed ? AppColors.confirmedGreen : AppColors.pendingOrange;
    final bg = AppColors.primaryUltraLight;
    final info =
        '${_dayLabel(slot.date)} • ${slot.startTime} - ${slot.endTime} • ${slot.classroom}';

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(12),
        decoration: AppUI.chip(color: bg, radius: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  confirmed ? Icons.handshake_rounded : Icons.person_rounded,
                  size: 18,
                  color: statusColor,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    title,
                    style: GoogleFonts.cairo(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: AppUI.chip(color: statusColor, radius: 8),
                  child: Text(
                    statusText,
                    style: GoogleFonts.cairo(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: AppColors.onSuccess,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.schedule_rounded, size: 14, color: AppColors.textSecondary),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    info,
                    style: GoogleFonts.cairo(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textSecondary,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const Icon(Icons.chevron_right_rounded, size: 18, color: AppColors.textSecondary),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ── Empty state ──────────────────────────────────────────────────

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.inbox_rounded, size: 44, color: AppColors.textDisabled),
          const SizedBox(height: 12),
          Text(
            'لا توجد مواعيد حالياً',
            style: GoogleFonts.cairo(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
