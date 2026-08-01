import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../theme/app_ui.dart';

class LeagueCard extends StatelessWidget {
  const LeagueCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(maxWidth: 380),
      padding: const EdgeInsets.all(8),
      decoration: AppUI.card(radius: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(),
          const SizedBox(height: 4),
          _buildLeaderboard(),
          const SizedBox(height: 4),
          _buildYourRank(),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text('لوحة الصدارة', style: AppTextStyles.sectionTitle),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: AppUI.chip(color: AppColors.primarySoft),
          child: Text(
            'هذا الأسبوع',
            style: GoogleFonts.cairo(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildLeaderboard() {
    final students = [
      _StudentData(rank: 1, name: 'أحمد', points: 2450),
      _StudentData(rank: 2, name: 'محمد', points: 2180),
      _StudentData(rank: 3, name: 'يوسف', points: 1920),
      _StudentData(rank: 4, name: 'مالك', points: 1750),
      _StudentData(rank: 5, name: 'أشرف', points: 1580),
    ];

    return Column(
      children: students.map((student) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 1),
          child: _LeaderboardRow(student: student),
        );
      }).toList(),
    );
  }

  Widget _buildYourRank() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(4),
      decoration: AppUI.chip(color: AppColors.primarySoft),
      child: Row(
        children: [
          Container(
            width: 28,
            height: 28,
            decoration: AppUI.chip(color: AppColors.accent),
            child: Center(
              child: Text(
                '#8',
                style: GoogleFonts.cairo(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'ترتيبك',
                  style: GoogleFonts.cairo(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                Text(
                  '1,400 نقطة',
                  style: GoogleFonts.cairo(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.trending_up_rounded, size: 16, color: AppColors.success),
              const SizedBox(width: 2),
              Text(
                '+2',
                style: GoogleFonts.cairo(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: AppColors.success,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StudentData {
  final int rank;
  final String name;
  final int points;

  const _StudentData({
    required this.rank,
    required this.name,
    required this.points,
  });
}

class _LeaderboardRow extends StatelessWidget {
  final _StudentData student;

  const _LeaderboardRow({required this.student});

  @override
  Widget build(BuildContext context) {
    final isTop3 = student.rank <= 3;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: isTop3 ? AppColors.primarySoft : Colors.transparent,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 28,
            child: Center(
              child: Text(
                '#${student.rank}',
                style: GoogleFonts.cairo(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Container(
            width: 28,
            height: 28,
            decoration: AppUI.chip(
              color: isTop3 ? AppColors.accent : AppColors.available,
            ),
            child: Center(
              child: Text(
                student.name.characters.first,
                style: GoogleFonts.cairo(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              student.name,
              style: GoogleFonts.cairo(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          Text(
            '${student.points}',
            style: GoogleFonts.cairo(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
