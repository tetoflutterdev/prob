import 'package:flutter/material.dart';
import '../../../domain/entities/distribution_plot_spec.dart';
import '../../theme/app_theme.dart';
import 'distribution_painter.dart';

class DistributionChartWidget extends StatefulWidget {
  final DistributionPlotSpec spec;

  const DistributionChartWidget({super.key, required this.spec});

  @override
  State<DistributionChartWidget> createState() =>
      _DistributionChartWidgetState();
}

class _DistributionChartWidgetState extends State<DistributionChartWidget> {
  bool _showActualScale = true;

  (String, String) _getDistributionHeader() {
    final spec = widget.spec;
    switch (spec.distType) {
      case DistributionType.normal:
        return _showActualScale &&
                spec.canToggleActualScale &&
                spec.pointEstimate != null
            ? (
                'Sampling Distribution',
                'N(${spec.pointEstimate!.toStringAsFixed(2)}, SE²)',
              )
            : ('Standard Normal Distribution', 'Z ~ N(0, 1)');
      case DistributionType.studentT:
        return _showActualScale && spec.canToggleActualScale
            ? ('Sample Mean Distribution', 't(df = ${spec.degreesOfFreedom})')
            : (
                'Student\'s t-Distribution',
                'T ~ t(df = ${spec.degreesOfFreedom})',
              );
      case DistributionType.chiSquare:
        return ('Chi-Square Distribution', 'χ²(df = ${spec.degreesOfFreedom})');
      case DistributionType.fisherF:
        return (
          'Fisher\'s F-Distribution',
          'F(d₁ = ${spec.degreesOfFreedom}, d₂ = ${spec.degreesOfFreedom2})',
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final spec = widget.spec;
    final colorScheme = Theme.of(context).colorScheme;
    final (distTitle, distFormula) = _getDistributionHeader();

    final acceptLabel = spec.isProbabilityMode
        ? 'Target Probability (${((1 - spec.alpha) * 100).toStringAsFixed(2)}%)'
        : 'Confidence / Accept (${((1 - spec.alpha) * 100).toStringAsFixed(1)}%)';

    final rejectLabel = spec.isProbabilityMode
        ? 'Complement Area (${(spec.alpha * 100).toStringAsFixed(2)}%)'
        : 'Critical Region (α = ${spec.alpha.toStringAsFixed(3)})';

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        distTitle,
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        distFormula,
                        maxLines: 1,
                        softWrap: false,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: colorScheme.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                if (spec.canToggleActualScale)
                  ActionChip(
                    visualDensity: VisualDensity.compact,
                    label: Text(_showActualScale ? 'Show Z/T' : 'Show Values'),
                    onPressed: () =>
                        setState(() => _showActualScale = !_showActualScale),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 16,
              runSpacing: 6,
              children: [
                _LegendItem(
                  color: AppTheme.acceptRegionColor,
                  label: acceptLabel,
                ),
                _LegendItem(
                  color: AppTheme.rejectTailColor,
                  label: rejectLabel,
                ),
              ],
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 230,
              width: double.infinity,
              child: CustomPaint(
                painter: DistributionPainter(
                  spec: spec,
                  showActualScale: _showActualScale,
                  axisColor: colorScheme.outline,
                  curveColor: colorScheme.primary,
                  textColor: colorScheme.onSurface,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LegendItem extends StatelessWidget {
  final Color color;
  final String label;

  const _LegendItem({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color.withAlpha(180),
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 6),
        Text(label, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}
