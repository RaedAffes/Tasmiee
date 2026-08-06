import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../models/schedule_model.dart';
import 'firestore_service.dart';

const List<String> _monthsAr = [
  'جانفي', 'فيفري', 'مارس', 'أفريل', 'ماي', 'جوان',
  'جويلية', 'أوت', 'سبتمبر', 'أكتوبر', 'نوفمبر', 'ديسمبر',
];

/// Delivers local notifications for the تسميع flow:
///
/// 1. When a partner accepts a slot the creator posted, the creator gets a
///    notification: "«partner» قبل التسميع معك" plus the meeting details.
/// 2. For every accepted meeting, both members get one reminder two hours
///    before the first meeting.
///    Many meetings with the same person on the same day collapse into a
///    single notification per reminder; a meeting with a different person
///    always produces its own.
///
/// Reminders are scheduled with the OS alarm manager so they fire even when
/// the app is closed. Acceptance notices need the app running so the Firestore
/// stream can detect the new confirmation.
class NotificationService {
  NotificationService._();
  static final NotificationService instance = NotificationService._();

  static const String _channelId = 'tasmiee_channel';

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  final FirestoreService _store = FirestoreService();
  StreamSubscription<QuerySnapshot>? _schedulesSub;
  String? _uid;

  /// Channel reused by every notification.
  static const AndroidNotificationDetails _androidDetails =
      AndroidNotificationDetails(
    _channelId,
    'تسميع',
    channelDescription: 'إشعارات قبول المواعيد والتذكيرات',
    importance: Importance.high,
    priority: Priority.high,
  );

  Future<void> init() async {
    tzdata.initializeTimeZones();
    try {
      final info = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(info.identifier));
    } catch (_) {
      tz.setLocalLocation(tz.getLocation('Africa/Tunis'));
    }

    const settings = InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
    );
    await _plugin.initialize(settings: settings);

    final android = _plugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
    await android?.createNotificationChannel(
      const AndroidNotificationChannel(
        _channelId,
        'تسميع',
        description: 'إشعارات قبول المواعيد والتذكيرات',
        importance: Importance.high,
      ),
    );
    await android?.requestNotificationsPermission();
  }

  void startForUser(String uid) {
    if (_uid == uid) return;
    _uid = uid;
    _schedulesSub?.cancel();
    final from = DateTime.now().subtract(const Duration(days: 1));
    _schedulesSub = FirebaseFirestore.instance
        .collection('schedules')
        .where('status', isEqualTo: ScheduleStatus.confirmed.index)
        .where('date', isGreaterThanOrEqualTo: Timestamp.fromDate(from))
        .snapshots()
        .listen(
          _onSchedules,
          onError: (Object e) =>
              debugPrint('[notif] stream error: $e'),
        );
  }

  void stop() {
    _uid = null;
    _schedulesSub?.cancel();
    _schedulesSub = null;
  }

  Future<void> _onSchedules(QuerySnapshot snap) async {
    final uid = _uid;
    if (uid == null) return;
    final docs =
        snap.docs.map((d) => ScheduleModel.fromFirestore(d)).toList();
    await _handleNewAcceptances(docs, uid);
    await _handleDayReminders(docs, uid);
  }

  // ── Acceptance notification ────────────────────────────────────

  Future<void> _handleNewAcceptances(
    List<ScheduleModel> docs,
    String uid,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    final seen =
        (prefs.getStringList('notif_seen_accepts') ?? []).toSet();
    var changed = false;

    for (final s in docs) {
      if (s.userId != uid || s.bookedBy == null || s.bookedBy!.isEmpty) {
        continue;
      }
      if (seen.contains(s.id)) continue;
      seen.add(s.id);
      changed = true;

      final names = await _store.getUserNames([s.bookedBy!]);
      final partner = names[s.bookedBy!] ?? s.bookedBy!;
      debugPrint('[notif] new acceptance: ${s.id} from $partner');
      await _show(
        id: s.id.hashCode & 0x7fffffff,
        title: '\u200F$partner قبل التسميع معك',
        body: _meetingDetails(s),
      );    }

    if (changed) {
      final currentIds = docs.map((d) => d.id).toSet();
      seen.retainAll(currentIds);
      await prefs.setStringList('notif_seen_accepts', seen.toList());
    }
  }

  // ── Day-of-meeting reminders ───────────────────────────────────

  Future<void> _handleDayReminders(
    List<ScheduleModel> docs,
    String uid,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    final scheduled =
        (prefs.getStringList('notif_reminder_keys') ?? []).toSet();
    var added = false;

    final groups = <String, List<ScheduleModel>>{};
    for (final s in docs) {
      if (s.status != ScheduleStatus.confirmed) continue;
      final partner = s.userId == uid ? s.bookedBy : (s.bookedBy == uid ? s.userId : null);
      if (partner == null || partner.isEmpty) continue;
      final day = DateTime(s.date.year, s.date.month, s.date.day);
      final key = '${day.millisecondsSinceEpoch}_$partner';
      groups.putIfAbsent(key, () => []).add(s);
    }

    for (final entry in groups.entries) {
      final meetings = entry.value..sort((a, b) => a.startTime.compareTo(b.startTime));
      final partner = entry.key.split('_').last;
      final names = await _store.getUserNames([partner]);
      final partnerName = names[partner] ?? partner;

      final first = meetings.first;
      final timeParts = first.startTime.split(':');
      final hour = int.tryParse(timeParts[0]) ?? 0;
      final minute = timeParts.length > 1 ? (int.tryParse(timeParts[1]) ?? 0) : 0;
      final baseWhen = tz.TZDateTime(
        tz.local,
        first.date.year,
        first.date.month,
        first.date.day,
        hour,
        minute,
      );
      final now = tz.TZDateTime.now(tz.local);

      final lines = meetings
          .map((s) => '${s.startTime} - ${s.endTime} (${s.classroom})')
          .join('\n');
      final body = '$partnerName\n${_formatDate(first.date)}\n$lines';

      final key2h = '${entry.key}_2h';
      if (!scheduled.contains(key2h)) {
        var when2 = baseWhen.subtract(const Duration(hours: 2));
        if (!when2.isAfter(now)) {
          when2 = now.add(const Duration(minutes: 1));
        }
        debugPrint('[notif] scheduling reminder $key2h at $when2');
        await _scheduleReminder(
          id: key2h.hashCode & 0x7fffffff,
          title: 'تذكير',
          body: body,
          when: when2,
        );
        scheduled.add(key2h);
        added = true;
      }
    }

    if (added || scheduled.isNotEmpty) {
      final cutoff = DateTime.now()
          .subtract(const Duration(days: 1))
          .millisecondsSinceEpoch;
      scheduled.removeWhere((key) {
        final millis = int.tryParse(key.split('_').first);
        return millis != null && millis < cutoff;
      });
      await prefs.setStringList('notif_reminder_keys', scheduled.toList());
    }
  }

  // ── Helpers ────────────────────────────────────────────────────

  Future<void> _show({
    required int id,
    required String title,
    required String body,
  }) async {
    try {
      await _plugin.show(
        id: id,
        title: title,
        body: body,
        notificationDetails: const NotificationDetails(android: _androidDetails),
      );
    } catch (e) {
      debugPrint('[notif] show failed: $e');
    }
  }

  Future<void> _scheduleReminder({
    required int id,
    required String title,
    required String body,
    required tz.TZDateTime when,
  }) async {
    try {
      await _plugin.zonedSchedule(
        id: id,
        title: title,
        body: body,
        scheduledDate: when,
        notificationDetails: const NotificationDetails(android: _androidDetails),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      );
    } catch (e) {
      debugPrint('[notif] schedule failed: $e');
    }
  }

  String _formatDate(DateTime d) =>
      '${d.day} ${_monthsAr[d.month - 1]} ${d.year}';

  String _meetingDetails(ScheduleModel s) {
    return '${_formatDate(s.date)} — ${s.startTime} إلى ${s.endTime} (${s.classroom})';
  }
}
