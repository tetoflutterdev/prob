import 'package:flutter/material.dart';
import 'package:prob/features/solution_steps/solution_guide_spec.dart';
import 'package:prob/features/solution_steps/solution_steps_screen.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/charts/distribution_chart_widget.dart';
import '../../core/widgets/responsive_calc_layout.dart';
import '../../core/widgets/stat_result_row.dart';
import '../../domain/entities/hypothesis_result.dart';
import 'widgets/mean_hypothesis_form.dart';
import 'widgets/proportion_hypothesis_form.dart';
import 'widgets/variance_hypothesis_form.dart';

enum _HypoTarget { mean, variance, proportion }

class HypothesisScreen extends StatefulWidget {
  const HypothesisScreen({super.key});

  @override
  State<HypothesisScreen> createState() => _HypothesisScreenState();
}

class _HypothesisScreenState extends State<HypothesisScreen> {
  _HypoTarget _target = _HypoTarget.mean;
  HypothesisResult? _result;
  String? _errorMessage;

  @override
  Widget build(BuildContext context) {
    return ResponsiveCalcLayout(
      inputSection: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Hypothesis Testing (Part 2)',
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              SegmentedButton<_HypoTarget>(
                showSelectedIcon: false,
                segments: const [
                  ButtonSegment(
                    value: _HypoTarget.mean,
                    label: Text('Mean (μ)', maxLines: 1, softWrap: false),
                  ),
                  ButtonSegment(
                    value: _HypoTarget.variance,
                    label: Text('Var (σ²)', maxLines: 1, softWrap: false),
                  ),
                  ButtonSegment(
                    value: _HypoTarget.proportion,
                    label: Text('Prop (P)', maxLines: 1, softWrap: false),
                  ),
                ],
                selected: {_target},
                onSelectionChanged: (v) {
                  setState(() {
                    _target = v.first;
                    _errorMessage = null;
                  });
                },
              ),
              const Divider(height: 24),
              if (_target == _HypoTarget.mean)
                MeanHypothesisForm(
                  onResult: (r) => setState(() => _result = r),
                  onError: (e) => setState(() => _errorMessage = e),
                )
              else if (_target == _HypoTarget.variance)
                VarianceHypothesisForm(
                  onResult: (r) => setState(() => _result = r),
                  onError: (e) => setState(() => _errorMessage = e),
                )
              else
                ProportionHypothesisForm(
                  onResult: (r) => setState(() => _result = r),
                  onError: (e) => setState(() => _errorMessage = e),
                ),
            ],
          ),
        ),
      ),
      resultAndChartSection: _buildResult(context),
    );
  }

  Widget _buildResult(BuildContext context) {
    if (_errorMessage != null) {
      return Card(
        color: Theme.of(context).colorScheme.errorContainer,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Text(_errorMessage!),
        ),
      );
    }
    final res = _result;
    if (res == null) return const SizedBox.shrink();

    final statusColor = res.isRejected
        ? AppTheme.rejectTailColor
        : AppTheme.acceptRegionColor;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (res.conditionNote != null) ...[
                  Chip(label: Text(res.conditionNote!)),
                  const SizedBox(height: 8),
                ],
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: statusColor.withAlpha(35),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: statusColor.withAlpha(110)),
                  ),
                  child: Text(
                    res.title,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: statusColor,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                StatResultRow(
                  label: 'Hypotheses',
                  value:
                      '${res.nullHypothesis}  |  ${res.alternativeHypothesis}',
                ),
                StatResultRow(label: 'Method', value: res.methodUsed),
                StatResultRow(
                  label: 'Test Statistic (${res.statisticSymbol})',
                  value: res.testStatistic.toStringAsFixed(4),
                ),
                if (res.leftCritical.isFinite)
                  StatResultRow(
                    label: 'Left Critical Value',
                    value: res.leftCritical.toStringAsFixed(3),
                  ),
                if (res.rightCritical.isFinite)
                  StatResultRow(
                    label: 'Right Critical Value',
                    value: res.rightCritical.toStringAsFixed(3),
                  ),
                StatResultRow(
                  label: 'P-Value',
                  value:
                      '${res.pValue.toStringAsFixed(4)} (${res.pValue <= res.alpha ? "≤ α ⇒ Reject H₀" : "> α ⇒ Accept H₀"})',
                ),
                if (res.correspondingCi != null)
                  StatResultRow(
                    label:
                        '${((1 - res.alpha) * 100).toStringAsFixed(0)}% CI Method',
                    value: res.correspondingCi!,
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
  onPressed: () => Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => SolutionStepsScreen(
        guide: SolutionGuideSpec.fromHypothesis(res),
      ),
    ),
  ),
  icon: const Icon(Icons.school_outlined),
  label: const Text('Show Laws & Step-by-Step Solution'),
),
        const SizedBox(height: 12),
        DistributionChartWidget(spec: res.toPlotSpec()),
      ],
    );
  }
}
