import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

class QuranCard extends StatelessWidget {
  const QuranCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(maxWidth: 380),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 40,
            offset: const Offset(0, 20),
          ),
          BoxShadow(
            color: const Color(0xFF5E8C61).withValues(alpha: 0.05),
            blurRadius: 60,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildHeader(),
          _buildQuranPage(),
          _buildFooter(),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text('تقييم التلاوة', style: AppTextStyles.sectionTitle),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: const Color(0xFF5E8C61).withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              'جزء 16',
              style: GoogleFonts.inter(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF5E8C61),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuranPage() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      child: Container(
        width: double.infinity,
        constraints: const BoxConstraints(minHeight: 100, maxHeight: 160),
        decoration: BoxDecoration(
          color: const Color(0xFFFFFDF5),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: const Color(0xFF5E8C61).withValues(alpha: 0.2),
            width: 2,
          ),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(14),
          child: CustomPaint(
            painter: _QuranPagePainter(),
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildOrnamentTop(),
                  const SizedBox(height: 4),
                  _buildSurahName(),
                  const SizedBox(height: 4),
                  _buildBismillah(),
                  const SizedBox(height: 4),
                  Expanded(child: _buildVerseText()),
                  const SizedBox(height: 4),
                  _buildPageNumber(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildOrnamentTop() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [const Color(0xFF5E8C61), const Color(0xFF4A7A4F)],
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '☽',
            style: TextStyle(fontSize: 10, color: Colors.white.withValues(alpha: 0.7)),
          ),
          const SizedBox(width: 6),
          Text(
            'سورة طه',
            style: GoogleFonts.amiri(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            '☽',
            style: TextStyle(fontSize: 10, color: Colors.white.withValues(alpha: 0.7)),
          ),
        ],
      ),
    );
  }

  Widget _buildSurahName() {
    return Text(
      'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ',
      textAlign: TextAlign.center,
      style: GoogleFonts.amiri(
        fontSize: 16,
        fontWeight: FontWeight.w700,
        color: const Color(0xFF5E8C61),
        height: 1.8,
      ),
    );
  }

  Widget _buildBismillah() {
    return const SizedBox.shrink();
  }

  Widget _buildVerseText() {
    return SingleChildScrollView(
      child: RichText(
        textDirection: TextDirection.rtl,
        textAlign: TextAlign.center,
        text: TextSpan(
          style: GoogleFonts.amiri(
            fontSize: 14,
            height: 1.8,
            color: AppColors.textPrimary,
          ),
          children: [
            _verse(' طه', false),
            _verseNum('1'),
            _verse(' مَا أَنزَلْنَا عَلَيْكَ الْقُرْآنَ لِتَشْقَىٰ', true),
            _verseNum('2'),
            _verse(' إِلَّا تَذْكِرَةً لِّمَن يَخْشَىٰ', false),
            _verseNum('3'),
            _verse(' تَنزِيلًا مِّمَّنْ خَلَقَ الْأَرْضَ وَالسَّمَاوَاتِ الْعُلَى', false),
            _verseNum('4'),
            _verse(' الرَّحْمَٰنُ عَلَى الْعَرْشِ اسْتَوَىٰ', true),
            _verseNum('5'),
          ],
        ),
      ),
    );
  }

  TextSpan _verse(String text, bool hasError) {
    return TextSpan(
      text: text,
      style: TextStyle(
        color: hasError ? AppColors.error : AppColors.textPrimary,
        backgroundColor: hasError
            ? AppColors.error.withValues(alpha: 0.12)
            : Colors.transparent,
        fontWeight: FontWeight.w700,
      ),
    );
  }

  TextSpan _verseNum(String num) {
    return TextSpan(
      text: ' • ',
      style: TextStyle(
        color: AppColors.textSecondary,
        fontSize: 12,
      ),
    );
  }

  Widget _buildPageNumber() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
          decoration: BoxDecoration(
            border: Border.all(
              color: const Color(0xFF5E8C61).withValues(alpha: 0.3),
            ),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            '312',
            style: GoogleFonts.amiri(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF5E8C61),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFooter() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
      child: Row(
        children: [
          _FeedbackChip(
            icon: Icons.error_rounded,
            label: '2 خطأ',
            color: AppColors.error,
          ),
        ],
      ),
    );
  }
}

class _QuranPagePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF5E8C61).withValues(alpha: 0.06)
      ..style = PaintingStyle.fill;

    // Corner ornaments
    final ornamentSize = 20.0;
    final radius = 8.0;

    // Top-left
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Offset(4, 4) & Size(ornamentSize, ornamentSize),
        Radius.circular(radius),
      ),
      paint,
    );

    // Top-right
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Offset(size.width - ornamentSize - 4, 4) & Size(ornamentSize, ornamentSize),
        Radius.circular(radius),
      ),
      paint,
    );

    // Bottom-left
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Offset(4, size.height - ornamentSize - 4) & Size(ornamentSize, ornamentSize),
        Radius.circular(radius),
      ),
      paint,
    );

    // Bottom-right
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Offset(size.width - ornamentSize - 4, size.height - ornamentSize - 4) & Size(ornamentSize, ornamentSize),
        Radius.circular(radius),
      ),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _FeedbackChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;

  const _FeedbackChip({
    required this.icon,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: GoogleFonts.inter(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
