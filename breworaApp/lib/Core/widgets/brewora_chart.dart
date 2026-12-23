import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class BreworaAreaChart extends StatelessWidget {
  const BreworaAreaChart({
    super.key,
    required this.values,
    required this.labels,
    required this.highlightLabel,
    this.showYAxis = false,
    this.yAxisLabels = const ['30k', '20k', '10k', '0k'],
    this.height = 175,
  });

  final List<double> values;
  final List<String> labels;
  final String highlightLabel;
  final bool showYAxis;
  final List<String> yAxisLabels;
  final double height;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      width: double.infinity,
      child: CustomPaint(
        painter: _AreaChartPainter(
          values: values,
          labels: labels,
          highlightLabel: highlightLabel,
          showYAxis: showYAxis,
          yAxisLabels: yAxisLabels,
        ),
      ),
    );
  }
}

class _AreaChartPainter extends CustomPainter {
  _AreaChartPainter({
    required this.values,
    required this.labels,
    required this.highlightLabel,
    required this.showYAxis,
    required this.yAxisLabels,
  });

  final List<double> values;
  final List<String> labels;
  final String highlightLabel;
  final bool showYAxis;
  final List<String> yAxisLabels;

  @override
  void paint(Canvas canvas, Size size) {
    if (values.length < 2) return;

    final leftPad = showYAxis ? 34.0 : 12.0;
    const rightPad = 14.0;
    const topPad = 34.0;
    const bottomPad = 26.0;

    final chartWidth = size.width - leftPad - rightPad;
    final chartHeight = size.height - topPad - bottomPad;

    final maxVal = values.reduce(math.max);
    final minVal = math.min(0.0, values.reduce(math.min));
    final range = (maxVal - minVal) == 0 ? 1.0 : (maxVal - minVal) * 1.15;

    // Horizontal grid lines & Y axis labels
    final gridPaint = Paint()
      ..color = AppColors.border.withValues(alpha: 0.65)
      ..strokeWidth = 0.8;

    const gridSteps = 3;
    for (int i = 0; i <= gridSteps; i++) {
      final y = topPad + (chartHeight / gridSteps) * i;
      canvas.drawLine(
        Offset(leftPad, y),
        Offset(size.width - rightPad, y),
        gridPaint,
      );

      if (showYAxis && i < yAxisLabels.length) {
        final tp = TextPainter(
          text: TextSpan(
            text: yAxisLabels[i],
            style: const TextStyle(
              color: AppColors.textMuted,
              fontSize: 10.5,
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        tp.paint(canvas, Offset(0, y - tp.height / 2));
      }
    }

    // Compute data points
    final points = <Offset>[];
    for (int i = 0; i < values.length; i++) {
      final x = leftPad + (chartWidth / (values.length - 1)) * i;
      final norm = (values[i] - minVal) / range;
      final y = topPad + chartHeight - (norm * chartHeight);
      points.add(Offset(x, y));
    }

    // Smooth cubic bezier line path
    final linePath = Path()..moveTo(points.first.dx, points.first.dy);
    for (int i = 0; i < points.length - 1; i++) {
      final p0 = points[i];
      final p1 = points[i + 1];
      final cpX = (p0.dx + p1.dx) / 2;
      linePath.cubicTo(cpX, p0.dy, cpX, p1.dy, p1.dx, p1.dy);
    }

    // Fill area below curve
    final fillPath = Path.from(linePath)
      ..lineTo(points.last.dx, topPad + chartHeight)
      ..lineTo(points.first.dx, topPad + chartHeight)
      ..close();

    final fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          AppColors.accent.withValues(alpha: 0.34),
          AppColors.accentDark.withValues(alpha: 0.04),
        ],
      ).createShader(Rect.fromLTWH(leftPad, topPad, chartWidth, chartHeight));

    canvas.drawPath(fillPath, fillPaint);

    // Glow stroke + crisp line
    final glowPaint = Paint()
      ..color = AppColors.accent.withValues(alpha: 0.35)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5.5
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);
    canvas.drawPath(linePath, glowPaint);

    final linePaint = Paint()
      ..color = AppColors.accent
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(linePath, linePaint);

    // Data point dots
    for (int i = 0; i < points.length; i++) {
      final isLast = i == points.length - 1;
      if (isLast) {
        canvas.drawCircle(
          points[i],
          9,
          Paint()..color = AppColors.accent.withValues(alpha: 0.25),
        );
        canvas.drawCircle(
          points[i],
          4.5,
          Paint()..color = AppColors.accentLight,
        );
      } else {
        canvas.drawCircle(
          points[i],
          3.0,
          Paint()..color = AppColors.accent,
        );
      }
    }

    // Highlight tooltip pill near peak/last point
    final lastPt = points.last;
    final tooltipPainter = TextPainter(
      text: TextSpan(
        text: highlightLabel,
        style: const TextStyle(
          color: AppColors.onAccent,
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();

    final pillW = tooltipPainter.width + 18;
    final pillH = tooltipPainter.height + 10;
    final pillLeft = math.min(
      size.width - rightPad - pillW,
      math.max(leftPad, lastPt.dx - pillW * 0.72),
    );
    const pillTop = 2.0;

    final pillRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(pillLeft, pillTop, pillW, pillH),
      const Radius.circular(8),
    );

    canvas.drawRRect(
      pillRect,
      Paint()..color = AppColors.accent,
    );
    tooltipPainter.paint(
      canvas,
      Offset(pillLeft + 9, pillTop + 5),
    );

    // X-axis labels
    for (int i = 0; i < labels.length && i < points.length; i++) {
      final tp = TextPainter(
        text: TextSpan(
          text: labels[i],
          style: TextStyle(
            color: i == points.length - 1
                ? AppColors.textPrimary
                : AppColors.textMuted,
            fontSize: 11,
            fontWeight:
                i == points.length - 1 ? FontWeight.w600 : FontWeight.w400,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(
        canvas,
        Offset(points[i].dx - tp.width / 2, topPad + chartHeight + 8),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _AreaChartPainter oldDelegate) {
    return oldDelegate.values != values ||
        oldDelegate.highlightLabel != highlightLabel;
  }
}

class MiniBarChart extends StatelessWidget {
  const MiniBarChart({super.key, this.height = 42});

  final double height;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisSize: MainAxisSize.min,
        children: [
          _bar(height * 0.45, AppColors.accentDark.withValues(alpha: 0.75)),
          const SizedBox(width: 5),
          _bar(height * 0.72, AppColors.accent.withValues(alpha: 0.88)),
          const SizedBox(width: 5),
          _bar(height, AppColors.accentLight),
        ],
      ),
    );
  }

  Widget _bar(double h, Color color) {
    return Container(
      width: 6,
      height: h,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(3),
      ),
    );
  }
}

