import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/schedule_model.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  CollectionReference get _schedules => _db.collection('schedules');
  CollectionReference get _bookings => _db.collection('bookings');

  // ── Schedules ──────────────────────────────────────────────────

  Stream<List<ScheduleModel>> listenToSchedules(DateTime weekStart) {
    final weekEnd = weekStart.add(const Duration(days: 7));
    return _schedules
        .where('date', isGreaterThanOrEqualTo: Timestamp.fromDate(weekStart))
        .where('date', isLessThan: Timestamp.fromDate(weekEnd))
        .snapshots()
        .map((snap) =>
            snap.docs.map((d) => ScheduleModel.fromFirestore(d)).toList());
  }

  Future<void> addSchedule(ScheduleModel schedule) async {
    await _schedules.add(schedule.toMap());
  }

  Future<void> updateScheduleStatus(
      String scheduleId, ScheduleStatus status) async {
    await _schedules.doc(scheduleId).update({'status': status.index});
  }

  Future<void> cancelSchedule(String scheduleId) async {
    await _schedules.doc(scheduleId).delete();
  }

  // ── Booking ────────────────────────────────────────────────────

  Future<void> requestBooking(String scheduleId, String testerId) async {
    await _schedules.doc(scheduleId).update({
      'status': ScheduleStatus.confirmed.index,
      'bookedBy': testerId,
    });
    await _bookings.add({
      'scheduleId': scheduleId,
      'testerId': testerId,
      'status': 1,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> cancelBooking(String scheduleId) async {
    await _schedules.doc(scheduleId).update({
      'status': ScheduleStatus.available.index,
      'bookedBy': null,
    });
    final snap = await _bookings
        .where('scheduleId', isEqualTo: scheduleId)
        .where('status', isEqualTo: 0)
        .get();
    for (final doc in snap.docs) {
      await doc.reference.update({'status': 2});
    }
  }

  // ── Blocking ─────────────────────────────────────────────────

  Future<void> blockSlot({
    required DateTime date,
    required String startTime,
    required String endTime,
    required String classroom,
    required String adminId,
    String? reason,
  }) async {
    final existing = await _schedules
        .where('date', isGreaterThanOrEqualTo: Timestamp.fromDate(DateTime(date.year, date.month, date.day)))
        .where('date', isLessThan: Timestamp.fromDate(DateTime(date.year, date.month, date.day + 1)))
        .where('startTime', isEqualTo: startTime)
        .where('classroom', isEqualTo: classroom)
        .get();

    for (final doc in existing.docs) {
      await doc.reference.delete();
    }

    await _schedules.add(ScheduleModel(
      id: '',
      userId: adminId,
      date: date,
      startTime: startTime,
      endTime: endTime,
      classroom: classroom,
      status: ScheduleStatus.blocked,
      blockReason: reason,
      createdAt: DateTime.now(),
    ).toMap());
  }

  Future<void> unblockSlot(DateTime date, String startTime, String classroom) async {
    final snap = await _schedules
        .where('date', isGreaterThanOrEqualTo: Timestamp.fromDate(DateTime(date.year, date.month, date.day)))
        .where('date', isLessThan: Timestamp.fromDate(DateTime(date.year, date.month, date.day + 1)))
        .where('startTime', isEqualTo: startTime)
        .where('classroom', isEqualTo: classroom)
        .where('status', isEqualTo: ScheduleStatus.blocked.index)
        .get();
    for (final doc in snap.docs) {
      await doc.reference.delete();
    }
  }

  Future<bool> isSlotBlocked(DateTime date, String startTime, String classroom) async {
    final snap = await _schedules
        .where('date', isGreaterThanOrEqualTo: Timestamp.fromDate(DateTime(date.year, date.month, date.day)))
        .where('date', isLessThan: Timestamp.fromDate(DateTime(date.year, date.month, date.day + 1)))
        .where('startTime', isEqualTo: startTime)
        .where('classroom', isEqualTo: classroom)
        .where('status', isEqualTo: ScheduleStatus.blocked.index)
        .limit(1)
        .get();
    return snap.docs.isNotEmpty;
  }

  // ── Ranking ────────────────────────────────────────────────────

  Map<String, int> _buildPresenterMap(QuerySnapshot snap) {
    final map = <String, int>{};
    for (final doc in snap.docs) {
      final data = doc.data() as Map<String, dynamic>;
      final status = data['status'] as int;
      if (status == ScheduleStatus.blocked.index) continue;
      final uid = data['userId'] as String;
      final hours = _calcHours(data['startTime'] as String, data['endTime'] as String);
      map[uid] = (map[uid] ?? 0) + hours;
    }
    return map;
  }

  Map<String, int> _buildTesterMap(QuerySnapshot snap) {
    final map = <String, int>{};
    for (final doc in snap.docs) {
      final data = doc.data() as Map<String, dynamic>;
      final status = data['status'] as int;
      if (status == ScheduleStatus.blocked.index) continue;
      final uid = data['bookedBy'] as String?;
      if (uid != null) {
        final hours = _calcHours(data['startTime'] as String, data['endTime'] as String);
        map[uid] = (map[uid] ?? 0) + hours;
      }
    }
    return map;
  }

  Stream<Map<String, int>> getPresenterRanking({String? competitionId}) {
    Query query = _schedules.where('status', isEqualTo: ScheduleStatus.confirmed.index);
    if (competitionId != null) {
      query = query.where('competitionId', isEqualTo: competitionId);
    }
    return query.snapshots().map(_buildPresenterMap);
  }

  Stream<Map<String, int>> getTesterRanking({String? competitionId}) {
    Query query = _schedules.where('status', isEqualTo: ScheduleStatus.confirmed.index);
    if (competitionId != null) {
      query = query.where('competitionId', isEqualTo: competitionId);
    }
    return query.snapshots().map(_buildTesterMap);
  }

  Future<Map<String, int>> getPresenterRankingOnce({String? competitionId}) async {
    Query query = _schedules.where('status', isEqualTo: ScheduleStatus.confirmed.index);
    if (competitionId != null) {
      query = query.where('competitionId', isEqualTo: competitionId);
    }
    final snap = await query.get();
    return _buildPresenterMap(snap);
  }

  Future<Map<String, int>> getTesterRankingOnce({String? competitionId}) async {
    Query query = _schedules.where('status', isEqualTo: ScheduleStatus.confirmed.index);
    if (competitionId != null) {
      query = query.where('competitionId', isEqualTo: competitionId);
    }
    final snap = await query.get();
    return _buildTesterMap(snap);
  }

  int _calcHours(String start, String end) {
    final parts1 = start.split(':');
    final parts2 = end.split(':');
    if (parts1.length != 2 || parts2.length != 2) return 1;
    final h1 = int.tryParse(parts1[0]) ?? 0;
    final m1 = int.tryParse(parts1[1]) ?? 0;
    final h2 = int.tryParse(parts2[0]) ?? 0;
    final m2 = int.tryParse(parts2[1]) ?? 0;
    final totalMinutes = (h2 * 60 + m2) - (h1 * 60 + m1);
    return totalMinutes ~/ 60;
  }

  Future<Map<String, String>> getUserNames(List<String> uids) async {
    final names = <String, String>{};
    for (final uid in uids) {
      try {
        final doc = await _db.collection('users').doc(uid).get();
        if (doc.exists) {
          final data = doc.data() as Map<String, dynamic>;
          var name = data['name'] as String?;
          if (name == null || name == 'مستخدم') {
            name = (data['email'] as String?)?.split('@').first ?? uid;
          }
          names[uid] = name;
        } else {
          names[uid] = uid;
        }
      } catch (_) {
        names[uid] = uid;
      }
    }
    return names;
  }
}
