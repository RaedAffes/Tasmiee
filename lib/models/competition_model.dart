import 'package:cloud_firestore/cloud_firestore.dart';

class CompetitionModel {
  final String id;
  final String title;
  final DateTime startDate;
  final DateTime endDate;
  final DateTime deadline;
  final bool isActive;
  final DateTime createdAt;

  CompetitionModel({
    required this.id,
    required this.title,
    required this.startDate,
    required this.endDate,
    required this.deadline,
    required this.isActive,
    required this.createdAt,
  });

  factory CompetitionModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return CompetitionModel(
      id: doc.id,
      title: data['title'] as String? ?? '',
      startDate: (data['startDate'] as Timestamp).toDate(),
      endDate: (data['endDate'] as Timestamp).toDate(),
      deadline: (data['deadline'] as Timestamp).toDate(),
      isActive: data['isActive'] as bool? ?? false,
      createdAt: (data['createdAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'startDate': Timestamp.fromDate(startDate),
      'endDate': Timestamp.fromDate(endDate),
      'deadline': Timestamp.fromDate(deadline),
      'isActive': isActive,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}

class RankingSnapshot {
  final String id;
  final String competitionId;
  final String competitionTitle;
  final DateTime startDate;
  final DateTime endDate;
  final Map<String, int> presenterRanking;
  final Map<String, int> testerRanking;
  final DateTime savedAt;

  RankingSnapshot({
    required this.id,
    required this.competitionId,
    required this.competitionTitle,
    required this.startDate,
    required this.endDate,
    required this.presenterRanking,
    required this.testerRanking,
    required this.savedAt,
  });

  factory RankingSnapshot.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return RankingSnapshot(
      id: doc.id,
      competitionId: data['competitionId'] as String? ?? '',
      competitionTitle: data['competitionTitle'] as String? ?? '',
      startDate: (data['startDate'] as Timestamp).toDate(),
      endDate: (data['endDate'] as Timestamp).toDate(),
      presenterRanking: Map<String, int>.from(data['presenterRanking'] as Map? ?? {}),
      testerRanking: Map<String, int>.from(data['testerRanking'] as Map? ?? {}),
      savedAt: (data['savedAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'competitionId': competitionId,
      'competitionTitle': competitionTitle,
      'startDate': Timestamp.fromDate(startDate),
      'endDate': Timestamp.fromDate(endDate),
      'presenterRanking': presenterRanking,
      'testerRanking': testerRanking,
      'savedAt': Timestamp.fromDate(savedAt),
    };
  }
}
