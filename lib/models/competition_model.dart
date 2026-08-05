import 'dart:ui';
import 'package:cloud_firestore/cloud_firestore.dart';

/// Reads a stored points map as doubles, accepting both int and double
/// values (older data used whole numbers).
Map<String, double> _asDoubleMap(Map? raw) {
  final result = <String, double>{};
  if (raw != null) {
    for (final entry in raw.entries) {
      final v = entry.value;
      if (v is num) result[entry.key.toString()] = v.toDouble();
    }
  }
  return result;
}

class CompetitionColors {
  static const _palette = <int>[
    // Deep Navy / Blue
    0xFF0F172A, 0xFF111827, 0xFF172554, 0xFF1E3A8A, 0xFF1D4ED8,
    0xFF2563EB, 0xFF1E40AF, 0xFF0C4A6E, 0xFF075985, 0xFF0369A1,
    // Teal / Cyan
    0xFF164E63, 0xFF155E75, 0xFF134E4A, 0xFF115E59, 0xFF0F766E,
    0xFF047857,
    // Green
    0xFF14532D, 0xFF166534, 0xFF15803D, 0xFF065F46, 0xFF064E3B,
    // Olive
    0xFF365314, 0xFF3F6212, 0xFF4D7C0F,
    // Purple / Indigo
    0xFF312E81, 0xFF3730A3, 0xFF4338CA, 0xFF4C1D95, 0xFF581C87,
    0xFF6B21A8, 0xFF7E22CE,
    // Magenta / Rose
    0xFF701A75, 0xFF86198F, 0xFF9D174D, 0xFFBE185D,
    // Red / Burgundy
    0xFF881337, 0xFF9F1239, 0xFF991B1B, 0xFFB91C1C, 0xFFDC2626,
    // Gold / Warm
    0xFF78350F, 0xFF92400E, 0xFFA16207, 0xFFB45309, 0xFFD97706,
    // Gray / Slate
    0xFF1F2937, 0xFF374151, 0xFF334155, 0xFF475569, 0xFF525252,
    0xFF404040,
  ];

  static int get length => _palette.length;

  static List<Color> gradient(int colorIndex) {
    // Single-accent neo-brutalism: always amber (colorIndex kept for compat).
    return const [Color(0xFFD97706), Color(0xFFB45309)];
  }

  static int nextAvailableIndex(List<int> usedIndices) {
    for (var i = 0; i < _palette.length; i++) {
      if (!usedIndices.contains(i)) return i;
    }
    return usedIndices.length % _palette.length;
  }
}

class CompetitionModel {
  final String id;
  final String title;
  final DateTime startDate;
  final DateTime endDate;
  final DateTime deadline;
  final bool isActive;
  final DateTime createdAt;
  final int colorIndex;

  CompetitionModel({
    required this.id,
    required this.title,
    required this.startDate,
    required this.endDate,
    required this.deadline,
    required this.isActive,
    required this.createdAt,
    this.colorIndex = 0,
  });

  factory CompetitionModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return CompetitionModel(
      id: doc.id,
      title: data['title'] as String? ?? '',
      startDate: (data['startDate'] as Timestamp?)?.toDate() ?? DateTime.now(),
      endDate: (data['endDate'] as Timestamp?)?.toDate() ?? DateTime.now(),
      deadline: (data['deadline'] as Timestamp?)?.toDate() ?? DateTime.now(),
      isActive: data['isActive'] as bool? ?? false,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      colorIndex: data['colorIndex'] as int? ?? (doc.id.hashCode.abs() % CompetitionColors.length),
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
      'colorIndex': colorIndex,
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
  final Map<String, double> testerRanking;
  final DateTime savedAt;
  final int colorIndex;

  RankingSnapshot({
    required this.id,
    required this.competitionId,
    required this.competitionTitle,
    required this.startDate,
    required this.endDate,
    required this.presenterRanking,
    required this.testerRanking,
    required this.savedAt,
    this.colorIndex = 0,
  });

  factory RankingSnapshot.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return RankingSnapshot(
      id: doc.id,
      competitionId: data['competitionId'] as String? ?? '',
      competitionTitle: data['competitionTitle'] as String? ?? '',
      startDate: (data['startDate'] as Timestamp?)?.toDate() ?? DateTime.now(),
      endDate: (data['endDate'] as Timestamp?)?.toDate() ?? DateTime.now(),
      presenterRanking: Map<String, int>.from(data['presenterRanking'] as Map? ?? {}),
      testerRanking: _asDoubleMap(data['testerRanking'] as Map?),
      savedAt: (data['savedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      colorIndex: data['colorIndex'] as int? ?? (doc.id.hashCode.abs() % CompetitionColors.length),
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
      'colorIndex': colorIndex,
    };
  }
}

class AchievementSession {
  final String presenterId;
  final DateTime date;
  final String startTime;
  final String endTime;
  final String classroom;
  final double parties;

  AchievementSession({
    required this.presenterId,
    required this.date,
    required this.startTime,
    required this.endTime,
    required this.classroom,
    this.parties = 0,
  });

  factory AchievementSession.fromMap(Map<String, dynamic> data) {
    return AchievementSession(
      presenterId: data['presenterId'] as String? ?? '',
      date: (data['date'] as Timestamp?)?.toDate() ?? DateTime.now(),
      startTime: data['startTime'] as String? ?? '',
      endTime: data['endTime'] as String? ?? '',
      classroom: data['classroom'] as String? ?? '',
      parties: (data['parties'] as num?)?.toDouble() ?? 0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'presenterId': presenterId,
      'date': Timestamp.fromDate(date),
      'startTime': startTime,
      'endTime': endTime,
      'classroom': classroom,
      'parties': parties,
    };
  }
}

class AchievementHistory {
  final String id;
  final String competitionId;
  final String competitionTitle;
  final DateTime startDate;
  final DateTime endDate;
  final DateTime savedAt;
  final int colorIndex;
  final Map<String, int> presenterAchievements;
  final Map<String, double> testerAchievements;
  final Map<String, List<AchievementSession>> presenterSessions;
  final Map<String, List<AchievementSession>> testerSessions;

  AchievementHistory({
    required this.id,
    required this.competitionId,
    required this.competitionTitle,
    required this.startDate,
    required this.endDate,
    required this.savedAt,
    this.colorIndex = 0,
    this.presenterAchievements = const {},
    this.testerAchievements = const {},
    this.presenterSessions = const {},
    this.testerSessions = const {},
  });

  static Map<String, List<AchievementSession>> _parseSessions(dynamic raw) {
    final result = <String, List<AchievementSession>>{};
    if (raw is Map) {
      raw.forEach((key, value) {
        final list = <AchievementSession>[];
        if (value is List) {
          for (final item in value) {
            if (item is Map) {
              list.add(AchievementSession.fromMap(Map<String, dynamic>.from(item)));
            }
          }
        }
        result[key.toString()] = list;
      });
    }
    return result;
  }

  factory AchievementHistory.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return AchievementHistory(
      id: doc.id,
      competitionId: data['competitionId'] as String? ?? '',
      competitionTitle: data['competitionTitle'] as String? ?? '',
      startDate: (data['startDate'] as Timestamp?)?.toDate() ?? DateTime.now(),
      endDate: (data['endDate'] as Timestamp?)?.toDate() ?? DateTime.now(),
      savedAt: (data['savedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      colorIndex: data['colorIndex'] as int? ?? (doc.id.hashCode.abs() % CompetitionColors.length),
      presenterAchievements: Map<String, int>.from(data['presenterAchievements'] as Map? ?? {}),
      testerAchievements: _asDoubleMap(data['testerAchievements'] as Map?),
      presenterSessions: _parseSessions(data['presenterSessions']),
      testerSessions: _parseSessions(data['testerSessions']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'competitionId': competitionId,
      'competitionTitle': competitionTitle,
      'startDate': Timestamp.fromDate(startDate),
      'endDate': Timestamp.fromDate(endDate),
      'savedAt': Timestamp.fromDate(savedAt),
      'colorIndex': colorIndex,
      'presenterAchievements': presenterAchievements,
      'testerAchievements': testerAchievements,
      'presenterSessions': presenterSessions.map((k, v) => MapEntry(k, v.map((s) => s.toMap()).toList())),
      'testerSessions': testerSessions.map((k, v) => MapEntry(k, v.map((s) => s.toMap()).toList())),
    };
  }
}
