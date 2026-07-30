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
    });

    _compService.listenActiveCompetition().listen((comp) {
      if (comp != null && !_endingCompetitions.contains(comp.id)) {
        if (comp.endDate.isBefore(DateTime.now())) {
          _endingCompetitions.add(comp.id);
          _compService.endCompetitionAndSaveRanking(comp.id);
          if (mounted) setState(() => _activeComp = null);
          return;
        }
      }
      if (mounted) setState(() => _activeComp = comp);
    });

    _compService.listenTitle().listen((t) {
      if (mounted) setState(() => _appTitle = t);
    });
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
          TesterMode(
            activeComp: _activeComp,
            weekStart: _weekStart,
            onWeekChanged: (w) => setState(() => _weekStart = w),
          ),
          PresenterMode(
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
      (Icons.school_rounded, 'مختبر'),
      (Icons.emoji_people_rounded, 'عارض'),
    ];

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
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: List.generate(items.length, (i) {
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
}
