import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_colors.dart';
import '../theme/app_ui.dart';
import '../models/competition_model.dart';
import '../services/competition_service.dart';
import 'presenter_mode.dart';
import 'tester_mode.dart';
import 'ranking_page.dart';
import 'account_page.dart';
import 'achievements_page.dart';

class SchedulingPage extends StatefulWidget {
  const SchedulingPage({super.key});

  @override
  State<SchedulingPage> createState() => _SchedulingPageState();
}

class _SchedulingPageState extends State<SchedulingPage> {
  int _currentIndex = 4;
  final _auth = FirebaseAuth.instance;
  final _compService = CompetitionService();
  bool _isAdmin = false;
  CompetitionModel? _activeComp;
  String? _appTitle;
  late DateTime _weekStart;
  final Set<String> _endingCompetitions = {};

  @override
  void initState() {
    super.initState();
    _weekStart = _getWeekStart(DateTime.now());
    _loadData();
  }

  DateTime _getWeekStart(DateTime date) {
    final d = date.toUtc();
    final weekday = d.weekday;
    return DateTime.utc(d.year, d.month, d.day - (weekday - 1));
  }

  void _loadData() {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return;

    _compService.migrateRoles();

    _compService.listenIsAdmin(uid).listen((admin) {
      if (mounted) setState(() => _isAdmin = admin);
    }).onError((_, __) {});

    _compService.listenActiveCompetition().listen((comp) async {
      if (comp != null && !_endingCompetitions.contains(comp.id)) {
        if (comp.endDate.isBefore(DateTime.now())) {
          _endingCompetitions.add(comp.id);
          try {
            await _compService.endCompetitionAndSaveRanking(comp.id);
          } catch (_) {
            _endingCompetitions.remove(comp.id);
            return;
          }
          if (mounted) setState(() => _activeComp = null);
          return;
        }
      }
      if (mounted) setState(() => _activeComp = comp);
    }).onError((_, __) {});

    _compService.listenTitle().listen((t) {
      if (mounted) setState(() => _appTitle = t);
    }).onError((_, __) {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: IndexedStack(
        index: _currentIndex,
        children: [
            AccountPage(
              isAdmin: _isAdmin,
              activeComp: _activeComp,
              compService: _compService,
              appTitle: _appTitle,
            ),
            RankingPage(activeComp: _activeComp, compService: _compService),
            AchievementsPage(activeComp: _activeComp, compService: _compService),
            PresenterMode(
              activeComp: _activeComp,
              weekStart: _weekStart,
              onWeekChanged: (w) => setState(() => _weekStart = w),
            ),
            TesterMode(
              activeComp: _activeComp,
              weekStart: _weekStart,
              onWeekChanged: (w) => setState(() => _weekStart = w),
            ),
          ],
        ),
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  Widget _buildBottomNav() {
    final items = [
      (Icons.person_rounded, 'الحساب'),
      (Icons.leaderboard_rounded, 'الترتيب'),
      (Icons.emoji_events_rounded, 'الإنجازات'),
      (Icons.school_rounded, 'عارض'),
      (Icons.headphones_rounded, 'مسمع'),
    ];

    const inactiveColor = Color(0xFF8A8072);

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      padding: const EdgeInsets.all(6),
      decoration: AppUI.card(radius: 16, shadowOffset: const Offset(0, 4)),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: List.generate(items.length, (i) {
          final isSelected = _currentIndex == i;
          return GestureDetector(
            onTap: () => setState(() => _currentIndex = i),
            behavior: HitTestBehavior.opaque,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: AppUI.chip(
                color: isSelected ? AppColors.primary : Colors.transparent,
                borderColor: isSelected ? AppColors.border : Colors.transparent,
                radius: 12,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    items[i].$1,
                    size: 22,
                    color: isSelected ? AppColors.textPrimary : inactiveColor,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    items[i].$2,
                    style: GoogleFonts.cairo(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: isSelected ? AppColors.textPrimary : AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }
}
