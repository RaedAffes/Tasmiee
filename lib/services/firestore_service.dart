import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import '../models/schedule_model.dart';
import '../models/classroom_model.dart';

final Map<String, String> _userNamesCache = {};

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  CollectionReference get schedules => _db.collection('schedules');
  CollectionReference get _bookings => _db.collection('bookings');

  // ── Schedules ──────────────────────────────────────────────────

  Stream<List<ScheduleModel>> listenToSchedules(DateTime weekStart) {
    final weekEnd = weekStart.add(const Duration(days: 7));
    return schedules
        .where('date', isGreaterThanOrEqualTo: Timestamp.fromDate(weekStart))
        .where('date', isLessThan: Timestamp.fromDate(weekEnd))
        .snapshots()
        .map((snap) =>
            snap.docs.map((d) => ScheduleModel.fromFirestore(d)).toList());
  }

  Future<List<ScheduleModel>> getSchedulesOnce(DateTime weekStart) async {
    final weekEnd = weekStart.add(const Duration(days: 7));
    final snap = await schedules
        .where('date', isGreaterThanOrEqualTo: Timestamp.fromDate(weekStart))
        .where('date', isLessThan: Timestamp.fromDate(weekEnd))
        .get();
    return snap.docs.map((d) => ScheduleModel.fromFirestore(d)).toList();
  }

  /// Live schedules within a date range `[from, to)`. Used by the تسميع
  /// page's "جميع المواعيد المحجوزة" overview so it covers every day of the
  /// competition, not just the currently displayed week.
  Stream<List<ScheduleModel>> listenSchedulesInRange(DateTime from, DateTime to) {
    return schedules
        .where('date', isGreaterThanOrEqualTo: Timestamp.fromDate(from))
        .where('date', isLessThan: Timestamp.fromDate(to))
        .snapshots()
        .map((snap) =>
            snap.docs.map((d) => ScheduleModel.fromFirestore(d)).toList());
  }

  /// Live confirmed meetings within a rolling window (last 30 days → next 14).
  /// Used for pending عارض evaluations so the banner works no matter which
  /// week is currently displayed in the calendar.
  Stream<List<ScheduleModel>> listenConfirmedInWindow() {
    final now = DateTime.now();
    final from = DateTime(now.year, now.month, now.day - 30);
    final to = now.add(const Duration(days: 14));
    return schedules
        .where('status', isEqualTo: ScheduleStatus.confirmed.index)
        .where('date', isGreaterThanOrEqualTo: Timestamp.fromDate(from))
        .where('date', isLessThan: Timestamp.fromDate(to))
        .snapshots()
        .map((snap) =>
            snap.docs.map((d) => ScheduleModel.fromFirestore(d)).toList());
  }

  Future<void> addSchedule(ScheduleModel schedule) async {
    await schedules.add(schedule.toMap());
  }

  Future<void> updateScheduleStatus(
      String scheduleId, ScheduleStatus status) async {
    await schedules.doc(scheduleId).update({'status': status.index});
  }

  Future<void> cancelSchedule(String scheduleId) async {
    await schedules.doc(scheduleId).delete();
  }

  // ── Booking ────────────────────────────────────────────────────

  /// Books a schedule for a tester. Refuses to overwrite an existing booking
  /// and returns `false` when the slot is no longer available, so a stale
  /// picker selection can never silently steal another tester's session.
  ///
  /// When the slot creator chose a role (`role`) and the acceptor declares
  /// `bookedByRole`, the booking is rejected if both are the same: a meeting
  /// must pair عارض with مسمع. Legacy slots without a role are flexible.
  ///
  /// Uses an optimistic read-then-write (no transaction) so bookings also work
  /// offline: the write is queued on the device and synced when back online.
  Future<bool> requestBooking(String scheduleId, String testerId,
      {String? competitionId, String? bookedByRole}) async {
    final ref = schedules.doc(scheduleId);
    try {
      final snap = await ref.get();
      if (!snap.exists) return false;
      final data = snap.data() as Map<String, dynamic>;
      final status = ScheduleStatus.values[data['status'] as int? ?? 0];
      final bookedBy = data['bookedBy'] as String?;
      if (status != ScheduleStatus.available || bookedBy != null) return false;
      final creatorRole = data['role'] as String?;
      if (creatorRole != null &&
          bookedByRole != null &&
          creatorRole == bookedByRole) {
        return false;
      }
      await ref.update({
        'status': ScheduleStatus.confirmed.index,
        'bookedBy': testerId,
        'bookedByRole': bookedByRole,
        'competitionId': ?competitionId,
      });
      await _bookings.add({
        'scheduleId': scheduleId,
        'testerId': testerId,
        'status': 1,
        'createdAt': FieldValue.serverTimestamp(),
      });
      debugPrint('[picker] requestBooking id=$scheduleId tester=$testerId comp=$competitionId -> true');
      return true;
    } catch (e) {
      debugPrint('[picker] requestBooking FAILED id=$scheduleId err=$e');
      return false;
    }
  }

  Future<bool> cancelBooking(String scheduleId, {String? cancellerUid}) async {
    final ref = schedules.doc(scheduleId);
    try {
      final snap = await ref.get();
      if (!snap.exists) return false;
      final data = snap.data() as Map<String, dynamic>;
      final status = ScheduleStatus.values[data['status'] as int? ?? 0];
      if (status != ScheduleStatus.confirmed) return false;
      final creatorUid = data['userId'] as String? ?? '';
      final bookedBy = data['bookedBy'] as String?;
      final bookedByRole = data['bookedByRole'] as String?;

      if (cancellerUid != null &&
          creatorUid == cancellerUid &&
          bookedBy != null &&
          bookedByRole != null) {
        // The slot owner leaves: delete their own slot and keep the partner
        // in the box as an available slot posted with their own role, so the
        // مسمع/عارض who stayed keeps their place.
        await ref.delete();
        await schedules.add({
          'userId': bookedBy,
          'date': data['date'],
          'startTime': data['startTime'],
          'endTime': data['endTime'],
          'classroom': data['classroom'],
          'status': ScheduleStatus.available.index,
          'competitionId': data['competitionId'],
          'successfulParties': 0,
          'role': bookedByRole,
          'createdAt': FieldValue.serverTimestamp(),
        });
      } else {
        // The acceptor leaves: free the slot for another partner while the
        // slot owner's booking stays untouched.
        await ref.update({
          'status': ScheduleStatus.available.index,
          'bookedBy': null,
          'bookedByRole': null,
        });
      }
    } catch (_) {
      return false;
    }
    try {
      final snap = await _bookings
          .where('scheduleId', isEqualTo: scheduleId)
          .where('status', isEqualTo: 0)
          .get();
      for (final doc in snap.docs) {
        await doc.reference.update({'status': 2});
      }
    } catch (_) {}
    return true;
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
    final startOfDay = DateTime(date.year, date.month, date.day);
    final endOfDay = startOfDay.add(const Duration(days: 1));
    try {
      final snap = await schedules
          .where('date', isGreaterThanOrEqualTo: Timestamp.fromDate(startOfDay))
          .where('date', isLessThan: Timestamp.fromDate(endOfDay))
          .get();

      for (final doc in snap.docs) {
        final data = doc.data() as Map<String, dynamic>;
        if (data['startTime'] == startTime && data['classroom'] == classroom) {
          await doc.reference.delete();
        }
      }
    } catch (_) {
      // offline: cannot scan existing slots; the block itself is still queued.
    }

    await schedules.add(ScheduleModel(
      id: '',
      userId: adminId,
      date: startOfDay,
      startTime: startTime,
      endTime: endTime,
      classroom: classroom,
      status: ScheduleStatus.blocked,
      blockReason: reason,
      createdAt: DateTime.now(),
    ).toMap());
  }

  Future<void> unblockSlot(DateTime date, String startTime, String classroom) async {
    final startOfDay = DateTime(date.year, date.month, date.day);
    final endOfDay = startOfDay.add(const Duration(days: 1));
    try {
      final snap = await schedules
          .where('date', isGreaterThanOrEqualTo: Timestamp.fromDate(startOfDay))
          .where('date', isLessThan: Timestamp.fromDate(endOfDay))
          .get();

      for (final doc in snap.docs) {
        final data = doc.data() as Map<String, dynamic>;
        if (data['startTime'] == startTime &&
            data['classroom'] == classroom &&
            data['status'] == ScheduleStatus.blocked.index) {
          await doc.reference.delete();
        }
      }
    } catch (_) {
      // offline: the unblock can only take effect after the cache syncs.
    }
  }

  Future<bool> isSlotBlocked(DateTime date, String startTime, String classroom) async {
    final startOfDay = DateTime(date.year, date.month, date.day);
    final endOfDay = startOfDay.add(const Duration(days: 1));
    final snap = await schedules
        .where('date', isGreaterThanOrEqualTo: Timestamp.fromDate(startOfDay))
        .where('date', isLessThan: Timestamp.fromDate(endOfDay))
        .get();

    return snap.docs.any((doc) {
      final data = doc.data() as Map<String, dynamic>;
      return data['startTime'] == startTime &&
          data['classroom'] == classroom &&
          data['status'] == ScheduleStatus.blocked.index;
    });
  }

  // ── Classrooms ────────────────────────────────────────────────

  CollectionReference get _classroomsRef => _db.collection('classrooms');

  /// Live classroom names. Emits an empty list when every room is deleted.
  /// Callers append 'أونلاين' so it always persists.
  Stream<List<String>> listenClassrooms() {
    return _classroomsRef.orderBy('createdAt').snapshots().map((snap) =>
        snap.docs
            .map((d) => (d.data() as Map<String, dynamic>)['name'] as String? ?? '')
            .map((n) => n.trim())
            .where((n) => n.isNotEmpty)
            .toList());
  }

  /// Live classrooms with document IDs, names and place counts.
  Stream<List<ClassroomInfo>> listenClassroomsWithIds() {
    return _classroomsRef.orderBy('createdAt').snapshots().map((snap) =>
        snap.docs
            .map((d) {
              final data = d.data() as Map<String, dynamic>;
              return ClassroomInfo(
                id: d.id,
                name: (data['name'] as String? ?? '').trim(),
                places: (data['places'] as int?) ?? 1,
              );
            })
            .where((c) => c.name.isNotEmpty)
            .toList());
  }

  /// Classrooms with their document IDs and place counts.
  Future<List<ClassroomInfo>> getClassroomsWithIds() async {
    final snap = await _classroomsRef.orderBy('createdAt').get();
    return snap.docs
        .map((d) {
          final data = d.data() as Map<String, dynamic>;
          return ClassroomInfo(
            id: d.id,
            name: (data['name'] as String? ?? '').trim(),
            places: (data['places'] as int?) ?? 1,
          );
        })
        .where((c) => c.name.isNotEmpty)
        .toList();
  }

  /// Classroom names only. Callers append 'أونلاين' so it always persists.
  Future<List<String>> getClassrooms() async {
    final rooms = await getClassroomsWithIds();
    return rooms.map((r) => r.name).toList();
  }

  /// Returns the new classroom's document ID, or an empty string when the
  /// name is invalid.
  Future<String> addClassroom(String name, {int places = 1}) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty || trimmed == 'أونلاين') return '';
    final ref = await _classroomsRef.add({
      'name': trimmed,
      'places': places < 1 ? 1 : places,
      'createdAt': FieldValue.serverTimestamp(),
    });
    return ref.id;
  }

  /// Renames only the classroom itself. Existing schedules and saved
  /// achievements keep the old classroom name — only new bookings will be
  /// stored under the new name.
  Future<void> renameClassroom(String id, String oldName, String newName) async {
    final trimmed = newName.trim();
    if (trimmed.isEmpty || trimmed == 'أونلاين') return;
    if (oldName == trimmed) return;
    await _classroomsRef.doc(id).update({'name': trimmed});
  }

  /// Updates how many pairs can book at the same time in this classroom.
  /// Existing confirmed bookings are never touched.
  Future<void> setClassroomPlaces(String id, int places) async {
    await _classroomsRef.doc(id).update({'places': places < 1 ? 1 : places});
  }

  /// Deletes the classroom plus its pending (non-confirmed) schedules and
  /// their bookings. Confirmed/accepted meetings are kept and stay stored
  /// under the old classroom name, so history, achievements and rankings
  /// are preserved.
  Future<void> deleteClassroom(String id, String name) async {
    try {
      final snap = await schedules.where('classroom', isEqualTo: name).get();
      final toDelete = snap.docs.where((d) {
        final status = (d.data() as Map<String, dynamic>)['status'] as int? ?? 0;
        return status != ScheduleStatus.confirmed.index;
      }).toList();

      final batch = _db.batch();
      final scheduleIds = <String>[];
      for (final doc in toDelete) {
        batch.delete(doc.reference);
        scheduleIds.add(doc.id);
      }
      for (final scheduleId in scheduleIds) {
        final bookingsSnap = await _bookings.where('scheduleId', isEqualTo: scheduleId).get();
        for (final bdoc in bookingsSnap.docs) {
          batch.delete(bdoc.reference);
        }
      }
      if (scheduleIds.isNotEmpty) {
        await batch.commit();
      }
    } catch (_) {
      // offline: pending schedules keep their classroom until the cache syncs.
    }
    await _classroomsRef.doc(id).delete();
  }

  // ── Ranking ────────────────────────────────────────────────────

  Stream<List<ScheduleModel>> listenConfirmedSchedules(String competitionId) {
    return schedules
        .where('competitionId', isEqualTo: competitionId)
        .where('status', isEqualTo: ScheduleStatus.confirmed.index)
        .snapshots()
        .map((snap) => snap.docs.map((d) => ScheduleModel.fromFirestore(d)).toList());
  }

  Future<List<ScheduleModel>> getConfirmedSchedulesOnce(String competitionId) async {
    final snap = await schedules
        .where('competitionId', isEqualTo: competitionId)
        .where('status', isEqualTo: ScheduleStatus.confirmed.index)
        .get();
    return snap.docs.map((d) => ScheduleModel.fromFirestore(d)).toList();
  }

  Future<void> updateSuccessfulParties(String scheduleId, double count) async {
    await schedules.doc(scheduleId).update({'successfulParties': count});
  }

  Map<String, int> _buildPresenterMap(QuerySnapshot snap) {
    final map = <String, int>{};
    for (final doc in snap.docs) {
      final s = ScheduleModel.fromFirestore(doc);
      if (s.status == ScheduleStatus.blocked) continue;
      final uid = s.presenterUid;
      if (uid.isEmpty) continue;
      final hours = _calcHours(s.startTime, s.endTime);
      map[uid] = (map[uid] ?? 0) + hours;
    }
    return map;
  }

  Map<String, double> _buildTesterMap(QuerySnapshot snap) {
    final map = <String, double>{};
    for (final doc in snap.docs) {
      final s = ScheduleModel.fromFirestore(doc);
      if (s.status == ScheduleStatus.blocked) continue;
      final uid = s.testerUid;
      if (uid.isEmpty) continue;
      map[uid] = (map[uid] ?? 0.0) + s.successfulParties;
    }
    return map;
  }

  Stream<Map<String, int>> getPresenterRanking({String? competitionId}) {
    Query query = schedules.where('status', isEqualTo: ScheduleStatus.confirmed.index);
    if (competitionId != null) {
      query = query.where('competitionId', isEqualTo: competitionId);
    }
    return query.snapshots().map(_buildPresenterMap);
  }

  Stream<Map<String, double>> getTesterRanking({String? competitionId}) {
    Query query = schedules.where('status', isEqualTo: ScheduleStatus.confirmed.index);
    if (competitionId != null) {
      query = query.where('competitionId', isEqualTo: competitionId);
    }
    return query.snapshots().map(_buildTesterMap);
  }

  Future<Map<String, int>> getPresenterRankingOnce({String? competitionId}) async {
    Query query = schedules.where('status', isEqualTo: ScheduleStatus.confirmed.index);
    if (competitionId != null) {
      query = query.where('competitionId', isEqualTo: competitionId);
    }
    final snap = await query.get();
    return _buildPresenterMap(snap);
  }

  Future<Map<String, double>> getTesterRankingOnce({String? competitionId}) async {
    Query query = schedules.where('status', isEqualTo: ScheduleStatus.confirmed.index);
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
    final unique = uids.toSet().toList();
    final missing = unique.where((u) => !_userNamesCache.containsKey(u)).toList();
    for (var i = 0; i < missing.length; i += 10) {
      final end = i + 10 < missing.length ? i + 10 : missing.length;
      final chunk = missing.sublist(i, end);
      try {
        final snap = await _db
            .collection('users')
            .where(FieldPath.documentId, whereIn: chunk)
            .get();
        for (final doc in snap.docs) {
          final data = doc.data();
          var name = data['name'] as String?;
          if (name == null || name == 'مستخدم') {
            name = (data['email'] as String?)?.split('@').first ?? doc.id;
          }
          _userNamesCache[doc.id] = name;
        }
      } catch (_) {}
      for (final uid in chunk) {
        _userNamesCache.putIfAbsent(uid, () => uid);
      }
    }
    return {for (final u in unique) u: _userNamesCache[u]!};
  }

  /// Live set of user IDs that still exist (deleted members drop out).
  Stream<Set<String>> listenExistingUserIds() {
    return _db.collection('users').snapshots().map(
      (snap) => snap.docs.map((d) => d.id).toSet(),
    );
  }
}
