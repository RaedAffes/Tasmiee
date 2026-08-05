import 'package:cloud_firestore/cloud_firestore.dart';

enum ScheduleStatus { available, booked, confirmed, cancelled, blocked }

class ScheduleModel {
  final String id;
  final String userId;
  final DateTime date;
  final String startTime;
  final String endTime;
  final String classroom;
  final ScheduleStatus status;
  final String? bookedBy;
  final String? competitionId;
  final String? blockReason;
  final double successfulParties;
  final DateTime createdAt;

  /// The role the creator chose when posting the slot: 'عارض' or 'مسمع'.
  /// `null` marks legacy schedules, which are treated as flexible (any role
  /// may accept) and default to creator = عارض for display and points.
  final String? role;

  /// The role the acceptor chose when booking. `null` on legacy schedules.
  final String? bookedByRole;

  ScheduleModel({
    required this.id,
    required this.userId,
    required this.date,
    required this.startTime,
    required this.endTime,
    required this.classroom,
    required this.status,
    this.bookedBy,
    this.competitionId,
    this.blockReason,
    this.successfulParties = 0,
    this.role,
    this.bookedByRole,
    required this.createdAt,
  });

  factory ScheduleModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return ScheduleModel(
      id: doc.id,
      userId: data['userId'] as String? ?? '',
      date: (data['date'] as Timestamp?)?.toDate() ?? DateTime.now(),
      startTime: data['startTime'] as String? ?? '',
      endTime: data['endTime'] as String? ?? '',
      classroom: data['classroom'] as String? ?? '',
      status: ScheduleStatus.values[data['status'] as int? ?? 0],
      bookedBy: data['bookedBy'] as String?,
      competitionId: data['competitionId'] as String?,
      blockReason: data['blockReason'] as String?,
      successfulParties: (data['successfulParties'] as num?)?.toDouble() ?? 0,
      role: data['role'] as String?,
      bookedByRole: data['bookedByRole'] as String?,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'date': Timestamp.fromDate(date),
      'startTime': startTime,
      'endTime': endTime,
      'classroom': classroom,
      'status': status.index,
      'bookedBy': bookedBy,
      'competitionId': competitionId,
      'blockReason': blockReason,
      'successfulParties': successfulParties,
      'role': role,
      'bookedByRole': bookedByRole,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  /// The uid of the reciter (عارض) in this meeting.
  ///
  /// When the acceptor's role is stored it wins; otherwise the creator's role
  /// drives the pair. Legacy schedules (no role) default to creator = عارض.
  String get presenterUid {
    if (bookedBy != null && bookedByRole != null) {
      return bookedByRole == 'عارض' ? bookedBy! : userId;
    }
    final r = role ?? 'عارض';
    return r == 'مسمع' ? (bookedBy ?? userId) : userId;
  }

  /// The uid of the listener (مسمع) in this meeting.
  String get testerUid {
    if (bookedBy != null && bookedByRole != null) {
      return bookedByRole == 'مسمع' ? bookedBy! : userId;
    }
    final r = role ?? 'عارض';
    return r == 'عارض' ? (bookedBy ?? userId) : userId;
  }

  ScheduleModel copyWith({
    ScheduleStatus? status,
    String? bookedBy,
    double? successfulParties,
    String? role,
    String? bookedByRole,
  }) {
    return ScheduleModel(
      id: id,
      userId: userId,
      date: date,
      startTime: startTime,
      endTime: endTime,
      classroom: classroom,
      status: status ?? this.status,
      bookedBy: bookedBy ?? this.bookedBy,
      competitionId: competitionId,
      successfulParties: successfulParties ?? this.successfulParties,
      role: role ?? this.role,
      bookedByRole: bookedByRole ?? this.bookedByRole,
      createdAt: createdAt,
    );
  }
}
