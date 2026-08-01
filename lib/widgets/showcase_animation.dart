import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import '../theme/app_ui.dart';
import 'calendar_preview.dart';
import 'league_card.dart';
import 'quran_card.dart';

class ShowcaseAnimation extends StatefulWidget {
  const ShowcaseAnimation({super.key});

  @override
  State<ShowcaseAnimation> createState() => _ShowcaseAnimationState();
}

class _ShowcaseAnimationState extends State<ShowcaseAnimation>
    with TickerProviderStateMixin {
  late final AnimationController _swapController;
  Timer? _autoTimer;
  int _currentIndex = 0;

  late final Widget _calendarCard;
  late final Widget _leagueCard;
  late final Widget _quranCard;
  late final List<Widget> _cards;

  static const _swapDuration = Duration(milliseconds: 550);
  static const _autoInterval = Duration(seconds: 4);

  @override
  void initState() {
    super.initState();
    _calendarCard = const CalendarPreview();
    _leagueCard = const LeagueCard();
    _quranCard = const QuranCard();
    _cards = [_calendarCard, _leagueCard, _quranCard];

    _swapController = AnimationController(
      vsync: this,
      duration: _swapDuration,
    );

    _startAutoSwap();
  }

  void _startAutoSwap() {
    _autoTimer?.cancel();
    _autoTimer = Timer.periodic(_autoInterval, (_) {
      if (mounted) _swapToNext();
    });
  }

  void _swapToNext() {
    _currentIndex = (_currentIndex + 1) % 3;
    _swapController.forward(from: 0.0);
  }

  void _onPanEnd(DragEndDetails details) {
    if ((details.primaryVelocity ?? 0).abs() < 80) return;
    _swapToNext();
  }

  @override
  void dispose() {
    _autoTimer?.cancel();
    _swapController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onHorizontalDragEnd: _onPanEnd,
      behavior: HitTestBehavior.translucent,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final maxW = constraints.maxWidth.isFinite ? constraints.maxWidth : 440.0;
          final maxH = constraints.maxHeight.isFinite ? constraints.maxHeight : 560.0;

          final containerW = min(maxW - 40.0, 440.0);
          final containerH = min(maxH - 40.0, 480.0);

          return SizedBox(
            width: maxW,
            height: maxH,
            child: Center(
              child: RepaintBoundary(
                child: _buildShowcaseContainer(containerW, containerH),
              ),
            ),
          );
        },
      ),
    );
  }

  // ── Showcase Container ─────────────────────────────────────────

  Widget _buildShowcaseContainer(double width, double height) {
    return Container(
      width: width,
      height: height,
      padding: EdgeInsets.all(max(width * 0.03, 8)),
      decoration: AppUI.card(radius: 16),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: _buildCardTransition(),
      ),
    );
  }

  // ── Card Transition ────────────────────────────────────────────

  Widget _buildCardTransition() {
    return AnimatedBuilder(
      animation: _swapController,
      builder: (context, _) {
        final v = _swapController.value;
        final curved = Curves.easeInOutCubic.transform(v);
        final scaleVal = 1.0 - sin(v * pi) * 0.03;

        final outgoing = _cards[_currentIndex];
        final incoming = _cards[(_currentIndex + 1) % 3];

        Widget wrap(Widget card) => Center(child: card);

        if (v == 0.0) {
          return Transform.scale(
            scale: scaleVal,
            child: wrap(_cards[_currentIndex]),
          );
        }

        return Transform.scale(
          scale: scaleVal,
          child: ClipRect(
            child: Stack(
              clipBehavior: Clip.hardEdge,
              children: [
                Opacity(
                  opacity: (1.0 - Curves.easeIn.transform(v)).clamp(0.0, 1.0),
                  child: Transform.translate(
                    offset: Offset(-220 * curved, 0),
                    child: wrap(outgoing),
                  ),
                ),
                Opacity(
                  opacity: Curves.easeOut.transform(v).clamp(0.0, 1.0),
                  child: Transform.translate(
                    offset: Offset(220 * (1.0 - curved), 0),
                    child: wrap(incoming),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
