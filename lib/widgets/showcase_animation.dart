import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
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
  late final AnimationController _bgController;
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

    _bgController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 20),
    )..repeat();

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
    _bgController.dispose();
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
              child: Stack(
                alignment: Alignment.center,
                clipBehavior: Clip.hardEdge,
                children: [
                  IgnorePointer(child: RepaintBoundary(child: SizedBox(
                    width: containerW,
                    height: containerH,
                    child: _buildBackgroundShapes(containerW),
                  ))),
                  RepaintBoundary(child: _buildShowcaseContainer(containerW, containerH)),
                ],
              ),
            );
          },
        ),
    );
  }

  // ── Background Shapes ──────────────────────────────────────────

  Widget _buildBackgroundShapes(double baseSize) {
    return AnimatedBuilder(
      animation: _bgController,
      builder: (context, _) {
        final t = _bgController.value;
        final p = t * 2 * pi * 2;

        return Stack(
          alignment: Alignment.center,
          clipBehavior: Clip.hardEdge,
          children: [
            _Blob(
              size: baseSize * 0.9,
              color: const Color(0xFF4A90D9).withValues(alpha: 0.16),
              dx: -60 + sin(p * 0.8) * 18,
              dy: -40 + cos(p * 0.6) * 14,
              scale: 1.0 + sin(p * 0.5) * 0.03,
              rotation: sin(p * 0.3) * 0.2,
            ),
            _Blob(
              size: baseSize * 0.75,
              color: const Color(0xFF1E3A5F).withValues(alpha: 0.12),
              dx: 70 + cos(p * 0.7) * 16,
              dy: 50 + sin(p * 0.9) * 12,
              scale: 1.0 + cos(p * 0.4) * 0.03,
              rotation: cos(p * 0.25) * -0.18,
            ),
            _Blob(
              size: baseSize * 0.7,
              color: const Color(0xFF7C5CBF).withValues(alpha: 0.11),
              dx: -30 + sin(p * 0.6 + 2) * 14,
              dy: 70 + cos(p * 0.8 + 1) * 16,
              scale: 1.0 + sin(p * 0.35 + 3) * 0.025,
              rotation: sin(p * 0.2 + 5) * 0.22,
            ),
            _Blob(
              size: baseSize * 0.6,
              color: const Color(0xFF87CEEB).withValues(alpha: 0.10),
              dx: 90 + cos(p * 0.9 + 3) * 12,
              dy: -70 + sin(p * 0.7 + 4) * 14,
              scale: 1.0 + cos(p * 0.45 + 2) * 0.025,
              rotation: cos(p * 0.35 + 1) * -0.15,
            ),
            _Blob(
              size: baseSize * 0.55,
              color: const Color(0xFF5E8C61).withValues(alpha: 0.08),
              dx: -80 + sin(p * 0.5 + 6) * 12,
              dy: 20 + cos(p * 0.65 + 5) * 10,
              scale: 1.0 + sin(p * 0.55 + 7) * 0.02,
              rotation: sin(p * 0.4 + 3) * 0.2,
            ),
          ],
        );
      },
    );
  }

  // ── Showcase Container ─────────────────────────────────────────

  Widget _buildShowcaseContainer(double width, double height) {
    return Container(
      width: width,
      height: height,
      padding: EdgeInsets.all(max(width * 0.03, 8)),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(32),
        border: Border.all(
          color: const Color(0xFFE8E6E1),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 50,
            offset: const Offset(0, 24),
          ),
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.04),
            blurRadius: 80,
            offset: const Offset(0, 12),
          ),
        ],
      ),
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

// ── Animated Background Blob ───────────────────────────────────

class _Blob extends StatelessWidget {
  final double size;
  final Color color;
  final double dx;
  final double dy;
  final double scale;
  final double rotation;

  const _Blob({
    required this.size,
    required this.color,
    required this.dx,
    required this.dy,
    required this.scale,
    required this.rotation,
  });

  @override
  Widget build(BuildContext context) {
    return Transform.translate(
      offset: Offset(dx, dy),
      child: Transform.rotate(
        angle: rotation,
        child: Transform.scale(
          scale: scale,
          child: Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
          ),
        ),
      ),
    );
  }
}
