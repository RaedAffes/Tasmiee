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
  final int successfulParties;
  final DateTime createdAt;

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
      successfulParties: data['successfulParties'] as int? ?? 0,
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
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  ScheduleModel copyWith({
    ScheduleStatus? status,
    String? bookedBy,
    int? successfulParties,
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
      createdAt: createdAt,
    );
  }
}
