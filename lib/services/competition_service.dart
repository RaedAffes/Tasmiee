import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/competition_model.dart';
import '../models/schedule_model.dart';
import 'firestore_service.dart';

class CompetitionService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  CollectionReference get _competitions => _db.collection('competitions');
  CollectionReference get _rankingsHistory => _db.collection('rankings_history');
  CollectionReference get _achievementsHistory => _db.collection('achievements_history');
  CollectionReference get _admins => _db.collection('admins');
  DocumentReference get _settings => _db.collection('settings').doc('app');

  // ── Admin ───────────────────────────────────────────────

  Future<bool> isAdmin(String uid) async {
    try {
      final doc = await _db.collection('users').doc(uid).get();
      if (!doc.exists) return false;
      final role = doc.data()?['role'] as String?;
      if (role == 'admin') return true;
      final legacy = await _admins.doc(uid).get();
      return legacy.exists;
    } catch (_) {
      return false;
    }
  }

  Stream<bool> listenIsAdmin(String uid) {
    return _db.collection('users').doc(uid).snapshots().map((doc) {
      if (!doc.exists) return false;
      final role = doc.data()?['role'] as String?;
      return role == 'admin';
    });
  }

  Future<void> setUserRole(String uid, String role, {String? promotedBy}) async {
    final updates = <String, dynamic>{'role': role};
    if (role == 'admin' && promotedBy != null) {
      updates['promotedBy'] = promotedBy;
    } else if (role != 'admin') {
      updates['promotedBy'] = FieldValue.delete();
    }
    await _db.collection('users').doc(uid).set(updates, SetOptions(merge: true));
  }

  Future<void> removeUser(String uid) async {
    await _db.collection('users').doc(uid).delete();
  }

  Future<void> migrateRoles() async {
    try {
      final userSnap = await _db.collection('users').get();
      final adminSnap = await _admins.get();
      final adminIds = adminSnap.docs.map((d) => d.id).toSet();
      final batch = _db.batch();
      for (final doc in userSnap.docs) {
        if (doc.data().containsKey('role')) continue;
        final ref = _db.collection('users').doc(doc.id);
        batch.set(ref, {'role': adminIds.contains(doc.id) ? 'admin' : 'user'}, SetOptions(merge: true));
      }
      await batch.commit();
    } catch (_) {
      // offline: migration runs again once the device is back online.
    }
  }

  Future<List<Map<String, dynamic>>> getAllUsers() async {
    final snap = await _db.collection('users').get();
    return snap.docs.map((d) {
      final data = d.data();
      data['uid'] = d.id;
      return data;
    }).toList();
  }

  // ── Title ───────────────────────────────────────────────

  Future<String?> getTitle() async {
    try {
      final doc = await _settings.get();
      if (!doc.exists) return null;
      return doc.data() as String?;
    } catch (_) {
      return null;
    }
  }

  Stream<String?> listenTitle() {
    return _settings.snapshots().map((doc) {
      if (!doc.exists) return null;
      final data = doc.data() as Map<String, dynamic>?;
      return data?['title'] as String?;
    });
  }

  Future<void> setTitle(String title) async {
    await _settings.set({'title': title}, SetOptions(merge: true));
  }

  Future<void> deleteTitle() async {
    await _settings.set({'title': FieldValue.delete()}, SetOptions(merge: true));
  }

  // ── Competition ─────────────────────────────────────────

  Future<List<CompetitionModel>> getAllCompetitions() async {
    final snap = await _competitions.orderBy('createdAt', descending: true).get();
    return snap.docs.map((d) => CompetitionModel.fromFirestore(d)).toList();
  }

  Stream<List<CompetitionModel>> listenCompetitions() {
    return _competitions.orderBy('createdAt', descending: true).snapshots().map(
      (snap) => snap.docs.map((d) => CompetitionModel.fromFirestore(d)).toList(),
    );
  }

  Stream<CompetitionModel?> listenActiveCompetition() {
    return _competitions.where('isActive', isEqualTo: true).limit(1).snapshots().map((snap) {
      if (snap.docs.isEmpty) return null;
      return CompetitionModel.fromFirestore(snap.docs.first);
    });
  }

  Future<CompetitionModel?> getActiveCompetition() async {
    final snap = await _competitions.where('isActive', isEqualTo: true).limit(1).get();
    if (snap.docs.isEmpty) return null;
    return CompetitionModel.fromFirestore(snap.docs.first);
  }

  Future<void> createCompetition({
    required String title,
    required DateTime startDate,
    required DateTime endDate,
    required DateTime deadline,
  }) async {
    final service = FirestoreService();

    CompetitionModel? oldActive;
    Map<String, int> currentPresenter = {};
    Map<String, double> currentTester = {};
    int colorIndex;
    try {
      oldActive = await getActiveCompetition();
      currentPresenter = await service.getPresenterRankingOnce(
        competitionId: oldActive?.id,
      );
      currentTester = await service.getTesterRankingOnce(
        competitionId: oldActive?.id,
      );
      final allComps = await _competitions.orderBy('createdAt', descending: true).get();
      final usedIndices = allComps.docs
          .map((d) => (d.data() as Map<String, dynamic>)['colorIndex'] as int? ??
              (d.id.hashCode.abs() % CompetitionColors.length))
          .toList();
      colorIndex = CompetitionColors.nextAvailableIndex(usedIndices);
    } catch (_) {
      // offline: rankings and history are saved after the cache syncs; the
      // new competition itself is queued below.
      colorIndex = title.hashCode.abs() % CompetitionColors.length;
    }

    final newComp = CompetitionModel(
      id: '',
      title: title,
      startDate: startDate,
      endDate: endDate,
      deadline: deadline,
      isActive: true,
      createdAt: DateTime.now(),
      colorIndex: colorIndex,
    );

    final batch = _db.batch();
    if (oldActive != null) {
      try {
        final confirmed = await service.getConfirmedSchedulesOnce(oldActive.id);
        batch.set(
          _rankingsHistory.doc(),
          _buildRankingSnapshot(oldActive, currentPresenter, currentTester).toMap(),
        );
        batch.set(
          _achievementsHistory.doc(),
          _buildAchievementsSnapshot(
            oldActive,
            currentPresenter,
            currentTester,
            confirmed,
          ).toMap(),
        );
      } catch (_) {}
      batch.update(_competitions.doc(oldActive.id), {'isActive': false});
    }
    batch.set(_competitions.doc(), newComp.toMap());
    await batch.commit();
  }

  Future<void> toggleCompetition(String id, bool isActive) async {
    if (isActive) {
      try {
        final active = await getActiveCompetition();
        if (active != null && active.id != id) {
          await _competitions.doc(active.id).update({'isActive': false});
        }
      } catch (_) {
        // offline: other competitions stay untouched until the cache syncs.
      }
    }
    await _competitions.doc(id).update({'isActive': isActive});
  }

  /// Deletes a competition and every reference to it across the app:
  /// the competition doc, its schedules, its ranking history and its
  /// achievements history.
  Future<void> deleteCompetition(String id) async {
    final queries = [
      _db.collection('schedules').where('competitionId', isEqualTo: id),
      _rankingsHistory.where('competitionId', isEqualTo: id),
      _achievementsHistory.where('competitionId', isEqualTo: id),
    ];
    for (final query in queries) {
      try {
        final snap = await query.get();
        for (var i = 0; i < snap.docs.length; i += 400) {
          final batch = _db.batch();
          for (final d in snap.docs.skip(i).take(400)) {
            batch.delete(d.reference);
          }
          await batch.commit();
        }
      } catch (_) {
        // offline: related docs are deleted after the cache syncs.
      }
    }
    await _competitions.doc(id).delete();
  }

  Future<void> updateCompetition(String id, {String? title, DateTime? startDate, DateTime? endDate, DateTime? deadline, bool? isActive}) async {
    final updates = <String, dynamic>{};
    if (title != null) updates['title'] = title;
    if (startDate != null) updates['startDate'] = Timestamp.fromDate(startDate);
    if (endDate != null) updates['endDate'] = Timestamp.fromDate(endDate);
    if (deadline != null) updates['deadline'] = Timestamp.fromDate(deadline);
    if (isActive != null) updates['isActive'] = isActive;
    if (updates.isNotEmpty) await _competitions.doc(id).update(updates);
  }

  Future<void> endCompetitionAndSaveRanking(String id) async {
    final doc = await _competitions.doc(id).get();
    if (!doc.exists) return;
    final comp = CompetitionModel.fromFirestore(doc);
    if (!comp.isActive) return;

    final service = FirestoreService();
    final batch = _db.batch();
    try {
      final presenter = await service.getPresenterRankingOnce(competitionId: comp.id);
      final tester = await service.getTesterRankingOnce(competitionId: comp.id);
      final confirmed = await service.getConfirmedSchedulesOnce(comp.id);
      batch.set(
        _rankingsHistory.doc(),
        _buildRankingSnapshot(comp, presenter, tester).toMap(),
      );
      batch.set(
        _achievementsHistory.doc(),
        _buildAchievementsSnapshot(comp, presenter, tester, confirmed).toMap(),
      );
    } catch (_) {
      // offline: the snapshot is stored after the cache syncs.
    }
    batch.update(_competitions.doc(id), {'isActive': false});
    await batch.commit();
  }

  Future<void> _saveRankingSnapshot(
    CompetitionModel comp,
    Map<String, int> presenterRanking,
    Map<String, double> testerRanking,
  ) async {
    await _rankingsHistory.add(
      _buildRankingSnapshot(comp, presenterRanking, testerRanking).toMap(),
    );
  }

  RankingSnapshot _buildRankingSnapshot(
    CompetitionModel comp,
    Map<String, int> presenterRanking,
    Map<String, double> testerRanking,
  ) {
    return RankingSnapshot(
      id: '',
      competitionId: comp.id,
      competitionTitle: comp.title,
      startDate: comp.startDate,
      endDate: comp.endDate,
      presenterRanking: presenterRanking,
      testerRanking: testerRanking,
      savedAt: DateTime.now(),
      colorIndex: comp.colorIndex,
    );
  }

  Stream<List<RankingSnapshot>> listenRankingsHistory() {
    return _rankingsHistory.orderBy('savedAt', descending: true).snapshots().map(
      (snap) => snap.docs.map((d) => RankingSnapshot.fromFirestore(d)).toList(),
    );
  }

  Future<void> _saveAchievementsSnapshot(CompetitionModel comp) async {
    final service = FirestoreService();
    final presenter = await service.getPresenterRankingOnce(competitionId: comp.id);
    final tester = await service.getTesterRankingOnce(competitionId: comp.id);
    final confirmed = await service.getConfirmedSchedulesOnce(comp.id);
    await _achievementsHistory.add(
      _buildAchievementsSnapshot(comp, presenter, tester, confirmed).toMap(),
    );
  }

  AchievementHistory _buildAchievementsSnapshot(
    CompetitionModel comp,
    Map<String, int> presenter,
    Map<String, double> tester,
    List<ScheduleModel> confirmed,
  ) {
    final presenterSessions = <String, List<AchievementSession>>{};
    final testerSessions = <String, List<AchievementSession>>{};
    for (final s in confirmed) {
      final presenterId = s.presenterUid;
      final testerId = s.testerUid;
      presenterSessions
          .putIfAbsent(presenterId, () => [])
          .add(AchievementSession(
            presenterId: presenterId,
            date: s.date,
            startTime: s.startTime,
            endTime: s.endTime,
            classroom: s.classroom,
          ));
      if (testerId.isNotEmpty) {
        testerSessions
            .putIfAbsent(testerId, () => [])
            .add(AchievementSession(
              presenterId: presenterId,
              date: s.date,
              startTime: s.startTime,
              endTime: s.endTime,
              classroom: s.classroom,
              parties: s.successfulParties,
            ));
      }
    }

    return AchievementHistory(
      id: '',
      competitionId: comp.id,
      competitionTitle: comp.title,
      startDate: comp.startDate,
      endDate: comp.endDate,
      presenterAchievements: presenter,
      testerAchievements: tester,
      presenterSessions: presenterSessions,
      testerSessions: testerSessions,
      savedAt: DateTime.now(),
      colorIndex: comp.colorIndex,
    );
  }

  Stream<List<AchievementHistory>> listenAchievementsHistory() {
    return _achievementsHistory.orderBy('savedAt', descending: true).snapshots().map(
      (snap) => snap.docs.map((d) => AchievementHistory.fromFirestore(d)).toList(),
    );
  }

  Future<AchievementHistory?> getAchievementHistoryOnce(String competitionId) async {
    final snap = await _achievementsHistory
        .where('competitionId', isEqualTo: competitionId)
        .orderBy('savedAt', descending: true)
        .limit(1)
        .get();
    if (snap.docs.isEmpty) return null;
    return AchievementHistory.fromFirestore(snap.docs.first);
  }

  /// Achievement data for a competition: the persisted snapshot when one
  /// exists, otherwise rebuilt live from the confirmed schedules (covers
  /// competitions created before achievements history was introduced).
  Future<AchievementHistory?> loadAchievementsForCompetition(CompetitionModel comp) async {
    final saved = await getAchievementHistoryOnce(comp.id);
    if (saved != null) return saved;
    final service = FirestoreService();
    final confirmed = await service.getConfirmedSchedulesOnce(comp.id);
    final presenter = <String, int>{};
    final tester = <String, double>{};
    for (final s in confirmed) {
      final hours = _calcScheduleHours(s.startTime, s.endTime);
      final pid = s.presenterUid;
      if (pid.isNotEmpty) presenter[pid] = (presenter[pid] ?? 0) + hours;
      final tid = s.testerUid;
      if (tid.isNotEmpty) tester[tid] = (tester[tid] ?? 0.0) + s.successfulParties;
    }
    return _buildAchievementsSnapshot(comp, presenter, tester, confirmed);
  }

  int _calcScheduleHours(String start, String end) {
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

  // ── Competition lifecycle ─────────────────────────────────────────

  Future<void> endCurrentAndStartNext({
    required String currentCompetitionId,
    required String newCompetitionTitle,
    DateTime? newStartDate,
    DateTime? newEndDate,
    DateTime? newDeadline,
  }) async {
    final service = FirestoreService();
    try {
      final currentCompetition = await getActiveCompetition();
      if (currentCompetition != null) {
        final presenterRanking = await service.getPresenterRankingOnce();
        final testerRanking = await service.getTesterRankingOnce();
        await _saveRankingSnapshot(currentCompetition, presenterRanking, testerRanking);
        await _saveAchievementsSnapshot(currentCompetition);
      }
    } catch (_) {
      // offline: snapshots are skipped; the transition below still queues.
    }
    await toggleCompetition(currentCompetitionId, false);

    final startDate = newStartDate ?? DateTime.now();
    final endDate = newEndDate ?? startDate.add(const Duration(days: 7));
    final deadline = newDeadline ?? endDate;

    await createCompetition(
      title: newCompetitionTitle,
      startDate: startDate,
      endDate: endDate,
      deadline: deadline,
    );
  }
}
