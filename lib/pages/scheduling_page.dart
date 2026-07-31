import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_colors.dart';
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
  int _currentIndex = 3;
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
      (Icons.headphones_rounded, 'مختبر'),
    ];

    const centerIndex = 2;
    const activeColor = Color(0xFF4EA3FF);
    const inactiveIconColor = Color(0xFF94A3B8);
    const inactiveLabelColor = Color(0xFF94A3B8);

    return Container(
      margin: const EdgeInsets.fromLTRB(20, 0, 20, 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 20,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: List.generate(items.length, (i) {
          if (i == centerIndex) {
            return _buildCenterButton(isSelected: _currentIndex == i);
          }
          final isSelected = _currentIndex == i;
          return GestureDetector(
            onTap: () => setState(() => _currentIndex = i),
            behavior: HitTestBehavior.opaque,
            child: AnimatedScale(
              scale: isSelected ? 1.05 : 1.0,
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeOut,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
                decoration: BoxDecoration(
                  color: isSelected ? const Color(0xFFDCEEFF) : Colors.transparent,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      items[i].$1,
                      size: 22,
                      color: isSelected ? activeColor : inactiveIconColor,
                    ),
                    const SizedBox(height: 4),
                    AnimatedDefaultTextStyle(
                      duration: const Duration(milliseconds: 250),
                      style: GoogleFonts.amiri(
                        fontSize: 10,
                        fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                        color: isSelected ? activeColor : inactiveLabelColor,
                      ),
                      child: Text(items[i].$2),
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildCenterButton({required bool isSelected}) {
    const activeColor = Color(0xFF4EA3FF);
    const inactiveIconColor = Color(0xFF94A3B8);
    const inactiveLabelColor = Color(0xFF94A3B8);
    final color = isSelected ? activeColor : inactiveIconColor;

    return GestureDetector(
      onTap: () => setState(() => _currentIndex = 2),
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        transform: Matrix4.translationValues(0, isSelected ? -12 : -8, 0),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              width: isSelected ? 50 : 44,
              height: isSelected ? 50 : 44,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: isSelected
                      ? [color, color.withValues(alpha: 0.7)]
                      : [inactiveIconColor, inactiveIconColor.withValues(alpha: 0.7)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: color.withValues(alpha: isSelected ? 0.4 : 0.25),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Icon(Icons.emoji_events_rounded, size: 22, color: Colors.white),
            ),
            const SizedBox(height: 3),
            Text(
              'الإنجازات',
              style: GoogleFonts.amiri(
                fontSize: 10,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                color: isSelected ? activeColor : inactiveLabelColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
