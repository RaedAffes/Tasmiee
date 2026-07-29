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
      'status': ScheduleStatus.booked.index,
      'bookedBy': testerId,
    });
    await _bookings.add({
      'scheduleId': scheduleId,
      'testerId': testerId,
      'status': 0, // 0 = pending
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> confirmBooking(String scheduleId) async {
    await _schedules.doc(scheduleId).update({
      'status': ScheduleStatus.confirmed.index,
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
      await doc.reference.update({'status': 2}); // 2 = cancelled
    }
  }

  // ── Ranking ────────────────────────────────────────────────────

  Stream<Map<String, int>> getPresenterRanking() {
    return _schedules
        .where('status', isEqualTo: ScheduleStatus.confirmed.index)
        .snapshots()
        .map((snap) {
      final map = <String, int>{};
      for (final doc in snap.docs) {
        final data = doc.data() as Map<String, dynamic>;
        final uid = data['userId'] as String;
        map[uid] = (map[uid] ?? 0) + 1;
      }
      return map;
    });
  }

  Stream<Map<String, int>> getTesterRanking() {
    return _schedules
        .where('status', isEqualTo: ScheduleStatus.confirmed.index)
        .snapshots()
        .map((snap) {
      final map = <String, int>{};
      for (final doc in snap.docs) {
        final data = doc.data() as Map<String, dynamic>;
        final uid = data['bookedBy'] as String?;
        if (uid != null) {
          map[uid] = (map[uid] ?? 0) + 1;
        }
      }
      return map;
    });
  }

  Future<String?> getUserDisplayName(String uid) async {
    try {
      final doc = await _db.collection('users').doc(uid).get();
      if (doc.exists) {
        return doc.data()?['name'] as String?;
      }
    } catch (_) {}
    return uid;
  }
}
