/// A real classroom managed by the admin.
///
/// `places` is the maximum number of confirmed pairs allowed at the same
/// date/time in this classroom. 'أونلاين' is never stored here; it is appended
/// on read and always has unlimited places.
class ClassroomInfo {
  final String id;
  final String name;
  final int places;

  const ClassroomInfo({
    required this.id,
    required this.name,
    this.places = 1,
  });

  ClassroomInfo copyWith({String? name, int? places}) {
    return ClassroomInfo(
      id: id,
      name: name ?? this.name,
      places: places ?? this.places,
    );
  }
}
