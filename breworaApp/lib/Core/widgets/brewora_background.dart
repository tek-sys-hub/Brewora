import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class BreworaBackground extends StatelessWidget {
  const BreworaBackground({
    super.key,
    required this.child,
    this.showBotanicals = true,
  });

  final Widget child;
  final bool showBotanicals;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFF150E0A),
            AppColors.background,
            AppColors.backgroundDeep,
          ],
        ),
      ),
      child: Stack(
        children: [
          if (showBotanicals)
            Positioned.fill(
              child: IgnorePointer(
                child: CustomPaint(
                  painter: _BotanicalAccentPainter(),
                ),
              ),
            ),
          child,
        ],
      ),
    );
  }
}

class _BotanicalAccentPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final leafPaint = Paint()
      ..color = AppColors.accent.withValues(alpha: 0.06)
      ..style = PaintingStyle.fill;

    final veinPaint = Paint()
      ..color = AppColors.accent.withValues(alpha: 0.1)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    // Top-right subtle branch
    _drawLeaf(canvas, Offset(size.width * 0.92, size.height * 0.06), 44, -0.7, leafPaint, veinPaint);
    _drawLeaf(canvas, Offset(size.width * 0.85, size.height * 0.11), 36, -1.1, leafPaint, veinPaint);
    _drawLeaf(canvas, Offset(size.width * 0.95, size.height * 0.15), 32, -0.4, leafPaint, veinPaint);

    // Bottom-right subtle branch
    _drawLeaf(canvas, Offset(size.width * 0.92, size.height * 0.82), 46, -2.3, leafPaint, veinPaint);
    _drawLeaf(canvas, Offset(size.width * 0.85, size.height * 0.87), 36, -2.7, leafPaint, veinPaint);
  }

  void _drawLeaf(
    Canvas canvas,
    Offset origin,
    double length,
    double angle,
    Paint fill,
    Paint vein,
  ) {
    canvas.save();
    canvas.translate(origin.dx, origin.dy);
    canvas.rotate(angle);

    final path = Path()
      ..moveTo(0, 0)
      ..quadraticBezierTo(length * 0.45, -length * 0.34, length, 0)
      ..quadraticBezierTo(length * 0.45, length * 0.34, 0, 0)
      ..close();

    canvas.drawPath(path, fill);
    canvas.drawLine(Offset.zero, Offset(length * 0.85, 0), vein);

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class BreworaWaveClipper extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final backWave = Path()
      ..moveTo(0, size.height * 0.42)
      ..cubicTo(
        size.width * 0.28,
        size.height * 0.1,
        size.width * 0.68,
        size.height * 0.72,
        size.width,
        size.height * 0.22,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();

    final backPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          AppColors.accent.withValues(alpha: 0.28),
          AppColors.accentDark.withValues(alpha: 0.12),
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    canvas.drawPath(backWave, backPaint);

    final frontWave = Path()
      ..moveTo(0, size.height * 0.56)
      ..cubicTo(
        size.width * 0.32,
        size.height * 0.18,
        size.width * 0.72,
        size.height * 0.88,
        size.width,
        size.height * 0.45,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();

    final frontPaint = Paint()
      ..color = const Color(0xFF1A120D);

    canvas.drawPath(frontWave, frontPaint);

    final ridgePaint = Paint()
      ..color = AppColors.accent.withValues(alpha: 0.42)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    final ridge = Path()
      ..moveTo(0, size.height * 0.56)
      ..cubicTo(
        size.width * 0.32,
        size.height * 0.18,
        size.width * 0.72,
        size.height * 0.88,
        size.width,
        size.height * 0.45,
      );
    canvas.drawPath(ridge, ridgePaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class BreworaCoffeeLogo extends StatelessWidget {
  const BreworaCoffeeLogo({super.key, this.size = 92});

  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _CoffeeLogoPainter(),
      ),
    );
  }
}

class _CoffeeLogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final goldGradient = const LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [AppColors.accentLight, AppColors.accent, AppColors.accentDark],
    ).createShader(Rect.fromLTWH(0, 0, w, h));

    final fillPaint = Paint()
      ..shader = goldGradient
      ..style = PaintingStyle.fill;

    final strokePaint = Paint()
      ..shader = goldGradient
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.042
      ..strokeCap = StrokeCap.round;

    // Steam lines
    final steam1 = Path()
      ..moveTo(w * 0.45, h * 0.34)
      ..quadraticBezierTo(w * 0.38, h * 0.22, w * 0.48, h * 0.12);
    final steam2 = Path()
      ..moveTo(w * 0.56, h * 0.32)
      ..quadraticBezierTo(w * 0.64, h * 0.20, w * 0.54, h * 0.08);
    canvas.drawPath(steam1, strokePaint..strokeWidth = w * 0.036);
    canvas.drawPath(steam2, strokePaint);

    // Cup rim
    final cupPath = Path()
      ..moveTo(w * 0.22, h * 0.44)
      ..lineTo(w * 0.72, h * 0.44)
      ..quadraticBezierTo(w * 0.70, h * 0.76, w * 0.47, h * 0.78)
      ..quadraticBezierTo(w * 0.24, h * 0.76, w * 0.22, h * 0.44)
      ..close();

    canvas.drawPath(cupPath, fillPaint);

    // Subtle dark coffee leaf cutout inside cup
    final darkLeaf = Paint()..color = AppColors.background;
    final leafPath = Path()
      ..moveTo(w * 0.34, h * 0.66)
      ..quadraticBezierTo(w * 0.44, h * 0.50, w * 0.62, h * 0.54)
      ..quadraticBezierTo(w * 0.50, h * 0.68, w * 0.34, h * 0.66)
      ..close();
    canvas.drawPath(leafPath, darkLeaf);

    // Handle
    final handleRect = Rect.fromLTWH(w * 0.66, h * 0.48, w * 0.18, h * 0.20);
    canvas.drawArc(
      handleRect,
      -math.pi / 2,
      math.pi,
      false,
      strokePaint..strokeWidth = w * 0.055,
    );

    // Saucer
    final saucer = Path()
      ..moveTo(w * 0.16, h * 0.84)
      ..quadraticBezierTo(w * 0.48, h * 0.94, w * 0.80, h * 0.84);
    canvas.drawPath(saucer, strokePaint..strokeWidth = w * 0.045);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

