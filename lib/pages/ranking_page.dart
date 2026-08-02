import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/competition_model.dart';
import '../services/competition_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_ui.dart';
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
  final Set<String> _existingUids = {};
  StreamSubscription<Set<String>>? _usersSub;

  void _loadNames(List<String> uids) async {
    final uniq = uids.toSet().where((u) => !_userNames.containsKey(u)).toList();
    if (uniq.isEmpty) return;
    final names = await _service.getUserNames(uniq);
    if (mounted) setState(() => _userNames.addAll(names));
  }

  @override
  void initState() {
    super.initState();
    _usersSub = _service.listenExistingUserIds().listen((ids) {
      if (mounted) {
        setState(() {
          _existingUids
            ..clear()
            ..addAll(ids);
        });
      }
    });
  }

  @override
  void dispose() {
    _usersSub?.cancel();
    super.dispose();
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
                existingUids: _existingUids,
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
                existingUids: _existingUids,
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
      padding: const EdgeInsets.fromLTRB(24, 32, 24, 28),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border, width: AppUI.borderWidth),
        boxShadow: [AppUI.hardShadow(offset: const Offset(5, 5))],
      ),
      child: Column(
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: AppColors.primarySoft,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.border, width: AppUI.borderWidth),
            ),
            child: const Icon(Icons.access_time_rounded, size: 36, color: AppColors.primaryDark),
          ),
          const SizedBox(height: 16),
          Text(
            'لا يوجد برنامج تسميع حالي',
            textAlign: TextAlign.center,
            style: GoogleFonts.cairo(
              fontSize: 22,
              fontWeight: FontWeight.w800,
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
    final startStr = '${comp.startDate.day}/${comp.startDate.month}/${comp.startDate.year}';
    final endStr = '${comp.endDate.day}/${comp.endDate.month}/${comp.endDate.year}';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(24, 28, 24, 28),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.border, width: AppUI.borderWidth),
        boxShadow: [AppUI.hardShadow(offset: const Offset(6, 6))],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.border, width: AppUI.borderWidth),
              boxShadow: [AppUI.hardShadow(offset: const Offset(3, 3))],
            ),
            child: const Icon(Icons.emoji_events_rounded, size: 42, color: AppColors.primary),
          ),
          const SizedBox(height: 18),
          Text(
            comp.title,
            textAlign: TextAlign.center,
            style: GoogleFonts.cairo(
              fontSize: 30,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
              height: 1.3,
            ),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.border, width: AppUI.borderWidth),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.calendar_today_rounded, size: 15, color: AppColors.textPrimary),
                const SizedBox(width: 8),
                Text(
                  '$startStr — $endStr',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.cairo(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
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
                AppUI.sectionHeader(
                  oldComps.length > 1 ? 'مسابقات سابقة' : 'مسابقة سابقة',
                ),
                const SizedBox(height: 12),
                ...oldComps.map((comp) {
                  final snapshot = historyByCompId[comp.id];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: _LeagueBadge(
                      competition: comp,
                      snapshot: snapshot,
                      userNames: _userNames,
                      existingUids: _existingUids,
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

class _LeagueBadge extends StatelessWidget {
  final CompetitionModel competition;
  final RankingSnapshot? snapshot;
  final Map<String, String> userNames;
  final Set<String> existingUids;
  final void Function(List<String>) onNamesNeeded;

  const _LeagueBadge({
    required this.competition,
    required this.snapshot,
    required this.userNames,
    required this.existingUids,
    required this.onNamesNeeded,
  });

  String _formatDate(DateTime dt) => '${dt.day}/${dt.month}/${dt.year}';

  @override
  Widget build(BuildContext context) {
    final comp = competition;
    final startStr = _formatDate(comp.startDate);
    final endStr = _formatDate(comp.endDate);
    final hasRanking = snapshot != null;

    return GestureDetector(
      onTap: hasRanking ? () => _showHistoryDialog(context) : null,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(24, 32, 24, 28),
        decoration: BoxDecoration(
          color: AppColors.primary,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.border, width: AppUI.borderWidth),
          boxShadow: [AppUI.hardShadow(offset: const Offset(5, 5))],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppColors.border, width: AppUI.borderWidth),
              ),
              child: Icon(Icons.emoji_events_rounded, size: 36, color: AppColors.primary),
            ),
            const SizedBox(height: 20),
            Text(
              comp.title,
              textAlign: TextAlign.center,
              style: GoogleFonts.cairo(
                fontSize: 24,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
                height: 1.3,
              ),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.border, width: AppUI.borderWidth),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.calendar_today_rounded, size: 14, color: AppColors.textPrimary),
                  const SizedBox(width: 8),
                  Text(
                    '$startStr — $endStr',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.cairo(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
            if (hasRanking) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.border, width: AppUI.borderWidth),
                  boxShadow: [AppUI.hardShadow(offset: const Offset(2, 2))],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.visibility_rounded, size: 14, color: AppColors.onInk),
                    const SizedBox(width: 6),
                    Text(
                      'اضغط لعرض التصنيف',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.cairo(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppColors.onInk,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  void _showHistoryDialog(BuildContext context) {
    final snapshot = this.snapshot;
    if (snapshot == null) return;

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
        height: MediaQuery.of(context).size.height * 0.8,
        decoration: const BoxDecoration(
          color: AppColors.border,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Container(
          decoration: const BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
          ),
          child: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.border, width: AppUI.borderWidth),
                      boxShadow: [AppUI.hardShadow(offset: const Offset(3, 3))],
                    ),
                    child: const Icon(Icons.emoji_events_rounded, size: 32, color: AppColors.surface),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    snapshot.competitionTitle,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.cairo(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${_formatDate(snapshot.startDate)} — ${_formatDate(snapshot.endDate)}',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.cairo(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 24),
                  _RankingPodium(
                    data: snapshot.presenterRanking,
                    title: 'ترتيب العارضين',
                    subtitle: '',
                    accentColor: AppColors.primary,
                    userNames: userNames,
                    existingUids: existingUids,
                  ),
                  const SizedBox(height: 20),
                  _RankingPodium(
                    data: snapshot.testerRanking,
                    title: 'ترتيب المسمعين',
                    subtitle: '',
                    accentColor: AppColors.primaryDark,
                    userNames: userNames,
                    existingUids: existingUids,
                  ),
                ],
              ),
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
  final Set<String> existingUids;
  final void Function(List<String>) onNamesNeeded;

  const _RankingStream({
    required this.service,
    required this.title,
    required this.subtitle,
    required this.stream,
    required this.accentColor,
    required this.userNames,
    required this.existingUids,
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
        final entries = sortedRankingEntries(data, widget.existingUids);
        if (entries.isNotEmpty) {
          widget.onNamesNeeded(entries.map((e) => e.key).toList());
        }

        return _RankingPodium(
          data: data,
          title: widget.title,
          subtitle: widget.subtitle,
          accentColor: widget.accentColor,
          userNames: widget.userNames,
          existingUids: widget.existingUids,
        );
      },
    );
  }
}

/// Sorted ranking entries, dropping members whose account no longer exists
/// and members with zero points (they only appear once they earn at least 1).
List<MapEntry<String, int>> sortedRankingEntries(Map<String, int> data, Set<String> existingUids) {
  final sorted = data.entries.where((e) => e.value > 0).toList()..sort((a, b) => b.value.compareTo(a.value));
  if (existingUids.isEmpty) return sorted;
  return sorted.where((e) => existingUids.contains(e.key)).toList();
}

// ── Reusable podium widget ───────────────────────────────

class _RankingPodium extends StatelessWidget {
  final Map<String, int> data;
  final String title;
  final String subtitle;
  final Color accentColor;
  final Map<String, String> userNames;
  final Set<String> existingUids;

  const _RankingPodium({
    required this.data,
    required this.title,
    required this.subtitle,
    required this.accentColor,
    required this.userNames,
    required this.existingUids,
  });

  @override
  Widget build(BuildContext context) {
    final sorted = sortedRankingEntries(data, existingUids);
    final grouped = <_RankGroup>[];
    var running = 0;
    for (final entry in sorted) {
      if (grouped.isNotEmpty && grouped.last.members.first.value == entry.value) {
        grouped.last.members.add(entry);
      } else {
        grouped.add(_RankGroup(rank: running + 1, members: [entry]));
      }
      running++;
    }
    final maxVal = sorted.isNotEmpty ? sorted.first.value : 0;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border, width: AppUI.borderWidth),
        boxShadow: [AppUI.hardShadow(offset: const Offset(4, 4))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 14),
            decoration: const BoxDecoration(
              border: Border(
                bottom: BorderSide(color: AppColors.borderLight, width: AppUI.borderWidth),
              ),
            ),
            child: Center(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(title, textAlign: TextAlign.center, style: GoogleFonts.cairo(
                    fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                  const SizedBox(height: 1),
                  Text(subtitle, style: GoogleFonts.cairo(
                    fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textSecondary)),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 8, 8, 8),
            child: SizedBox(
              height: 300,
              child: grouped.isNotEmpty
                  ? ListView.builder(
                      scrollDirection: Axis.horizontal,
                      reverse: true,
                      itemCount: grouped.length,
                      itemBuilder: (context, i) {
                        final group = grouped[i];
                        return SizedBox(
                          width: group.rank == 1 ? 124 : 108,
                          height: 280,
                          child: _buildPodiumGroup(group, maxVal),
                        );
                      },
                    )
                  : Center(
                      child: Text('بالانتظار بدء التسجيل', style: GoogleFonts.cairo(
                        fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textSecondary)),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPodiumGroup(_RankGroup group, int maxVal) {
    final rank = group.rank;
    final members = group.members;
    final color = rank == 1
        ? AppColors.gold
        : rank == 2
            ? AppColors.silver
            : rank == 3
                ? AppColors.bronze
                : accentColor;
    final tileTextColor = color == AppColors.gold ||
            color == AppColors.silver ||
            color == AppColors.bronze
        ? AppColors.textPrimary
        : color == AppColors.primary
            ? AppColors.textPrimary
            : color == AppColors.textSecondary
                ? AppColors.onInk
                : AppColors.onPrimaryDark;
    final isTop = rank == 1;
    final cardWidth = isTop ? 124.0 : 108.0;
    final chipWidth = cardWidth - 12;
    final barCap = (190 - members.length * 26).clamp(28.0, 120.0).toDouble();
    final barFraction = maxVal > 0 ? members.first.value / maxVal : 0.0;
    final barHeight = (10 + barFraction * (barCap - 10)).clamp(10.0, barCap).toDouble();

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: isTop ? 6 : 4),
      child: Column(
        children: [
          if (isTop)
            const Padding(
              padding: EdgeInsets.only(bottom: 4),
              child: Icon(Icons.emoji_events_rounded, size: 22, color: AppColors.gold),
            ),
          const Spacer(),
          ...members.map((m) => _buildMemberChip(
                m,
                chipColor: color,
                textColor: tileTextColor,
                width: chipWidth,
              )),
          const SizedBox(height: 6),
          SizedBox(
            height: barHeight,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 600),
              width: 44,
              decoration: BoxDecoration(
                color: color,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
                border: Border.all(color: AppColors.border, width: AppUI.borderWidth),
              ),
              child: Center(
                child: Text('${members.first.value}',
                  style: GoogleFonts.cairo(fontSize: 13, fontWeight: FontWeight.w800, color: tileTextColor)),
              ),
            ),
          ),
          const SizedBox(height: 4),
          if (isTop)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
              decoration: BoxDecoration(
                color: AppColors.primarySoft,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.border, width: AppUI.borderWidth),
              ),
              child: Text('الأول', style: GoogleFonts.cairo(
                fontSize: 11, fontWeight: FontWeight.w800, color: AppColors.primaryDark)),
            )
          else
            Text('#$rank', style: GoogleFonts.cairo(
              fontSize: 11, fontWeight: FontWeight.w800, color: AppColors.textSecondary)),
          const SizedBox(height: 6),
        ],
      ),
    );
  }

  Widget _buildMemberChip(
    MapEntry<String, int> m, {
    required Color chipColor,
    required Color textColor,
    required double width,
  }) {
    final name = userNames[m.key] ?? m.key;
    return Container(
      width: width,
      margin: const EdgeInsets.only(bottom: 4),
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
      decoration: BoxDecoration(
        color: chipColor,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.border, width: AppUI.borderWidth),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 20, height: 20,
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: AppColors.border, width: 1.5),
            ),
            child: Center(
              child: Text(name.isNotEmpty ? name[0].toUpperCase() : '?',
                style: GoogleFonts.cairo(fontSize: 10, fontWeight: FontWeight.w800, color: AppColors.textPrimary)),
            ),
          ),
          const SizedBox(width: 5),
          Flexible(
            child: Text(name, maxLines: 1, overflow: TextOverflow.ellipsis,
              style: GoogleFonts.cairo(fontSize: 10, fontWeight: FontWeight.w700, color: textColor)),
          ),
        ],
      ),
    );
  }
}

/// A set of members sharing the same score and therefore the same rank.
class _RankGroup {
  final int rank;
  final List<MapEntry<String, int>> members;

  const _RankGroup({required this.rank, required this.members});
}
