import 'package:flutter/material.dart';
import 'package:prob/features/solution_steps/solution_guide_spec.dart';
import 'package:prob/features/solution_steps/solution_steps_screen.dart';
import '../../core/widgets/charts/distribution_chart_widget.dart';
import '../../core/widgets/confidence_interval_bar.dart';
import '../../core/widgets/responsive_calc_layout.dart';
import '../../core/widgets/stat_result_row.dart';
import '../../domain/entities/ci_result.dart';
import '../../domain/usecases/ci/calculate_variance_ci.dart';

class VarianceCiScreen extends StatefulWidget {
  const VarianceCiScreen({super.key});

  @override
  State<VarianceCiScreen> createState() => _VarianceCiScreenState();
}

class _VarianceCiScreenState extends State<VarianceCiScreen> {
  bool _isRawData = false;
  bool _isVarianceInput = false;
  bool _useLectureApprox = false;
  double _confidenceLevel = 0.95;

  final _nCtrl = TextEditingController(text: '30');
  final _sCtrl = TextEditingController(text: '2.4');
  final _rawCtrl = TextEditingController(
    text: '46.4, 46.1, 45.8, 47, 46.1, 45.9, 45.8, 46.9, 45.2, 46',
  );

  CiResult? _result;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _calculate();
  }

  @override
  void dispose() {
    _nCtrl.dispose();
    _sCtrl.dispose();
    _rawCtrl.dispose();
    super.dispose();
  }

  void _applyPreset(String key) {
    setState(() {
      if (key == 'lec5_p10') {
        _isRawData = true;
        _confidenceLevel = 0.95;
        _rawCtrl.text =
            '46.4, 46.1, 45.8, 47, 46.1, 45.9, 45.8, 46.9, 45.2, 46';
      } else if (key == 'lec5_p12') {
        _isRawData = false;
        _isVarianceInput = false;
        _confidenceLevel = 0.95;
        _nCtrl.text = '30';
        _sCtrl.text = '2.4';
      }
    });
    _calculate();
  }

  void _calculate() {
    setState(() => _errorMessage = null);
    try {
      final CiResult computed;
      if (_isRawData) {
        final values = _rawCtrl.text
            .split(RegExp(r'[,\s]+'))
            .where((e) => e.trim().isNotEmpty)
            .map(double.parse)
            .toList();
        computed = CalculateVarianceCi.fromRawValues(
          values: values,
          confidenceLevel: _confidenceLevel,
          useLectureNormalApprox: _useLectureApprox,
        );
      } else {
        computed = CalculateVarianceCi.fromSummary(
          n: int.parse(_nCtrl.text.trim()),
          value: double.parse(_sCtrl.text.trim()),
          isVarianceInput: _isVarianceInput,
          confidenceLevel: _confidenceLevel,
          useLectureNormalApprox: _useLectureApprox,
        );
      }
      setState(() => _result = computed);
    } catch (e) {
      setState(() {
        _errorMessage = e.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return ResponsiveCalcLayout(
      inputSection: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      'Variance (σ²) & Std Dev (σ)',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  PopupMenuButton<String>(
                    tooltip: 'Lecture 5 Examples',
                    icon: const Icon(Icons.auto_stories_outlined),
                    onSelected: _applyPreset,
                    itemBuilder: (context) => const [
                      PopupMenuItem(
                        value: 'lec5_p10',
                        child: Text('Lec 5 (p.10): 10 Seed Packages'),
                      ),
                      PopupMenuItem(
                        value: 'lec5_p12',
                        child: Text('Lec 5 (p.12): 30 Men Heights'),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 8),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Enter Raw Sample Values'),
                value: _isRawData,
                onChanged: (v) {
                  setState(() => _isRawData = v);
                  _calculate();
                },
              ),
              if (_isRawData)
                TextFormField(
                  controller: _rawCtrl,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Sample Values (comma/space separated)',
                  ),
                )
              else ...[
                TextFormField(
                  controller: _nCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Sample Size (n)',
                  ),
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _sCtrl,
                  decoration: InputDecoration(
                    labelText: _isVarianceInput
                        ? 'Sample Variance (s²)'
                        : 'Sample Std Dev (s)',
                  ),
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                ),
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Input is already Variance (s²)'),
                  value: _isVarianceInput,
                  onChanged: (v) {
                    setState(() => _isVarianceInput = v ?? false);
                    _calculate();
                  },
                ),
              ],
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Use Lec 2 Normal Approx when df > 30'),
                subtitle: const Text('χ² ≈ 0.5 · (Z + √(2v - 1))²'),
                value: _useLectureApprox,
                onChanged: (v) {
                  setState(() => _useLectureApprox = v ?? false);
                  _calculate();
                },
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [0.90, 0.95, 0.98, 0.99].map((level) {
                  return ChoiceChip(
                    label: Text('${(level * 100).toStringAsFixed(0)}%'),
                    selected: _confidenceLevel == level,
                    onSelected: (_) {
                      setState(() => _confidenceLevel = level);
                      _calculate();
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: _calculate,
                icon: const Icon(Icons.calculate),
                label: const Text('Calculate Variance CI'),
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

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  res.title,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Theme.of(
                      context,
                    ).colorScheme.primaryContainer.withAlpha(110),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: SelectableText(
                    '${res.lowerBound.toStringAsFixed(4)}  <  σ²  <  ${res.upperBound.toStringAsFixed(4)}',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                ConfidenceIntervalBar(
                  parameterSymbol: res.parameterSymbol,
                  lowerBound: res.lowerBound,
                  pointEstimate: res.pointEstimate,
                  upperBound: res.upperBound,
                ),
                const SizedBox(height: 12),
                StatResultRow(
                  label: 'Sample Variance (s²)',
                  value: res.pointEstimate.toStringAsFixed(5),
                ),
                StatResultRow(
                  label: 'χ²_(1 - α/2, df) [Left]',
                  value: res.leftCritical.toStringAsFixed(3),
                ),
                StatResultRow(
                  label: 'χ²_(α/2, df) [Right]',
                  value: res.rightCritical.toStringAsFixed(3),
                ),
                StatResultRow(
                  label: res.secondaryLabel!,
                  value: res.secondaryValue!,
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
              builder: (_) =>
                  SolutionStepsScreen(guide: SolutionGuideSpec.fromCi(res)),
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
