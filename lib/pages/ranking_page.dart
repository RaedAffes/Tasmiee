import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_colors.dart';
import '../services/firestore_service.dart';

class RankingPage extends StatelessWidget {
  const RankingPage({super.key});

  @override
  Widget build(BuildContext context) {
    final service = FirestoreService();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'الترتيب',
                style: GoogleFonts.amiri(
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'أكثر من قدموا مواعيد',
                style: GoogleFonts.amiri(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 8),
              _buildPresenterChart(service),
              const SizedBox(height: 32),
              Text(
                'أكثر من حضروا مواعيد',
                style: GoogleFonts.amiri(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primaryDark,
                ),
              ),
              const SizedBox(height: 8),
              _buildTesterChart(service),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPresenterChart(FirestoreService service) {
    return StreamBuilder<Map<String, int>>(
      stream: service.getPresenterRanking(),
      builder: (context, snapshot) {
        final data = snapshot.data ?? {};
        if (data.isEmpty) {
          return _buildEmptyState('لا توجد مواعيد مؤكدة بعد');
        }
        final sorted = data.entries.toList()
          ..sort((a, b) => b.value.compareTo(a.value));
        return _buildBarChart(sorted, AppColors.primary);
      },
    );
  }

  Widget _buildTesterChart(FirestoreService service) {
    return StreamBuilder<Map<String, int>>(
      stream: service.getTesterRanking(),
      builder: (context, snapshot) {
        final data = snapshot.data ?? {};
        if (data.isEmpty) {
          return _buildEmptyState('لا توجد مواعيد مؤكدة بعد');
        }
        final sorted = data.entries.toList()
          ..sort((a, b) => b.value.compareTo(a.value));
        return _buildBarChart(sorted, AppColors.primaryDark);
      },
    );
  }

  Widget _buildBarChart(List<MapEntry<String, int>> data, Color color) {
    final maxVal = data.isNotEmpty ? data.first.value : 1;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 30,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        children: List.generate(
          min(data.length, 5),
          (i) => _buildBarRow(data[i], maxVal, i + 1, color),
        ),
      ),
    );
  }

  Widget _buildBarRow(MapEntry<String, int> entry, int maxVal, int rank, Color color) {
    final fraction = entry.value / maxVal;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          SizedBox(
            width: 24,
            child: Text(
              '$rank',
              style: GoogleFonts.inter(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: rank <= 3 ? color : AppColors.textSecondary,
              ),
            ),
          ),
          Container(
            width: 32, height: 32,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Center(
              child: Text(
                entry.key.isNotEmpty ? entry.key[0].toUpperCase() : '?',
                style: GoogleFonts.inter(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: color,
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: fraction,
                    backgroundColor: color.withValues(alpha: 0.1),
                    valueColor: AlwaysStoppedAnimation(color),
                    minHeight: 10,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Text(
            '${entry.value}',
            style: GoogleFonts.inter(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(String msg) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(40),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 30,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        children: [
          Text(
            '📊',
            style: TextStyle(fontSize: 40),
          ),
          const SizedBox(height: 12),
          Text(
            msg,
            textAlign: TextAlign.center,
            style: GoogleFonts.amiri(
              fontSize: 16,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
