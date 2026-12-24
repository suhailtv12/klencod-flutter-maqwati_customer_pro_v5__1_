import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// النمط البصري المعتمد لشعار مقوتي (Signature Brand Pattern)
class BrandPatternBackground extends StatelessWidget {
  final Widget child;
  final double opacity;

  const BrandPatternBackground({
    super.key,
    required this.child,
    this.opacity = 0.08,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(
          child: CustomPaint(
            painter: _LeafPatternPainter(opacity: opacity),
          ),
        ),
        child,
      ],
    );
  }
}

class _LeafPatternPainter extends CustomPainter {
  final double opacity;
  _LeafPatternPainter({required this.opacity});

  @override
  void paint(Canvas canvas, Size size) {
    final paint1 = Paint()
      ..color = AppColors.emerald.withOpacity(opacity)
      ..style = PaintingStyle.fill;
    final paint2 = Paint()
      ..color = AppColors.limeAccent.withOpacity(opacity * 1.1)
      ..style = PaintingStyle.fill;

    const cell = 56.0;
    for (double y = 0; y < size.height + cell; y += cell) {
      for (double x = 0; x < size.width + cell; x += cell) {
        final cx = x + cell / 2;
        final cy = y + cell / 2;
        for (int i = 0; i < 4; i++) {
          canvas.save();
          canvas.translate(cx, cy);
          canvas.rotate(i * 1.5707963);
          final p = Path()
            ..moveTo(0, -4)
            ..quadraticBezierTo(11, -13, 0, -24)
            ..quadraticBezierTo(-11, -13, 0, -4)
            ..close();
          canvas.drawPath(p, i.isEven ? paint1 : paint2);
          canvas.restore();
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant _LeafPatternPainter oldDelegate) =>
      oldDelegate.opacity != opacity;
}

/// رسوم توضيحية احترافية لسلة القات الأخضر داخل بطاقات المنتجات
class QatBasketVisual extends StatelessWidget {
  final int accentShade;
  final double height;

  const QatBasketVisual({
    super.key,
    this.accentShade = 0,
    this.height = 96,
  });

  @override
  Widget build(BuildContext context) {
    final bgColors = [
      const [Color(0xFFE9F6EE), Color(0xFFD2EEDC)],
      const [Color(0xFFF0F9E8), Color(0xFFDCEFCE)],
      const [Color(0xFFE6F4ED), Color(0xFFCCE7D8)],
      const [Color(0xFFEDF7EF), Color(0xFFD6ECD9)],
    ];
    final pair = bgColors[accentShade % bgColors.length];

    return Container(
      height: height,
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: pair,
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Center(
        child: CustomPaint(
          size: Size(height * 1.05, height * 0.85),
          painter: _BasketLeavesPainter(accentShade: accentShade),
        ),
      ),
    );
  }
}

class _BasketLeavesPainter extends CustomPainter {
  final int accentShade;
  _BasketLeavesPainter({required this.accentShade});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final darkLeaf = Paint()..color = const Color(0xFF0A6B36);
    final midLeaf = Paint()..color = const Color(0xFF189C46);
    final brightLeaf = Paint()..color = const Color(0xFF60BD24);

    // Draw fan of fresh qat leaves
    final leafAngles = [-0.95, -0.58, -0.25, 0.0, 0.28, 0.60, 0.95];
    for (int i = 0; i < leafAngles.length; i++) {
      canvas.save();
      canvas.translate(w * 0.5, h * 0.58);
      canvas.rotate(leafAngles[i]);
      final path = Path()
        ..moveTo(0, 0)
        ..quadraticBezierTo(-w * 0.14, -h * 0.28, 0, -h * 0.50)
        ..quadraticBezierTo(w * 0.14, -h * 0.28, 0, 0)
        ..close();
      final paint = i % 3 == 0 ? darkLeaf : (i % 3 == 1 ? midLeaf : brightLeaf);
      canvas.drawPath(path, paint);
      canvas.restore();
    }

    // Woven basket bowl
    final basketPaint = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFFC89B5E), Color(0xFF8C6239)],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ).createShader(Rect.fromLTWH(w * 0.16, h * 0.52, w * 0.68, h * 0.36));

    final basket = Path()
      ..moveTo(w * 0.14, h * 0.56)
      ..lineTo(w * 0.86, h * 0.56)
      ..quadraticBezierTo(w * 0.80, h * 0.88, w * 0.5, h * 0.90)
      ..quadraticBezierTo(w * 0.20, h * 0.88, w * 0.14, h * 0.56)
      ..close();

    canvas.drawPath(basket, basketPaint);

    // Rim highlight
    final rimPaint = Paint()
      ..color = const Color(0xFFDAB176)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;
    canvas.drawLine(Offset(w * 0.14, h * 0.56), Offset(w * 0.86, h * 0.56), rimPaint);
  }

  @override
  bool shouldRepaint(covariant _BasketLeavesPainter oldDelegate) =>
      oldDelegate.accentShade != accentShade;
}
