import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_colors.dart';
import '../theme/app_ui.dart';
import '../models/competition_model.dart';
import '../services/competition_service.dart';
import 'unified_schedule_page.dart';
import 'ranking_page.dart';
import 'account_page.dart';
import 'achievements_page.dart';
import '../services/pending_evaluations_controller.dart';

class SchedulingPage extends StatefulWidget {
  const SchedulingPage({super.key});

  @override
  State<SchedulingPage> createState() => _SchedulingPageState();
}

class _SchedulingPageState extends State<SchedulingPage> {
  int _currentIndex = 3;
  late final PageController _pageController;
  final _auth = FirebaseAuth.instance;
  final _compService = CompetitionService();
  bool _isAdmin = false;
  bool _compLoaded = false;
  CompetitionModel? _activeComp;
  String? _appTitle;
  late DateTime _weekStart;
  late DateTime _selectedDate;
  final Set<String> _endingCompetitions = {};
  final _achievementsKey = GlobalKey<AchievementsPageState>();

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: _currentIndex);
    PendingEvaluationsController.instance.start();
    final now = DateTime.now();
    _weekStart = _getWeekStart(now);
    _selectedDate = _weekStart.add(Duration(days: now.weekday - 1));
    _loadData();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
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
    }).onError((_, _) {});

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
          if (mounted) {
            setState(() {
              _compLoaded = true;
              _activeComp = null;
            });
          }
          return;
        }
      }
      if (mounted) {
        setState(() {
          _compLoaded = true;
          _activeComp = comp;
        });
      }
    }).onError((_, _) {});

    _compService.listenTitle().listen((t) {
      if (mounted) setState(() => _appTitle = t);
    }).onError((_, _) {});
  }

  void _onDateChanged(DateTime date) {
    if (mounted) {
      setState(() {
        _selectedDate = date;
        _weekStart = _getWeekStart(date);
      });
    }
  }

  void _goToPage(int index) async {
    if (index == _currentIndex) return;
    await _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 320),
      curve: Curves.easeOutCubic,
    );
    if (index == 2 && mounted) {
      _achievementsKey.currentState?.scrollToPresenterSection();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: PageView(
        controller: _pageController,
        onPageChanged: (index) {
          if (mounted) setState(() => _currentIndex = index);
        },
        children: [
            _KeepAlive(child: AccountPage(
              isAdmin: _isAdmin,
              activeComp: _activeComp,
              compService: _compService,
              appTitle: _appTitle,
            )),
            _KeepAlive(child: RankingPage(activeComp: _activeComp, compService: _compService)),
            _KeepAlive(child: AchievementsPage(
              key: _achievementsKey,
              activeComp: _activeComp,
              compService: _compService,
            )),
            _KeepAlive(child: UnifiedSchedulePage(
              activeComp: _activeComp,
              compLoaded: _compLoaded,
              weekStart: _weekStart,
              selectedDate: _selectedDate,
              onDateChanged: _onDateChanged,
            )),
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
      (Icons.headphones_rounded, 'تسميع'),
    ];

    const inactiveColor = Color(0xFF8A8072);

    final bottomInset = MediaQuery.of(context).padding.bottom;

    return Container(
      margin: EdgeInsets.fromLTRB(16, 0, 16, bottomInset > 0 ? bottomInset + 12 : 12),
      padding: const EdgeInsets.all(6),
      decoration: AppUI.card(radius: 16, shadowOffset: const Offset(0, 4)),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: List.generate(items.length, (i) {
          final isSelected = _currentIndex == i;
          return GestureDetector(
            onTap: () => _goToPage(i),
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
                  _buildNavIcon(items[i].$1, i, isSelected, inactiveColor),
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

  Widget _buildNavIcon(IconData icon, int index, bool isSelected, Color inactiveColor) {
    return ListenableBuilder(
      listenable: PendingEvaluationsController.instance,
      builder: (context, _) {
        final showBadge =
            index == 2 && PendingEvaluationsController.instance.hasNew;
        return Stack(
          clipBehavior: Clip.none,
          children: [
            Icon(
              icon,
              size: 22,
              color: isSelected ? AppColors.textPrimary : inactiveColor,
            ),
            if (showBadge)
              Positioned(
                top: -4,
                right: -5,
                child: Container(
                  width: 18,
                  height: 18,
                  decoration: BoxDecoration(
                    color: AppColors.notifRed,
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.surface, width: 1.5),
                  ),
                  child: const Icon(Icons.notifications_rounded, size: 11, color: Colors.white),
                ),
              ),
          ],
        );
      },
    );
  }
}

/// Keeps a page alive so its state is preserved while swiping through tabs.
class _KeepAlive extends StatefulWidget {
  final Widget child;

  const _KeepAlive({required this.child});

  @override
  State<_KeepAlive> createState() => _KeepAliveState();
}

class _KeepAliveState extends State<_KeepAlive>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return widget.child;
  }
}
