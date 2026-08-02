import 'package:flutter/foundation.dart';
import '../models/classroom_model.dart';
import 'firestore_service.dart';

/// Single shared source of truth for classroom names and place counts.
///
/// All changes (add / rename / delete / places) are applied optimistically so
/// the UI responds instantly in the management dialog and in both calendar
/// modes, then synced to Firestore. A live listener keeps every device in sync.
class ClassroomController extends ChangeNotifier {
  ClassroomController._();
  static final ClassroomController instance = ClassroomController._();

  final FirestoreService _service = FirestoreService();
  List<ClassroomInfo> _rooms = [];
  bool _started = false;
  bool _writing = false;

  /// Real classrooms (id + name + places). 'أونلاين' is never stored and is
  /// appended on read, so it always persists.
  List<ClassroomInfo> get rooms => _rooms;

  /// Classroom names including the always-present 'أونلاين'.
  List<String> get names => [..._rooms.map((r) => r.name), 'أونلاين'];

  /// Place count per classroom name. 'أونلاين' is absent; callers treat it as
  /// unlimited.
  Map<String, int> get places => {for (final r in _rooms) r.name: r.places};

  bool get writing => _writing;

  void start() {
    if (_started) return;
    _started = true;
    reload();
    _subscribe();
  }

  void _subscribe() {
    _service.listenClassroomsWithIds().listen(
      (rooms) {
        _rooms = rooms;
        notifyListeners();
      },
      onError: (_) {
        Future.delayed(const Duration(seconds: 1), () {
          if (_started) _subscribe();
        });
      },
    );
  }

  Future<void> reload() async {
    try {
      _rooms = await _service.getClassroomsWithIds();
      notifyListeners();
    } catch (_) {}
  }

  /// Adds a room optimistically and returns its Firestore document ID.
  Future<String> add(String name, {int places = 1}) async {
    final trimmed = name.trim();
    _writing = true;
    notifyListeners();
    try {
      final id = await _service.addClassroom(trimmed, places: places);
      if (id.isNotEmpty && !_rooms.any((r) => r.id == id)) {
        _rooms = [..._rooms, ClassroomInfo(id: id, name: trimmed, places: places < 1 ? 1 : places)];
      }
      return id;
    } finally {
      _writing = false;
      notifyListeners();
    }
  }

  /// Renames a room optimistically and cascades the change to every schedule.
  Future<void> rename(String id, String newName) async {
    final trimmed = newName.trim();
    final oldName = _rooms
        .firstWhere((r) => r.id == id, orElse: () => ClassroomInfo(id: id, name: ''))
        .name;
    if (oldName == trimmed) return;
    _rooms = [for (final r in _rooms) r.id == id ? r.copyWith(name: trimmed) : r];
    _writing = true;
    notifyListeners();
    try {
      await _service.renameClassroom(id, oldName, trimmed);
    } catch (_) {
      await reload();
      rethrow;
    } finally {
      _writing = false;
      notifyListeners();
    }
  }

  /// Sets how many pairs can book at the same time in this classroom.
  Future<void> setPlaces(String id, int places) async {
    final clamped = places < 1 ? 1 : places;
    _rooms = [for (final r in _rooms) r.id == id ? r.copyWith(places: clamped) : r];
    _writing = true;
    notifyListeners();
    try {
      await _service.setClassroomPlaces(id, clamped);
    } catch (_) {
      await reload();
      rethrow;
    } finally {
      _writing = false;
      notifyListeners();
    }
  }

  /// Deletes a room optimistically and removes its pending schedules.
  Future<void> delete(String id, String name) async {
    _rooms = _rooms.where((r) => r.id != id).toList();
    _writing = true;
    notifyListeners();
    try {
      await _service.deleteClassroom(id, name);
    } catch (_) {
      await reload();
      rethrow;
    } finally {
      _writing = false;
      notifyListeners();
    }
  }
}
