import 'package:flutter/material.dart';
import 'package:prob/features/solution_steps/solution_guide_spec.dart';
import 'package:prob/features/solution_steps/solution_steps_screen.dart';
import '../../core/widgets/charts/distribution_chart_widget.dart';
import '../../core/widgets/confidence_interval_bar.dart';
import '../../core/widgets/responsive_calc_layout.dart';
import '../../core/widgets/stat_result_row.dart';
import '../../domain/entities/ci_result.dart';
import '../../domain/usecases/ci/calculate_proportion_ci.dart';

enum _PropMode { countX, directP, sampleSize }

class ProportionCiScreen extends StatefulWidget {
  const ProportionCiScreen({super.key});

  @override
  State<ProportionCiScreen> createState() => _ProportionCiScreenState();
}

class _ProportionCiScreenState extends State<ProportionCiScreen> {
  _PropMode _mode = _PropMode.countX;
  double _confidenceLevel = 0.95;

  final _xCtrl = TextEditingController(text: '340');
  final _pHatCtrl = TextEditingController(text: '0.24');
  final _nCtrl = TextEditingController(text: '500');
  final _errorCtrl = TextEditingController(text: '0.03');

  CiResult? _result;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _calculate();
  }

  @override
  void dispose() {
    _xCtrl.dispose();
    _pHatCtrl.dispose();
    _nCtrl.dispose();
    _errorCtrl.dispose();
    super.dispose();
  }

  void _applyPreset(String key) {
    setState(() {
      if (key == 'lec5_p5') {
        _mode = _PropMode.directP;
        _confidenceLevel = 0.95;
        _pHatCtrl.text = '0.24';
        _nCtrl.text = '100';
      } else if (key == 'lec5_p6') {
        _mode = _PropMode.countX;
        _confidenceLevel = 0.95;
        _xCtrl.text = '340';
        _nCtrl.text = '500';
      } else if (key == 'lec5_p7') {
        _mode = _PropMode.countX;
        _confidenceLevel = 0.95;
        _xCtrl.text = '200';
        _nCtrl.text = '1000';
      }
    });
    _calculate();
  }

  void _calculate() {
    setState(() => _errorMessage = null);
    try {
      final CiResult computed;
      switch (_mode) {
        case _PropMode.sampleSize:
          computed = CalculateProportionCi.requiredSampleSize(
            pEstimate: double.parse(_pHatCtrl.text.trim()),
            marginOfError: double.parse(_errorCtrl.text.trim()),
            confidenceLevel: _confidenceLevel,
          );
          break;
        case _PropMode.countX:
          computed = CalculateProportionCi.fromCount(
            x: int.parse(_xCtrl.text.trim()),
            n: int.parse(_nCtrl.text.trim()),
            confidenceLevel: _confidenceLevel,
          );
          break;
        case _PropMode.directP:
          computed = CalculateProportionCi.fromProportion(
            pHat: double.parse(_pHatCtrl.text.trim()),
            n: int.parse(_nCtrl.text.trim()),
            confidenceLevel: _confidenceLevel,
          );
          break;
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
                      'Population Proportion (P)',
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
                        value: 'lec5_p5',
                        child: Text('Lec 5 (p.5): P̂ = 0.24, n = 100'),
                      ),
                      PopupMenuItem(
                        value: 'lec5_p6',
                        child: Text('Lec 5 (p.6): X = 340, n = 500'),
                      ),
                      PopupMenuItem(
                        value: 'lec5_p7',
                        child: Text('Lec 5 (p.7): X = 200, n = 1000'),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 10),
              SegmentedButton<_PropMode>(
                showSelectedIcon: false,
                segments: const [
                  ButtonSegment(
                    value: _PropMode.countX,
                    label: Text('X & n', maxLines: 1, softWrap: false),
                  ),
                  ButtonSegment(
                    value: _PropMode.directP,
                    label: Text('P̂ & n', maxLines: 1, softWrap: false),
                  ),
                  ButtonSegment(
                    value: _PropMode.sampleSize,
                    label: Text('Find n', maxLines: 1, softWrap: false),
                  ),
                ],
                selected: {_mode},
                onSelectionChanged: (v) {
                  setState(() => _mode = v.first);
                  _calculate();
                },
              ),
              const SizedBox(height: 12),
              if (_mode == _PropMode.countX)
                TextFormField(
                  controller: _xCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Number of Successes (X)',
                  ),
                  keyboardType: TextInputType.number,
                )
              else
                TextFormField(
                  controller: _pHatCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Sample Proportion (P̂) [0.5 if unknown]',
                  ),
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                ),
              const SizedBox(height: 12),
              if (_mode == _PropMode.sampleSize)
                TextFormField(
                  controller: _errorCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Desired Margin of Error (e)',
                  ),
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                )
              else
                TextFormField(
                  controller: _nCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Sample Size (n)',
                  ),
                  keyboardType: TextInputType.number,
                ),
              const SizedBox(height: 12),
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
                label: Text(
                  _mode == _PropMode.sampleSize
                      ? 'Calculate Sample Size (n)'
                      : 'Calculate Proportion CI',
                ),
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
                    res.isSampleSizeMode
                        ? 'Required Sample Size:  n = ${res.pointEstimate.toInt()}'
                        : '${res.lowerBound.toStringAsFixed(4)}  <  P  <  ${res.upperBound.toStringAsFixed(4)}',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                ),
                if (!res.isSampleSizeMode) ...[
                  const SizedBox(height: 12),
                  ConfidenceIntervalBar(
                    parameterSymbol: res.parameterSymbol,
                    lowerBound: res.lowerBound,
                    pointEstimate: res.pointEstimate,
                    upperBound: res.upperBound,
                  ),
                ],
                const SizedBox(height: 12),
                if (!res.isSampleSizeMode) ...[
                  StatResultRow(
                    label: 'Sample Proportion (P̂)',
                    value: res.pointEstimate.toStringAsFixed(4),
                  ),
                  StatResultRow(
                    label: res.secondaryLabel!,
                    value: res.secondaryValue!,
                  ),
                  StatResultRow(
                    label: 'Standard Error (SE)',
                    value: res.standardError!.toStringAsFixed(4),
                  ),
                ] else ...[
                  StatResultRow(
                    label: res.secondaryLabel!,
                    value: res.secondaryValue!,
                  ),
                ],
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
