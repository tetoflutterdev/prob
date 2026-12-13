import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/stat_result_row.dart';
import '../../../domain/entities/anova_result.dart';

class AnovaTableCard extends StatelessWidget {
  final AnovaResult result;

  const AnovaTableCard({super.key, required this.result});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final statusColor = result.isRejected
        ? AppTheme.rejectTailColor
        : AppTheme.acceptRegionColor;

    final decisionText = result.isRejected
        ? 'Decision: Reject H₀ (At least one mean differs)'
        : 'Decision: Accept H₀ (No significant difference)';

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: statusColor.withAlpha(35),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: statusColor.withAlpha(110)),
              ),
              child: Text(
                decisionText,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: statusColor,
                ),
              ),
            ),
            const SizedBox(height: 14),
            Text(
              'Treatments Summary',
              style: Theme.of(
                context,
              ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            _buildGroupsTable(context, colorScheme),
            const SizedBox(height: 16),
            Text(
              'ANOVA Table',
              style: Theme.of(
                context,
              ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            _buildAnovaTable(context, colorScheme),
            const SizedBox(height: 12),
            StatResultRow(
              label: 'F-Statistic (MSTR / MSE)',
              value: result.fStatistic.toStringAsFixed(4),
            ),
            StatResultRow(
              label:
                  'Critical Value F_(${result.alpha}, ${result.dfBetween}, ${result.dfWithin})',
              value: result.criticalF.toStringAsFixed(4),
            ),
            StatResultRow(
              label: 'P-Value',
              value:
                  '${result.pValue.toStringAsFixed(4)} (${result.pValue <= result.alpha ? "≤ α ⇒ Reject H₀" : "> α ⇒ Accept H₀"})',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGroupsTable(BuildContext context, ColorScheme colorScheme) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: Table(
        border: TableBorder.all(color: colorScheme.outlineVariant),
        columnWidths: const {
          0: FlexColumnWidth(2.2),
          1: FlexColumnWidth(1.0),
          2: FlexColumnWidth(1.4),
          3: FlexColumnWidth(1.4),
        },
        children: [
          TableRow(
            decoration: BoxDecoration(
              color: colorScheme.surfaceContainerHighest,
            ),
            children: const [
              _Cell('Treatment', isHeader: true),
              _Cell('nᵢ', isHeader: true, align: TextAlign.center),
              _Cell('Total (yᵢ.)', isHeader: true, align: TextAlign.end),
              _Cell('Mean (ȳᵢ.)', isHeader: true, align: TextAlign.end),
            ],
          ),
          for (final g in result.groups)
            TableRow(
              children: [
                _Cell(g.label),
                _Cell('${g.count}', align: TextAlign.center),
                _Cell(g.sum.toStringAsFixed(2), align: TextAlign.end),
                _Cell(g.mean.toStringAsFixed(2), align: TextAlign.end),
              ],
            ),
          TableRow(
            decoration: BoxDecoration(
              color: colorScheme.primaryContainer.withAlpha(70),
            ),
            children: [
              const _Cell('Grand Total / Mean', isBold: true),
              _Cell('${result.totalN}', isBold: true, align: TextAlign.center),
              _Cell(
                result.grandTotal.toStringAsFixed(2),
                isBold: true,
                align: TextAlign.end,
              ),
              _Cell(
                result.grandMean.toStringAsFixed(2),
                isBold: true,
                align: TextAlign.end,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAnovaTable(BuildContext context, ColorScheme colorScheme) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: Table(
        border: TableBorder.all(color: colorScheme.outlineVariant),
        columnWidths: const {
          0: FlexColumnWidth(2.3),
          1: FlexColumnWidth(1.4),
          2: FlexColumnWidth(0.9),
          3: FlexColumnWidth(1.4),
          4: FlexColumnWidth(1.2),
        },
        children: [
          TableRow(
            decoration: BoxDecoration(
              color: colorScheme.surfaceContainerHighest,
            ),
            children: const [
              _Cell('Source', isHeader: true),
              _Cell('SS', isHeader: true, align: TextAlign.end),
              _Cell('df', isHeader: true, align: TextAlign.center),
              _Cell('MS', isHeader: true, align: TextAlign.end),
              _Cell('F', isHeader: true, align: TextAlign.end),
            ],
          ),
          TableRow(
            children: [
              const _Cell('Between'),
              _Cell(result.sstr.toStringAsFixed(2), align: TextAlign.end),
              _Cell('${result.dfBetween}', align: TextAlign.center),
              _Cell(result.mstr.toStringAsFixed(2), align: TextAlign.end),
              _Cell(
                result.fStatistic.toStringAsFixed(3),
                isBold: true,
                align: TextAlign.end,
              ),
            ],
          ),
          TableRow(
            children: [
              const _Cell('Error (Within)'),
              _Cell(result.sse.toStringAsFixed(2), align: TextAlign.end),
              _Cell('${result.dfWithin}', align: TextAlign.center),
              _Cell(result.mse.toStringAsFixed(2), align: TextAlign.end),
              const _Cell('-', align: TextAlign.end),
            ],
          ),
          TableRow(
            decoration: BoxDecoration(color: colorScheme.surfaceContainerLow),
            children: [
              const _Cell('Total', isBold: true),
              _Cell(
                result.sst.toStringAsFixed(2),
                isBold: true,
                align: TextAlign.end,
              ),
              _Cell('${result.dfTotal}', isBold: true, align: TextAlign.center),
              const _Cell('-', align: TextAlign.end),
              const _Cell('-', align: TextAlign.end),
            ],
          ),
        ],
      ),
    );
  }
}

class _Cell extends StatelessWidget {
  final String text;
  final bool isHeader;
  final bool isBold;
  final TextAlign align;

  const _Cell(
    this.text, {
    this.isHeader = false,
    this.isBold = false,
    this.align = TextAlign.start,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      child: Text(
        text,
        textAlign: align,
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
          fontWeight: (isHeader || isBold)
              ? FontWeight.bold
              : FontWeight.normal,
        ),
      ),
    );
  }
}
