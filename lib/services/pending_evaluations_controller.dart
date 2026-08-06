import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/schedule_model.dart';
import 'firestore_service.dart';

/// Tracks confirmed meetings where the current user is the عارض and the
/// successful أحزاب count was not recorded yet. The notification appears as
/// soon as the meeting is accepted, without waiting for the meeting day.
///
/// Drives the notification badge on the الإنجازات tab. The bell stays visible
/// as long as at least one أحزاب label is not tapped yet and clears once every
/// pending label is tapped or its أحزاب count is recorded.
///
/// Tapping a label ([markSeenFor]) stops the red-border blink on that card and
/// clears the bell once every pending label is tapped. Recording the أحزاب count
/// (successfulParties > 0) removes the meeting from the pending list.
class PendingEvaluationsController extends ChangeNotifier {
  PendingEvaluationsController._();

  static final PendingEvaluationsController instance =
      PendingEvaluationsController._();

  static const _prefsKey = 'seen_pending_evaluations';

  final FirestoreService _service = FirestoreService();
  StreamSubscription<List<ScheduleModel>>? _sub;
  Timer? _timer;
  List<ScheduleModel> _pending = [];
  Set<String> _seen = {};
  String? _seenUid;
  bool? _lastHasNew;

  List<ScheduleModel> get pending => List.unmodifiable(_pending);

  /// True when there is at least one confirmed meeting whose أحزاب count has
  /// not been recorded yet AND the label has not been tapped. Once the user
  /// taps every pending label the bell clears, and it reappears only when a
  /// new un-tapped meeting shows up.
  bool get hasNew {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null || _pending.isEmpty) return false;
    return _pending.any((s) => !_seen.contains(s.id));
  }

  /// Whether the user already dismissed the notification for this specific
  /// meeting (tapped its card). Each label is dismissed individually.
  bool isSeen(String scheduleId) => _seen.contains(scheduleId);

  Future<void> start() async {
    if (_sub != null) return;
    await _loadSeen();
    _sub = _service.listenConfirmedInWindow().listen(
          (data) {
            _pending = data;
            _recompute();
          },
          onError: (_) {},
        );
    _timer = Timer.periodic(const Duration(seconds: 10), (_) => _recompute());
  }

  /// Hides the notification for a single meeting permanently (tapped its
  /// label). Other pending labels keep blinking until each is tapped. The
  /// dismissal survives app restarts and no أحزاب recording is required.
  void markSeenFor(String scheduleId) {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;
    _seenUid = uid;
    _seen.add(scheduleId);
    _persistSeen(uid);
    _notifyIfChanged();
  }

  Future<void> _loadSeen() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;
    final prefs = await SharedPreferences.getInstance();
    _seenUid = uid;
    _seen = (prefs.getStringList('$_prefsKey|$uid') ?? []).toSet();
    _notifyIfChanged();
  }

  Future<void> _persistSeen(String uid) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('$_prefsKey|$uid', _seen.toList());
  }

  void _recompute() {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (_seenUid != uid) {
      _seenUid = uid;
      _seen = {};
      _loadSeen();
    }
    final filtered = _pending.where((s) {
      if (s.status != ScheduleStatus.confirmed) return false;
      if (s.presenterUid != uid) return false;
      if (s.successfulParties > 0) return false;
      return true;
    }).toList();
    if (!_idsEqual(_pending, filtered)) {
      _pending = filtered;
    }
    _notifyIfChanged();
  }

  /// Notifies listeners whenever the visible notification state (hasNew)
  /// changes, even if the underlying list identity did not. This guarantees
  /// the badge appears as soon as a meeting is accepted and disappears the
  /// moment the last أحزاب count is recorded.
  void _notifyIfChanged() {
    final current = hasNew;
    if (current == _lastHasNew) return;
    _lastHasNew = current;
    notifyListeners();
  }

  bool _idsEqual(List<ScheduleModel> a, List<ScheduleModel> b) {
    if (a.length != b.length) return false;
    final ids = b.map((e) => e.id).toSet();
    return a.every((e) => ids.contains(e.id));
  }

  @override
  void dispose() {
    _sub?.cancel();
    _timer?.cancel();
    super.dispose();
  }
}
