import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class ConfidenceIntervalBar extends StatelessWidget {
  final String parameterSymbol;
  final double lowerBound;
  final double pointEstimate;
  final double upperBound;

  const ConfidenceIntervalBar({
    super.key,
    required this.parameterSymbol,
    required this.lowerBound,
    required this.pointEstimate,
    required this.upperBound,
  });

  @override
  Widget build(BuildContext context) {
    if (!lowerBound.isFinite || !upperBound.isFinite) {
      return const SizedBox.shrink();
    }

    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 8),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest.withAlpha(90),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colorScheme.outlineVariant),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Lower = ${lowerBound.toStringAsFixed(3)}',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: colorScheme.primary,
                ),
              ),
              Text(
                'Est = ${pointEstimate.toStringAsFixed(3)}',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppTheme.acceptRegionColor,
                ),
              ),
              Text(
                'Upper = ${upperBound.toStringAsFixed(3)}',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: colorScheme.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          SizedBox(
            height: 36,
            width: double.infinity,
            child: CustomPaint(
              painter: _IntervalBarPainter(
                lower: lowerBound,
                estimate: pointEstimate,
                upper: upperBound,
                intervalColor: colorScheme.primary,
                dotColor: AppTheme.acceptRegionColor,
                axisColor: colorScheme.outline,
                textColor: colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _IntervalBarPainter extends CustomPainter {
  final double lower;
  final double estimate;
  final double upper;
  final Color intervalColor;
  final Color dotColor;
  final Color axisColor;
  final Color textColor;

  _IntervalBarPainter({
    required this.lower,
    required this.estimate,
    required this.upper,
    required this.intervalColor,
    required this.dotColor,
    required this.axisColor,
    required this.textColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    const double pad = 18.0;
    final double width = size.width - pad * 2;
    if (width <= 0) return;

    final span = (upper - lower).abs();
    final margin = span > 0 ? span * 0.25 : 1.0;
    final minVal = lower - margin;
    final maxVal = upper + margin;

    double toX(double v) => pad + ((v - minVal) / (maxVal - minVal)) * width;

    final xLower = toX(lower);
    final xEst = toX(estimate.clamp(lower, upper));
    final xUpper = toX(upper);

    const double barY = 10.0;
    const double axisY = 23.0;

    // خط الفترة والحدود الجانبية [---•---]
    final barPaint = Paint()
      ..color = intervalColor
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round;

    canvas.drawLine(Offset(xLower, barY), Offset(xUpper, barY), barPaint);
    canvas.drawLine(
      Offset(xLower, barY - 5),
      Offset(xLower, barY + 5),
      barPaint,
    );
    canvas.drawLine(
      Offset(xUpper, barY - 5),
      Offset(xUpper, barY + 5),
      barPaint,
    );

    // نقطة التقدير
    canvas.drawCircle(Offset(xEst, barY), 4.5, Paint()..color = dotColor);

    // خط الأعداد السفلي والتدريجات
    final axisPaint = Paint()
      ..color = axisColor
      ..strokeWidth = 1.2;
    canvas.drawLine(
      Offset(pad, axisY),
      Offset(size.width - pad, axisY),
      axisPaint,
    );

    final ticks = [minVal, lower, upper, maxVal];
    for (final t in ticks) {
      final tx = toX(t);
      canvas.drawLine(Offset(tx, axisY), Offset(tx, axisY + 4), axisPaint);
    }

    _drawTickText(
      canvas,
      lower.toStringAsFixed(2),
      xLower,
      axisY + 5,
      size.width,
    );
    _drawTickText(
      canvas,
      upper.toStringAsFixed(2),
      xUpper,
      axisY + 5,
      size.width,
    );
  }

  void _drawTickText(
    Canvas canvas,
    String text,
    double centerX,
    double topY,
    double maxWidth,
  ) {
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(color: textColor, fontSize: 10),
      ),
      textDirection: TextDirection.ltr,
    )..layout();

    final dx = (centerX - tp.width / 2).clamp(2.0, maxWidth - tp.width - 2.0);
    tp.paint(canvas, Offset(dx, topY));
  }

  @override
  bool shouldRepaint(covariant _IntervalBarPainter oldDelegate) {
    return oldDelegate.lower != lower ||
        oldDelegate.upper != upper ||
        oldDelegate.estimate != estimate ||
        oldDelegate.intervalColor != intervalColor;
  }
}
