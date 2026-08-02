import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../models/schedule_model.dart';
import 'firestore_service.dart';

/// Tracks confirmed meetings where the current user is the عارض and the
/// session has already started but the successful أحزاب count was not
/// recorded yet.
///
/// Drives the notification badge on the الإنجازات tab and the bell icon on
/// the "إنجازاتي كعارض" label. The badge/bell disappear as soon as the user
/// taps the label ([markSeen]); recording the أحزاب also clears them.
class PendingEvaluationsController extends ChangeNotifier {
  PendingEvaluationsController._();

  static final PendingEvaluationsController instance =
      PendingEvaluationsController._();

  final FirestoreService _service = FirestoreService();
  StreamSubscription<List<ScheduleModel>>? _sub;
  Timer? _timer;
  List<ScheduleModel> _pending = [];
  Set<String> _seen = {};
  String? _seenUid;

  List<ScheduleModel> get pending => List.unmodifiable(_pending);

  /// True when there is at least one meeting whose أحزاب still need to be
  /// recorded and the user has not dismissed the notification yet.
  bool get hasNew {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null || _pending.isEmpty) return false;
    return _pending.any((s) => !_seen.contains(s.id));
  }

  void start() {
    if (_sub != null) return;
    _sub = _service.listenConfirmedInWindow().listen(
          (data) {
            _pending = data;
            _recompute();
          },
          onError: (_) {},
        );
    _timer = Timer.periodic(const Duration(seconds: 30), (_) => _recompute());
  }

  /// Hides the notification immediately (tapped the label). The badge/bell
  /// stay hidden until new pending meetings arrive.
  void markSeen() {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;
    _seenUid = uid;
    _seen.addAll(_pending.map((s) => s.id));
    notifyListeners();
  }

  void _recompute() {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (_seenUid != uid) {
      _seenUid = uid;
      _seen = {};
    }
    final now = DateTime.now();
    final filtered = _pending.where((s) {
      if (s.status != ScheduleStatus.confirmed) return false;
      if (s.presenterUid != uid) return false;
      if (s.successfulParties > 0) return false;
      return _meetingStart(s).isBefore(now);
    }).toList();
    if (_idsEqual(_pending, filtered)) return;
    _pending = filtered;
    notifyListeners();
  }

  bool _idsEqual(List<ScheduleModel> a, List<ScheduleModel> b) {
    if (a.length != b.length) return false;
    final ids = b.map((e) => e.id).toSet();
    return a.every((e) => ids.contains(e.id));
  }

  static DateTime _meetingStart(ScheduleModel s) {
    final parts = s.startTime.split(':');
    final h = int.tryParse(parts[0]) ?? 0;
    final m = parts.length > 1 ? (int.tryParse(parts[1]) ?? 0) : 0;
    return DateTime(s.date.year, s.date.month, s.date.day, h, m);
  }

  @override
  void dispose() {
    _sub?.cancel();
    _timer?.cancel();
    super.dispose();
  }
}
