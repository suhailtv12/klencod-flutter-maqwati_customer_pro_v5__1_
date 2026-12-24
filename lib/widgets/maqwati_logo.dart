import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';

/// شعار مقوتي (MAQWATI) الرسمي مرسوم بدقة عبر CustomPainter مطابقاً لدليل الهوية البصرية
class MaqwatiLogoMark extends StatelessWidget {
  final double size;
  final bool reversed;

  const MaqwatiLogoMark({
    super.key,
    this.size = 48,
    this.reversed = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: reversed ? null : AppColors.brandGradient,
        color: reversed ? Colors.white : null,
        borderRadius: BorderRadius.circular(size * 0.28),
        boxShadow: [
          BoxShadow(
            color: AppColors.emerald.withOpacity(0.22),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: CustomPaint(
        painter: _PinLeafPainter(reversed: reversed),
      ),
    );
  }
}

class _PinLeafPainter extends CustomPainter {
  final bool reversed;
  _PinLeafPainter({required this.reversed});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final pinColor = reversed ? AppColors.emerald : Colors.white;
    final leafColor = reversed ? AppColors.limeAccent : AppColors.limeAccent;

    // Location pin outline
    final pinPaint = Paint()
      ..color = pinColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.085
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final pinPath = Path()
      ..moveTo(w * 0.5, h * 0.80)
      ..cubicTo(w * 0.20, h * 0.56, w * 0.22, h * 0.22, w * 0.5, h * 0.20)
      ..cubicTo(w * 0.78, h * 0.22, w * 0.80, h * 0.56, w * 0.5, h * 0.80)
      ..close();

    canvas.drawPath(pinPath, pinPaint);

    // Stylized qat leaf inside pin
    final leafPaint = Paint()
      ..color = leafColor
      ..style = PaintingStyle.fill;

    final leafPath = Path()
      ..moveTo(w * 0.42, h * 0.62)
      ..quadraticBezierTo(w * 0.36, h * 0.36, w * 0.64, h * 0.30)
      ..quadraticBezierTo(w * 0.66, h * 0.56, w * 0.42, h * 0.62)
      ..close();

    canvas.drawPath(leafPath, leafPaint);

    // Leaf vein
    final veinPaint = Paint()
      ..color = pinColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.04
      ..strokeCap = StrokeCap.round;

    canvas.drawLine(
      Offset(w * 0.42, h * 0.62),
      Offset(w * 0.58, h * 0.38),
      veinPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _PinLeafPainter oldDelegate) =>
      oldDelegate.reversed != reversed;
}

class MaqwatiLogoLockup extends StatelessWidget {
  final bool vertical;
  final bool reversed;
  final double markSize;
  final bool showTagline;

  const MaqwatiLogoLockup({
    super.key,
    this.vertical = false,
    this.reversed = false,
    this.markSize = 40,
    this.showTagline = false,
  });

  @override
  Widget build(BuildContext context) {
    final textColor = reversed ? Colors.white : AppColors.deepForest;
    final subColor = reversed ? Colors.white70 : AppColors.emerald;

    final wordmark = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment:
          vertical ? CrossAxisAlignment.center : CrossAxisAlignment.start,
      children: [
        Text(
          'مقوتي',
          style: GoogleFonts.cairo(
            fontSize: vertical ? 32 : 20,
            fontWeight: FontWeight.w900,
            height: 1.0,
            color: textColor,
          ),
        ),
        Text(
          '— MAQWATI —',
          style: GoogleFonts.montserrat(
            fontSize: vertical ? 11 : 8,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.6,
            color: subColor,
          ),
        ),
        if (showTagline) ...[
          const SizedBox(height: 6),
          Text(
            'توصيل سريع .. من عندنا إليكم',
            style: GoogleFonts.cairo(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: reversed ? Colors.white.withOpacity(0.9) : AppColors.textSecondary,
            ),
          ),
        ],
      ],
    );

    if (vertical) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          MaqwatiLogoMark(size: markSize, reversed: reversed),
          const SizedBox(height: 12),
          wordmark,
        ],
      );
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        MaqwatiLogoMark(size: markSize, reversed: reversed),
        const SizedBox(width: 8),
        wordmark,
      ],
    );
  }
}
