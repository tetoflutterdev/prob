import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../domain/entities/distribution_plot_spec.dart';
import '../../../domain/math/chi_square_dist.dart';
import '../../../domain/math/fisher_f_dist.dart';
import '../../../domain/math/normal_dist.dart';
import '../../../domain/math/student_t_dist.dart';
import '../../theme/app_theme.dart';

class DistributionPainter extends CustomPainter {
  final DistributionPlotSpec spec;
  final bool showActualScale;
  final Color axisColor;
  final Color curveColor;
  final Color textColor;

  DistributionPainter({
    required this.spec,
    this.showActualScale = true,
    required this.axisColor,
    required this.curveColor,
    required this.textColor,
  });

  bool get _isPositiveOnly =>
      spec.distType == DistributionType.chiSquare ||
      spec.distType == DistributionType.fisherF;

  double _pdf(double x) {
    switch (spec.distType) {
      case DistributionType.normal:
        return NormalDist.pdf(x);
      case DistributionType.studentT:
        return StudentTDist.pdf(x, spec.degreesOfFreedom);
      case DistributionType.chiSquare:
        return ChiSquareDist.pdf(x, spec.degreesOfFreedom);
      case DistributionType.fisherF:
        return FisherFDist.pdf(
          x,
          spec.degreesOfFreedom,
          spec.degreesOfFreedom2,
        );
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    const double leftPad = 16.0;
    const double rightPad = 16.0;
    const double topPad = 24.0;
    const double bottomPad = 42.0;

    final double plotWidth = size.width - leftPad - rightPad;
    final double plotHeight = size.height - topPad - bottomPad;
    if (plotWidth <= 0 || plotHeight <= 0) return;

    double minX;
    double maxX;

    if (spec.distType == DistributionType.chiSquare) {
      minX = 0.0;
      final df = spec.degreesOfFreedom.toDouble();
      final stdRange = df + 4.0 * math.sqrt(2.0 * df);
      final critRange = spec.rightCritical.isFinite
          ? spec.rightCritical * 1.25
          : 10.0;
      final testRange =
          (spec.testStatistic != null && spec.testStatistic!.isFinite)
          ? spec.testStatistic! * 1.25
          : 10.0;
      maxX = math.max(10.0, math.max(stdRange, math.max(critRange, testRange)));
    } else if (spec.distType == DistributionType.fisherF) {
      minX = 0.0;
      final critRange = spec.rightCritical.isFinite
          ? spec.rightCritical * 1.35
          : 5.0;
      final testRange =
          (spec.testStatistic != null && spec.testStatistic!.isFinite)
          ? spec.testStatistic! * 1.35
          : 5.0;
      maxX = math.max(5.0, math.max(critRange, testRange));
    } else {
      double extreme = 3.8;
      if (spec.leftCritical.isFinite) {
        extreme = math.max(extreme, spec.leftCritical.abs() * 1.3);
      }
      if (spec.rightCritical.isFinite) {
        extreme = math.max(extreme, spec.rightCritical.abs() * 1.3);
      }
      if (spec.testStatistic != null && spec.testStatistic!.isFinite) {
        extreme = math.max(
          extreme,
          math.min(6.5, spec.testStatistic!.abs() * 1.2),
        );
      }
      minX = -extreme;
      maxX = extreme;
    }

    const int samples = 240;
    double maxY = 0.0;
    final double startX = _isPositiveOnly
        ? (spec.degreesOfFreedom <= 2 ? 0.08 : 0.0)
        : minX;

    for (int i = 0; i <= samples; i++) {
      final x = startX + (maxX - startX) * (i / samples);
      final y = _pdf(x);
      if (y.isFinite && y > maxY) maxY = y;
    }
    if (maxY <= 0) maxY = 0.4;

    double toPixelX(double x) =>
        leftPad + ((x - minX) / (maxX - minX)) * plotWidth;
    double toPixelY(double y) =>
        topPad + plotHeight - ((y / maxY).clamp(0.0, 1.15)) * plotHeight;
    final double baselineY = topPad + plotHeight;

    void fillRegion(double a, double b, Color color) {
      final clampedA = a.clamp(startX, maxX);
      final clampedB = b.clamp(startX, maxX);
      if (clampedB <= clampedA) return;

      final path = Path()..moveTo(toPixelX(clampedA), baselineY);
      const int regionSteps = 90;
      for (int i = 0; i <= regionSteps; i++) {
        final x = clampedA + (clampedB - clampedA) * (i / regionSteps);
        path.lineTo(toPixelX(x), toPixelY(_pdf(x)));
      }
      path
        ..lineTo(toPixelX(clampedB), baselineY)
        ..close();

      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.fill
          ..color = color.withAlpha(75),
      );
    }

    final double leftBound = spec.leftCritical.isFinite
        ? spec.leftCritical
        : minX;
    final double rightBound = spec.rightCritical.isFinite
        ? spec.rightCritical
        : maxX;

    if (spec.leftCritical.isFinite) {
      fillRegion(startX, leftBound, AppTheme.rejectTailColor);
    }
    fillRegion(leftBound, rightBound, AppTheme.acceptRegionColor);
    if (spec.rightCritical.isFinite) {
      fillRegion(rightBound, maxX, AppTheme.rejectTailColor);
    }

    final curvePath = Path();
    for (int i = 0; i <= samples; i++) {
      final x = startX + (maxX - startX) * (i / samples);
      final px = toPixelX(x);
      final py = toPixelY(_pdf(x));
      if (i == 0) {
        curvePath.moveTo(px, py);
      } else {
        curvePath.lineTo(px, py);
      }
    }
    canvas.drawPath(
      curvePath,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4
        ..color = curveColor,
    );

    final axisPaint = Paint()
      ..strokeWidth = 1.5
      ..color = axisColor;

    final rightEndX = size.width - rightPad;
    canvas.drawLine(
      Offset(leftPad, baselineY),
      Offset(rightEndX, baselineY),
      axisPaint,
    );
    canvas.drawLine(
      Offset(rightEndX - 6, baselineY - 4),
      Offset(rightEndX, baselineY),
      axisPaint,
    );
    canvas.drawLine(
      Offset(rightEndX - 6, baselineY + 4),
      Offset(rightEndX, baselineY),
      axisPaint,
    );

    final bool useActual =
        showActualScale &&
        spec.canToggleActualScale &&
        spec.pointEstimate != null;

    if (_isPositiveOnly) {
      canvas.drawLine(
        Offset(leftPad, topPad),
        Offset(leftPad, baselineY),
        axisPaint,
      );
      canvas.drawLine(
        Offset(leftPad - 4, topPad + 6),
        Offset(leftPad, topPad),
        axisPaint,
      );
      canvas.drawLine(
        Offset(leftPad + 4, topPad + 6),
        Offset(leftPad, topPad),
        axisPaint,
      );

      _drawAxisLabel(
        canvas,
        '0',
        leftPad,
        baselineY + 6,
        size.width,
        isBold: true,
      );
      final axisSymbol = spec.distType == DistributionType.fisherF ? 'F' : 'χ²';
      _drawAxisLabel(
        canvas,
        axisSymbol,
        rightEndX - 4,
        baselineY - 18,
        size.width,
        isBold: true,
      );
    } else {
      final zeroPx = toPixelX(0);
      canvas.drawLine(
        Offset(zeroPx, topPad + 4),
        Offset(zeroPx, baselineY),
        Paint()
          ..strokeWidth = 1.2
          ..color = axisColor.withAlpha(140),
      );
      final centerLabel = useActual
          ? spec.pointEstimate!.toStringAsFixed(2)
          : '0';
      _drawAxisLabel(
        canvas,
        centerLabel,
        zeroPx,
        baselineY + 6,
        size.width,
        color: useActual ? AppTheme.acceptRegionColor : textColor,
        isBold: useActual,
      );
    }

    void drawCriticalLine(double critVal, {double? boundVal}) {
      if (!critVal.isFinite || critVal < minX || critVal > maxX) return;
      final px = toPixelX(critVal);
      final py = toPixelY(_pdf(critVal));
      canvas.drawLine(
        Offset(px, py),
        Offset(px, baselineY),
        Paint()
          ..strokeWidth = 1.8
          ..color = AppTheme.rejectTailColor,
      );

      final labelVal = (useActual && boundVal != null && boundVal.isFinite)
          ? boundVal
          : critVal;
      _drawAxisLabel(
        canvas,
        labelVal.toStringAsFixed(3),
        px,
        baselineY + 6,
        size.width,
        color: AppTheme.rejectTailColor,
        isBold: true,
      );
    }

    drawCriticalLine(spec.leftCritical, boundVal: spec.actualLowerBound);
    drawCriticalLine(spec.rightCritical, boundVal: spec.actualUpperBound);

    if (spec.testStatistic != null && spec.testStatistic!.isFinite) {
      final clampedTest = spec.testStatistic!.clamp(minX, maxX);
      final px = toPixelX(clampedTest);
      canvas.drawLine(
        Offset(px, topPad),
        Offset(px, baselineY),
        Paint()
          ..strokeWidth = 2.0
          ..color = curveColor,
      );
      canvas.drawCircle(
        Offset(px, baselineY),
        4.5,
        Paint()..color = curveColor,
      );
      _drawAxisLabel(
        canvas,
        'Stat=${spec.testStatistic!.toStringAsFixed(2)}',
        px,
        topPad - 18,
        size.width,
        color: curveColor,
        isBold: true,
      );
    }
  }

  void _drawAxisLabel(
    Canvas canvas,
    String text,
    double centerX,
    double topY,
    double maxWidth, {
    Color? color,
    bool isBold = false,
  }) {
    final textPainter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: color ?? textColor,
          fontSize: 11.5,
          fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();

    final dx = (centerX - textPainter.width / 2).clamp(
      4.0,
      maxWidth - textPainter.width - 4.0,
    );
    textPainter.paint(canvas, Offset(dx, topY));
  }

  @override
  bool shouldRepaint(covariant DistributionPainter oldDelegate) {
    return oldDelegate.spec != spec ||
        oldDelegate.curveColor != curveColor ||
        oldDelegate.showActualScale != showActualScale;
  }
}
