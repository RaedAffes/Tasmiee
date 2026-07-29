import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/competition_model.dart';
import '../services/competition_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../services/firestore_service.dart';

class RankingPage extends StatefulWidget {
  final CompetitionModel? activeComp;
  final CompetitionService compService;

  const RankingPage({
    super.key,
    required this.activeComp,
    required this.compService,
  });

  @override
  State<RankingPage> createState() => _RankingPageState();
}

class _RankingPageState extends State<RankingPage> with TickerProviderStateMixin {
  final _service = FirestoreService();
  final Map<String, String> _userNames = {};

  void _loadNames(List<String> uids) async {
    final uniq = uids.toSet().where((u) => !_userNames.containsKey(u)).toList();
    if (uniq.isEmpty) return;
    final names = await _service.getUserNames(uniq);
    if (mounted) setState(() => _userNames.addAll(names));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text('الترتيب', style: AppTextStyles.pageTitle),
                  const Spacer(),
                  _buildFilterChip('هذا الأسبوع'),
                ],
              ),
              const SizedBox(height: 8),
              Text('منافسة المواعيد بين الأصدقاء',
                style: GoogleFonts.amiri(fontSize: 14, color: AppColors.textSecondary)),
              const SizedBox(height: 24),
              _RankingStream(
                service: _service,
                title: 'ترتيب العارضين',
                subtitle: 'أكثر من عرض موعداً',
                icon: Icons.present_to_all_rounded,
                stream: _service.getPresenterRanking(competitionId: widget.activeComp?.id),
                accentColor: AppColors.primary,
                userNames: _userNames,
                onNamesNeeded: _loadNames,
              ),
              const SizedBox(height: 24),
              _RankingStream(
                service: _service,
                title: 'ترتيب المسمعين',
                subtitle: 'أكثر من حضر موعداً',
                icon: Icons.event_available_rounded,
                stream: _service.getTesterRanking(competitionId: widget.activeComp?.id),
                accentColor: AppColors.primaryDark,
                userNames: _userNames,
                onNamesNeeded: _loadNames,
              ),
              const SizedBox(height: 32),
              _buildPreviousRankings(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFilterChip(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.primaryLight,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.date_range_rounded, size: 14, color: AppColors.primary),
          const SizedBox(width: 6),
          Text(label, style: GoogleFonts.amiri(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.primary)),
        ],
      ),
    );
  }

  Widget _buildPreviousRankings() {
    return StreamBuilder<List<RankingSnapshot>>(
      stream: widget.compService.listenRankingsHistory(),
      builder: (context, snapshot) {
        final list = snapshot.data ?? [];
        if (list.isEmpty) return const SizedBox.shrink();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('السابقات', style: GoogleFonts.amiri(
              fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
            const SizedBox(height: 12),
            ...list.map((snap) => _HistoryCard(
              snapshot: snap,
              userNames: _userNames,
              onNamesNeeded: _loadNames,
            )),
          ],
        );
      },
    );
  }
}

// ── History card widget ──────────────────────────────────────────

class _HistoryCard extends StatelessWidget {
  final RankingSnapshot snapshot;
  final Map<String, String> userNames;
  final void Function(List<String>) onNamesNeeded;

  const _HistoryCard({
    required this.snapshot,
    required this.userNames,
    required this.onNamesNeeded,
  });

  String _formatDate(DateTime dt) => '${dt.day}/${dt.month}';

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        onTap: () => _showHistoryDialog(context),
        borderRadius: BorderRadius.circular(16),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.primary.withValues(alpha: 0.12)),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.primaryLight,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(Icons.history_rounded, color: AppColors.primary, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(snapshot.competitionTitle, style: GoogleFonts.amiri(
                      fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                    const SizedBox(height: 2),
                    Text(
                      '${_formatDate(snapshot.startDate)} - ${_formatDate(snapshot.endDate)}',
                      style: GoogleFonts.inter(
                        fontSize: 12, color: AppColors.textSecondary),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_left_rounded, color: AppColors.textSecondary),
            ],
          ),
        ),
      ),
    );
  }

  void _showHistoryDialog(BuildContext context) {
    final allUids = [
      ...snapshot.presenterRanking.keys,
      ...snapshot.testerRanking.keys,
    ];
    onNamesNeeded(allUids);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => Container(
        height: MediaQuery.of(context).size.height * 0.75,
        decoration: const BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40, height: 4,
                    margin: const EdgeInsets.only(bottom: 16),
                    decoration: BoxDecoration(
                      color: AppColors.textSecondary.withValues(alpha: 0.3),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                Text(snapshot.competitionTitle, style: GoogleFonts.amiri(
                  fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                const SizedBox(height: 20),
                _RankingPodium(
                  data: snapshot.presenterRanking,
                  title: 'ترتيب العارضين',
                  subtitle: 'أكثر من عرض موعداً',
                  icon: Icons.present_to_all_rounded,
                  accentColor: AppColors.primary,
                  userNames: userNames,
                ),
                const SizedBox(height: 20),
                _RankingPodium(
                  data: snapshot.testerRanking,
                  title: 'ترتيب المسمعين',
                  subtitle: 'أكثر من حضر موعداً',
                  icon: Icons.event_available_rounded,
                  accentColor: AppColors.primaryDark,
                  userNames: userNames,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ── Shared ranking stream widget ─────────────────────────────────

class _RankingStream extends StatefulWidget {
  final FirestoreService service;
  final String title;
  final String subtitle;
  final IconData icon;
  final Stream<Map<String, int>> stream;
  final Color accentColor;
  final Map<String, String> userNames;
  final void Function(List<String>) onNamesNeeded;

  const _RankingStream({
    required this.service,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.stream,
    required this.accentColor,
    required this.userNames,
    required this.onNamesNeeded,
  });

  @override
  State<_RankingStream> createState() => _RankingStreamState();
}

class _RankingStreamState extends State<_RankingStream> {
  @override
  Widget build(BuildContext context) {
    return StreamBuilder<Map<String, int>>(
      stream: widget.stream,
      builder: (context, snapshot) {
        final data = snapshot.data ?? {};
        if (data.isEmpty) return _buildEmpty();

        final sorted = data.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
        widget.onNamesNeeded(sorted.map((e) => e.key).toList());

        return _RankingPodium(
          data: data,
          title: widget.title,
          subtitle: widget.subtitle,
          icon: widget.icon,
          accentColor: widget.accentColor,
          userNames: widget.userNames,
        );
      },
    );
  }

  Widget _buildEmpty() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border.withValues(alpha: 0.3)),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: widget.accentColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(widget.icon, size: 20, color: widget.accentColor.withValues(alpha: 0.5)),
              ),
              const SizedBox(width: 10),
              Text(widget.title, style: GoogleFonts.amiri(
                fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.textSecondary)),
            ],
          ),
          const SizedBox(height: 12),
          Text('لا توجد مواعيد مؤكدة بعد', style: GoogleFonts.amiri(
            fontSize: 13, color: AppColors.textSecondary)),
        ],
      ),
    );
  }
}

// ── Reusable podium widget ───────────────────────────────────────

class _RankingPodium extends StatelessWidget {
  final Map<String, int> data;
  final String title;
  final String subtitle;
  final IconData icon;
  final Color accentColor;
  final Map<String, String> userNames;

  const _RankingPodium({
    required this.data,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.accentColor,
    required this.userNames,
  });

  @override
  Widget build(BuildContext context) {
    if (data.isEmpty) return const SizedBox.shrink();

    final sorted = data.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    final maxVal = sorted.first.value;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [accentColor.withValues(alpha: 0.06), AppColors.surface],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: accentColor.withValues(alpha: 0.12)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: accentColor.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(icon, size: 16, color: accentColor),
                  ),
                  const SizedBox(width: 10),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: GoogleFonts.amiri(
                        fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                      Text(subtitle, style: GoogleFonts.inter(
                        fontSize: 11, fontWeight: FontWeight.w500, color: AppColors.textSecondary)),
                    ],
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 240,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: sorted.length,
              itemBuilder: (context, i) {
                final rank = i + 1;
                final scale = rank == 1 ? 1.0 : rank == 2 ? 0.8 : rank == 3 ? 0.7 : 0.55;
                return SizedBox(
                  width: rank == 1 ? 76 : 64,
                  height: 220,
                  child: _buildPodiumCard(sorted[i], rank, maxVal, scale),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPodiumCard(MapEntry<String, int> entry, int rank, int maxVal, double scale) {
    final color = rank <= 3
        ? [AppColors.gold, AppColors.silver, AppColors.bronze][rank - 1]
        : AppColors.textSecondary;
    final name = userNames[entry.key] ?? entry.key;
    final barFraction = maxVal > 0 ? (entry.value / maxVal) * scale : 0.0;
    final barHeight = max(36.0, barFraction * 90).clamp(20.0, 120.0);
    final isTop = rank == 1;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: isTop ? 6 : 4),
      child: Column(
        children: [
          if (isTop) Text('🏆', style: TextStyle(fontSize: 24)),
          const Spacer(),
          Container(
            width: isTop ? 44 : 40, height: isTop ? 44 : 40,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [color.withValues(alpha: 0.3), color.withValues(alpha: 0.1)],
              ),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: color.withValues(alpha: 0.4), width: 2),
              boxShadow: isTop ? [
                BoxShadow(color: color.withValues(alpha: 0.3), blurRadius: 16, offset: const Offset(0, 4)),
              ] : null,
            ),
            child: Center(
              child: Text(name.isNotEmpty ? name[0].toUpperCase() : '?',
                style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.w800, color: color)),
            ),
          ),
          const SizedBox(height: 4),
          Text(name, textAlign: TextAlign.center, maxLines: 1, overflow: TextOverflow.ellipsis,
            style: GoogleFonts.amiri(fontSize: isTop ? 13 : 11, fontWeight: FontWeight.w700,
              color: AppColors.textPrimary)),
          const SizedBox(height: 2),
          SizedBox(
            height: barHeight,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 600),
              width: 40,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.bottomCenter, end: Alignment.topCenter,
                  colors: [color, color.withValues(alpha: 0.4)],
                ),
                borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
                boxShadow: isTop ? [
                  BoxShadow(color: color.withValues(alpha: 0.3), blurRadius: 8),
                ] : null,
              ),
              child: Center(
                child: Text('${entry.value}',
                  style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w800, color: Colors.white)),
              ),
            ),
          ),
          const SizedBox(height: 4),
          if (isTop)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
              decoration: BoxDecoration(
                color: AppColors.gold.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text('الأول', style: GoogleFonts.amiri(
                fontSize: 10, fontWeight: FontWeight.w700, color: AppColors.gold)),
            )
          else
            Text('#$rank', style: GoogleFonts.inter(
              fontSize: 10, fontWeight: FontWeight.w700, color: color)),
          const SizedBox(height: 6),
        ],
      ),
    );
  }
}
