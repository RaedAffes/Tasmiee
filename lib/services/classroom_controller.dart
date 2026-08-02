import 'package:flutter/foundation.dart';
import 'firestore_service.dart';

/// Single shared source of truth for classroom names across the whole app.
///
/// All changes (add / rename / delete) are applied optimistically so the UI
/// responds instantly in the management dialog and in both calendar modes,
/// then synced to Firestore. A live listener keeps every device in sync.
class ClassroomController extends ChangeNotifier {
  ClassroomController._();
  static final ClassroomController instance = ClassroomController._();

  final FirestoreService _service = FirestoreService();
  List<MapEntry<String, String>> _rooms = [];
  bool _started = false;
  bool _writing = false;

  /// Real classrooms (id + name). 'أونلاين' is never stored and is appended
  /// on read, so it always persists.
  List<MapEntry<String, String>> get rooms => _rooms;

  /// Classroom names including the always-present 'أونلاين'.
  List<String> get names => [..._rooms.map((e) => e.value), 'أونلاين'];

  bool get writing => _writing;

  void start() {
    if (_started) return;
    _started = true;
    reload();
    _service.listenClassroomsWithIds().listen(
      (rooms) {
        _rooms = rooms;
        notifyListeners();
      },
      onError: (_) => reload(),
    );
  }

  Future<void> reload() async {
    try {
      _rooms = await _service.getClassroomsWithIds();
      notifyListeners();
    } catch (_) {}
  }

  /// Adds a room optimistically and returns its Firestore document ID.
  Future<String> add(String name) async {
    final trimmed = name.trim();
    _writing = true;
    notifyListeners();
    try {
      final id = await _service.addClassroom(trimmed);
      if (id.isNotEmpty && !_rooms.any((r) => r.key == id)) {
        _rooms = [..._rooms, MapEntry(id, trimmed)];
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
        .firstWhere((r) => r.key == id, orElse: () => MapEntry(id, ''))
        .value;
    if (oldName == trimmed) return;
    _rooms = [for (final r in _rooms) r.key == id ? MapEntry(id, trimmed) : r];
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

  /// Deletes a room optimistically and removes every schedule in it.
  Future<void> delete(String id, String name) async {
    _rooms = _rooms.where((r) => r.key != id).toList();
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
