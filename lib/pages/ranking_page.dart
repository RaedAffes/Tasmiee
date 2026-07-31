import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/competition_model.dart';
import '../services/competition_service.dart';
import '../theme/app_colors.dart';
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

  List<Color> _getGradient(int colorIndex) => CompetitionColors.gradient(colorIndex);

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
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              if (widget.activeComp != null) ...[
                _buildCompetitionBanner(),
                const SizedBox(height: 32),
              ],
              if (widget.activeComp == null) ...[
                _buildNoActiveBanner(),
                const SizedBox(height: 24),
              ],
              _RankingStream(
                service: _service,
                title: 'ترتيب العارضين',
                subtitle: 'نقطة عن كل ساعة',
                stream: widget.activeComp != null
                    ? _service.getPresenterRanking(competitionId: widget.activeComp!.id)
                    : Stream.value({}),
                accentColor: AppColors.primary,
                userNames: _userNames,
                onNamesNeeded: _loadNames,
              ),
              const SizedBox(height: 24),
              _RankingStream(
                service: _service,
                title: 'ترتيب المسمعين',
                subtitle: 'نقطة عن كل حزب ناجح',
                stream: widget.activeComp != null
                    ? _service.getTesterRanking(competitionId: widget.activeComp!.id)
                    : Stream.value({}),
                accentColor: AppColors.primaryDark,
                userNames: _userNames,
                onNamesNeeded: _loadNames,
              ),
              const SizedBox(height: 32),
              _buildOldCompetitions(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNoActiveBanner() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(24, 40, 24, 32),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.primary.withValues(alpha: 0.08), AppColors.primary.withValues(alpha: 0.02)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.1)),
      ),
      child: Column(
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.primary.withValues(alpha: 0.1),
            ),
            child: Icon(Icons.access_time_rounded, size: 36, color: AppColors.primary.withValues(alpha: 0.6)),
          ),
          const SizedBox(height: 16),
          Text(
            'لا يوجد برنامج تسميع حالي',
            textAlign: TextAlign.center,
            style: GoogleFonts.amiri(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }

  // ── Competitive Banner ──────────────────────────
  Widget _buildCompetitionBanner() {
    final comp = widget.activeComp!;
    final colors = _getGradient(comp.colorIndex);
    final startStr = '${comp.startDate.day}/${comp.startDate.month}/${comp.startDate.year}';
    final endStr = '${comp.endDate.day}/${comp.endDate.month}/${comp.endDate.year}';

    return Container(
      width: double.infinity,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [colors[0], colors[1]],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: colors[0].withValues(alpha: 0.4),
            blurRadius: 30,
            offset: const Offset(0, 12),
          ),
          BoxShadow(
            color: colors[0].withValues(alpha: 0.15),
            blurRadius: 60,
            offset: const Offset(0, 24),
          ),
        ],
      ),
      child: Stack(
        children: [
          // Diagonal speed lines
          Positioned.fill(
            child: CustomPaint(
              painter: _DiagonalStripesPainter(color: Colors.white.withValues(alpha: 0.06)),
            ),
          ),
          // Corner decorative circles
          Positioned(top: -40, left: -40,
            child: Container(width: 120, height: 120,
              decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white.withValues(alpha: 0.05)))),
          Positioned(bottom: -30, right: -30,
            child: Container(width: 100, height: 100,
              decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white.withValues(alpha: 0.04)))),
          // Content
          Center(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 28, 24, 28),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // Trophy with glow
                  Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withValues(alpha: 0.15),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.white.withValues(alpha: 0.2),
                          blurRadius: 24,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                    child: Center(
                      child: Icon(Icons.emoji_events_rounded, size: 42, color: Colors.white),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    comp.title,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.amiri(
                      fontSize: 30,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                      height: 1.3,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.calendar_today_rounded, size: 15, color: Colors.white.withValues(alpha: 0.85)),
                          const SizedBox(width: 8),
                          Text(
                            '$startStr — $endStr',
                            textAlign: TextAlign.center,
                            style: GoogleFonts.inter(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: Colors.white.withValues(alpha: 0.85),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Old Competitions as League Badges ────────────────
  Widget _buildOldCompetitions() {
    return StreamBuilder<List<CompetitionModel>>(
      stream: widget.compService.listenCompetitions(),
      builder: (context, compSnap) {
        final allComps = compSnap.data ?? [];
        final oldComps = allComps.where((c) => !c.isActive).toList();
        if (oldComps.isEmpty) return const SizedBox.shrink();

        return StreamBuilder<List<RankingSnapshot>>(
          stream: widget.compService.listenRankingsHistory(),
          builder: (context, rankSnap) {
            final history = rankSnap.data ?? [];
            final historyByCompId = <String, RankingSnapshot>{};
            for (final h in history) {
              historyByCompId.putIfAbsent(h.competitionId, () => h);
            }

            return Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text(
                  oldComps.length > 1 ? 'مسابقات سابقة' : 'مسابقة سابقة',
                  style: GoogleFonts.amiri(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 12),
                ...oldComps.map((comp) {
                  final snapshot = historyByCompId[comp.id];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: _LeagueBadge(
                      competition: comp,
                      snapshot: snapshot,
                      gradientColors: _getGradient(comp.colorIndex),
                      userNames: _userNames,
                      onNamesNeeded: _loadNames,
                    ),
                  );
                }),
              ],
            );
          },
        );
      },
    );
  }
}

// ── League Badge Widget ────────────────────────────────

class _LeagueBadge extends StatefulWidget {
  final CompetitionModel competition;
  final RankingSnapshot? snapshot;
  final List<Color> gradientColors;
  final Map<String, String> userNames;
  final void Function(List<String>) onNamesNeeded;

  const _LeagueBadge({
    required this.competition,
    required this.snapshot,
    required this.gradientColors,
    required this.userNames,
    required this.onNamesNeeded,
  });

  @override
  State<_LeagueBadge> createState() => _LeagueBadgeState();
}

class _LeagueBadgeState extends State<_LeagueBadge> with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    )..repeat(reverse: true);
    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.03).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  String _formatDate(DateTime dt) => '${dt.day}/${dt.month}/${dt.year}';

  @override
  Widget build(BuildContext context) {
    final comp = widget.competition;
    final colors = widget.gradientColors;
    final startStr = _formatDate(comp.startDate);
    final endStr = _formatDate(comp.endDate);
    final hasRanking = widget.snapshot != null;

    return AnimatedBuilder(
      animation: _pulseAnimation,
      builder: (context, child) {
        return Transform.scale(
          scale: hasRanking ? _pulseAnimation.value : 1.0,
          child: child,
        );
      },
      child: GestureDetector(
        onTap: hasRanking ? () => _showHistoryDialog(context) : null,
        child: Container(
          width: double.infinity,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [colors[0], colors[1]],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: colors[0].withValues(alpha: 0.35),
                blurRadius: 24,
                offset: const Offset(0, 10),
              ),
              BoxShadow(
                color: colors[0].withValues(alpha: 0.12),
                blurRadius: 48,
                offset: const Offset(0, 20),
              ),
            ],
          ),
          child: Stack(
            children: [
              // Decorative circles
              Positioned(
                top: -30,
                right: -30,
                child: Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withValues(alpha: 0.06),
                  ),
                ),
              ),
              Positioned(
                bottom: -20,
                left: -20,
                child: Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withValues(alpha: 0.04),
                  ),
                ),
              ),
              Center(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 32, 24, 28),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      // Trophy icon with glow
                      Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withValues(alpha: 0.2),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.white.withValues(alpha: 0.15),
                              blurRadius: 20,
                              spreadRadius: 2,
                            ),
                          ],
                        ),
                        child: Center(
                          child: Icon(
                            Icons.emoji_events_rounded,
                            size: 40,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      // Competition title - large
                      Text(
                        comp.title,
                        textAlign: TextAlign.center,
                        style: GoogleFonts.amiri(
                          fontSize: 26,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                          height: 1.3,
                        ),
                      ),
                      const SizedBox(height: 12),
                      // Date badge
                      Center(
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.calendar_today_rounded, size: 14, color: Colors.white.withValues(alpha: 0.9)),
                              const SizedBox(width: 8),
                              Text(
                                '$startStr — $endStr',
                                textAlign: TextAlign.center,
                                style: GoogleFonts.inter(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white.withValues(alpha: 0.9),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      if (hasRanking) ...[
                        const SizedBox(height: 16),
                        Center(
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.visibility_rounded, size: 14, color: Colors.white.withValues(alpha: 0.8)),
                                const SizedBox(width: 6),
                                Text(
                                  'اضغط لعرض التصنيف',
                                  textAlign: TextAlign.center,
                                  style: GoogleFonts.amiri(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.white.withValues(alpha: 0.8),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ],
                ),
              ),
            ),
          ],
        ),
      ),
      ),
    );
  }

  void _showHistoryDialog(BuildContext context) {
    final snapshot = widget.snapshot;
    if (snapshot == null) return;

    final allUids = [
      ...snapshot.presenterRanking.keys,
      ...snapshot.testerRanking.keys,
    ];
    widget.onNamesNeeded(allUids);

    final colors = widget.gradientColors;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => Container(
        height: MediaQuery.of(context).size.height * 0.8,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [colors[0].withValues(alpha: 0.04), AppColors.background],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Center(
                  child: Container(
                    width: 40, height: 4,
                    margin: const EdgeInsets.only(bottom: 16),
                    decoration: BoxDecoration(
                      color: colors[0].withValues(alpha: 0.3),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                Center(
                  child: Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(colors: colors, begin: Alignment.topLeft, end: Alignment.bottomRight),
                    ),
                    child: const Center(
                      child: Icon(Icons.emoji_events_rounded, size: 32, color: Colors.white),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  snapshot.competitionTitle,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.amiri(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${_formatDate(snapshot.startDate)} — ${_formatDate(snapshot.endDate)}',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 24),
                _RankingPodium(
                  data: snapshot.presenterRanking,
                  title: 'ترتيب العارضين',
                  subtitle: '',
                  accentColor: colors[0],
                  userNames: widget.userNames,
                ),
                const SizedBox(height: 20),
                _RankingPodium(
                  data: snapshot.testerRanking,
                  title: 'ترتيب المسمعين',
                  subtitle: '',
                  accentColor: colors[0].withValues(alpha: 0.8),
                  userNames: widget.userNames,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ── Shared ranking stream widget ─────────────────────────

class _RankingStream extends StatefulWidget {
  final FirestoreService service;
  final String title;
  final String subtitle;
  final Stream<Map<String, int>> stream;
  final Color accentColor;
  final Map<String, String> userNames;
  final void Function(List<String>) onNamesNeeded;

  const _RankingStream({
    required this.service,
    required this.title,
    required this.subtitle,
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
        if (data.isNotEmpty) {
          final sorted = data.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
          widget.onNamesNeeded(sorted.map((e) => e.key).toList());
        }

        return _RankingPodium(
          data: data,
          title: widget.title,
          subtitle: widget.subtitle,
          accentColor: widget.accentColor,
          userNames: widget.userNames,
        );
      },
    );
  }
}

// ── Reusable podium widget ───────────────────────────────

class _RankingPodium extends StatelessWidget {
  final Map<String, int> data;
  final String title;
  final String subtitle;
  final Color accentColor;
  final Map<String, String> userNames;

  const _RankingPodium({
    required this.data,
    required this.title,
    required this.subtitle,
    required this.accentColor,
    required this.userNames,
  });

  @override
  Widget build(BuildContext context) {
    final sorted = data.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    final maxVal = sorted.isNotEmpty ? sorted.first.value : 0;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: accentColor.withValues(alpha: 0.08),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 14),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [accentColor.withValues(alpha: 0.08), accentColor.withValues(alpha: 0.02)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            ),
            child: Center(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(title, textAlign: TextAlign.center, style: GoogleFonts.amiri(
                    fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                  const SizedBox(height: 1),
                  Text(subtitle, style: GoogleFonts.inter(
                    fontSize: 11, fontWeight: FontWeight.w400, color: AppColors.textSecondary)),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 8, 8, 8),
            child: SizedBox(
              height: 240,
              child: sorted.isNotEmpty
                  ? ListView.builder(
                      scrollDirection: Axis.horizontal,
                      reverse: true,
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
                    )
                  : Center(
                      child: Text('بانتظار بدء التسجيل', style: GoogleFonts.amiri(
                        fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textSecondary)),
                    ),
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

class _DiagonalStripesPainter extends CustomPainter {
  final Color color;

  _DiagonalStripesPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.5;
    const spacing = 28.0;
    final angle = 0.4;
    final extended = size.width + size.height;
    double start = -extended;
    while (start < extended) {
      final x = start;
      final y = start * angle;
      canvas.drawLine(
        Offset(x, y),
        Offset(x + size.height * 0.3, y + size.height * 0.3),
        paint,
      );
      start += spacing;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
