import 'package:flutter/material.dart';
import '../../core/widgets/charts/distribution_chart_widget.dart';
import '../../core/widgets/confidence_interval_bar.dart';
import '../../core/widgets/responsive_calc_layout.dart';
import '../../core/widgets/stat_result_row.dart';
import '../../domain/entities/ci_result.dart';
import '../../domain/usecases/ci/calculate_mean_ci.dart';
import '../solution_steps/solution_guide_spec.dart';
import '../solution_steps/solution_steps_screen.dart';

enum _MeanInputMode { summary, rawList, sums, sampleSize }

class MeanCiScreen extends StatefulWidget {
  const MeanCiScreen({super.key});

  @override
  State<MeanCiScreen> createState() => _MeanCiScreenState();
}

class _MeanCiScreenState extends State<MeanCiScreen> {
  _MeanInputMode _inputMode = _MeanInputMode.summary;
  bool _isSigmaKnown = true;
  double _confidenceLevel = 0.95;

  final _meanCtrl = TextEditingController(text: '15');
  final _stdCtrl = TextEditingController(text: '4');
  final _nCtrl = TextEditingController(text: '25');
  final _errorCtrl = TextEditingController(text: '0.05');
  final _rawCtrl = TextEditingController(
    text: '46.4, 46.1, 45.8, 47, 46.1, 45.9, 45.8, 46.9, 45.2, 46',
  );
  final _sumXCtrl = TextEditingController(text: '280');
  final _sumX2Ctrl = TextEditingController(text: '2100');

  CiResult? _result;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _calculate();
  }

  @override
  void dispose() {
    _meanCtrl.dispose();
    _stdCtrl.dispose();
    _nCtrl.dispose();
    _errorCtrl.dispose();
    _rawCtrl.dispose();
    _sumXCtrl.dispose();
    _sumX2Ctrl.dispose();
    super.dispose();
  }

  void _applyPreset(String presetKey) {
    setState(() {
      switch (presetKey) {
        case 'lec4_p8':
          _inputMode = _MeanInputMode.summary;
          _isSigmaKnown = true;
          _confidenceLevel = 0.95;
          _meanCtrl.text = '15';
          _stdCtrl.text = '4';
          _nCtrl.text = '25';
          break;
        case 'lec4_p10':
          _inputMode = _MeanInputMode.sums;
          _isSigmaKnown = false;
          _confidenceLevel = 0.95;
          _nCtrl.text = '40';
          _sumXCtrl.text = '280';
          _sumX2Ctrl.text = '2100';
          break;
        case 'lec4_p11':
          _inputMode = _MeanInputMode.summary;
          _isSigmaKnown = false;
          _confidenceLevel = 0.95;
          _meanCtrl.text = '7.38';
          _stdCtrl.text = '1.24';
          _nCtrl.text = '12';
          break;
        case 'lec4_p13':
          _inputMode = _MeanInputMode.summary;
          _isSigmaKnown = true;
          _confidenceLevel = 0.95;
          _meanCtrl.text = '780';
          _stdCtrl.text = '40';
          _nCtrl.text = '30';
          break;
        case 'lec4_p15':
          _inputMode = _MeanInputMode.sampleSize;
          _isSigmaKnown = true;
          _confidenceLevel = 0.95;
          _stdCtrl.text = '0.3';
          _errorCtrl.text = '0.05';
          break;
      }
    });
    _calculate();
  }

  List<double> _parseRawValues() {
    return _rawCtrl.text
        .split(RegExp(r'[,\s]+'))
        .where((e) => e.trim().isNotEmpty)
        .map(double.parse)
        .toList();
  }

  void _calculate() {
    setState(() => _errorMessage = null);

    try {
      final CiResult computed;
      switch (_inputMode) {
        case _MeanInputMode.sampleSize:
          computed = CalculateMeanCi.requiredSampleSize(
            stdDev: double.parse(_stdCtrl.text.trim()),
            marginOfError: double.parse(_errorCtrl.text.trim()),
            confidenceLevel: _confidenceLevel,
          );
          break;
        case _MeanInputMode.summary:
          computed = CalculateMeanCi.fromSummary(
            xBar: double.parse(_meanCtrl.text.trim()),
            stdDev: double.parse(_stdCtrl.text.trim()),
            n: int.parse(_nCtrl.text.trim()),
            isSigmaKnown: _isSigmaKnown,
            confidenceLevel: _confidenceLevel,
          );
          break;
        case _MeanInputMode.rawList:
          computed = CalculateMeanCi.fromRawValues(
            values: _parseRawValues(),
            knownSigma: _isSigmaKnown
                ? double.parse(_stdCtrl.text.trim())
                : null,
            confidenceLevel: _confidenceLevel,
          );
          break;
        case _MeanInputMode.sums:
          computed = CalculateMeanCi.fromSums(
            n: int.parse(_nCtrl.text.trim()),
            sumX: double.parse(_sumXCtrl.text.trim()),
            sumX2: double.parse(_sumX2Ctrl.text.trim()),
            knownSigma: _isSigmaKnown
                ? double.parse(_stdCtrl.text.trim())
                : null,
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
      inputSection: _buildInputCard(context),
      resultAndChartSection: _buildResultSection(context),
    );
  }

  Widget _buildInputCard(BuildContext context) {
    return Card(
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
                    'Population Mean (μ)',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                PopupMenuButton<String>(
                  tooltip: 'Lecture 4 Examples',
                  icon: const Icon(Icons.auto_stories_outlined),
                  onSelected: _applyPreset,
                  itemBuilder: (context) => const [
                    PopupMenuItem(
                      value: 'lec4_p8',
                      child: Text('Lec 4 (p.8): σ Known, n=25'),
                    ),
                    PopupMenuItem(
                      value: 'lec4_p10',
                      child: Text('Lec 4 (p.10): Sums Σx, Σx²'),
                    ),
                    PopupMenuItem(
                      value: 'lec4_p11',
                      child: Text('Lec 4 (p.11): Student-t, n=12'),
                    ),
                    PopupMenuItem(
                      value: 'lec4_p13',
                      child: Text('Lec 4 (p.13): حل بنفسك (Bulbs)'),
                    ),
                    PopupMenuItem(
                      value: 'lec4_p15',
                      child: Text('Lec 4 (p.15): Sample Size (n)'),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 10),
            SegmentedButton<_MeanInputMode>(
              showSelectedIcon: false,
              segments: const [
                ButtonSegment(
                  value: _MeanInputMode.summary,
                  label: Text('Summary', maxLines: 1, softWrap: false),
                ),
                ButtonSegment(
                  value: _MeanInputMode.rawList,
                  label: Text('Raw', maxLines: 1, softWrap: false),
                ),
                ButtonSegment(
                  value: _MeanInputMode.sums,
                  label: Text('Σx, Σx²', maxLines: 1, softWrap: false),
                ),
                ButtonSegment(
                  value: _MeanInputMode.sampleSize,
                  label: Text('Find n', maxLines: 1, softWrap: false),
                ),
              ],
              selected: {_inputMode},
              onSelectionChanged: (val) {
                setState(() => _inputMode = val.first);
                _calculate();
              },
            ),
            const SizedBox(height: 12),
            if (_inputMode != _MeanInputMode.sampleSize) ...[
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Population σ is Known'),
                subtitle: Text(
                  _isSigmaKnown
                      ? 'Uses Z-table regardless of sample size'
                      : 'Uses Z if n ≥ 30, or Student-t if n < 30',
                ),
                value: _isSigmaKnown,
                onChanged: (v) {
                  setState(() => _isSigmaKnown = v);
                  _calculate();
                },
              ),
              const Divider(),
            ],
            const SizedBox(height: 8),
            if (_inputMode == _MeanInputMode.sampleSize) ...[
              TextFormField(
                controller: _stdCtrl,
                decoration: const InputDecoration(
                  labelText: 'Standard Deviation (σ or s)',
                ),
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _errorCtrl,
                decoration: const InputDecoration(
                  labelText: 'Desired Margin of Error (e)',
                ),
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
              ),
            ] else if (_inputMode == _MeanInputMode.summary) ...[
              TextFormField(
                controller: _meanCtrl,
                decoration: const InputDecoration(
                  labelText: 'Sample Mean (X̄)',
                ),
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                  signed: true,
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _stdCtrl,
                decoration: InputDecoration(
                  labelText: _isSigmaKnown
                      ? 'Population Std Dev (σ)'
                      : 'Sample Std Dev (s)',
                ),
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _nCtrl,
                decoration: const InputDecoration(labelText: 'Sample Size (n)'),
                keyboardType: TextInputType.number,
              ),
            ] else if (_inputMode == _MeanInputMode.rawList) ...[
              TextFormField(
                controller: _rawCtrl,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Sample Values (comma or space separated)',
                ),
              ),
              if (_isSigmaKnown) ...[
                const SizedBox(height: 12),
                TextFormField(
                  controller: _stdCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Population Std Dev (σ)',
                  ),
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                ),
              ],
            ] else ...[
              TextFormField(
                controller: _nCtrl,
                decoration: const InputDecoration(labelText: 'Sample Size (n)'),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _sumXCtrl,
                decoration: const InputDecoration(
                  labelText: 'Sum of Values (Σx)',
                ),
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                  signed: true,
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _sumX2Ctrl,
                decoration: const InputDecoration(
                  labelText: 'Sum of Squares (Σx²)',
                ),
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
              ),
              if (_isSigmaKnown) ...[
                const SizedBox(height: 12),
                TextFormField(
                  controller: _stdCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Population Std Dev (σ)',
                  ),
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                ),
              ],
            ],
            const SizedBox(height: 16),
            Text(
              'Confidence Level (1 - α): ${(_confidenceLevel * 100).toStringAsFixed(0)}%',
              style: Theme.of(context).textTheme.labelLarge,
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
              label: Text(
                _inputMode == _MeanInputMode.sampleSize
                    ? 'Calculate Sample Size (n)'
                    : 'Calculate CI',
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResultSection(BuildContext context) {
    if (_errorMessage != null) {
      return Card(
        color: Theme.of(context).colorScheme.errorContainer,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Text(
            _errorMessage!,
            style: TextStyle(
              color: Theme.of(context).colorScheme.onErrorContainer,
            ),
          ),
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
                const SizedBox(height: 4),
                Chip(label: Text(res.methodUsed)),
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
                        : '${res.lowerBound.toStringAsFixed(4)}  <  μ  <  ${res.upperBound.toStringAsFixed(4)}',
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
                    label: 'Point Estimate (X̄)',
                    value: res.pointEstimate.toStringAsFixed(4),
                  ),
                  StatResultRow(
                    label: res.secondaryLabel ?? 'Critical Value',
                    value: res.secondaryValue ?? '-',
                  ),
                  StatResultRow(
                    label: 'Standard Error (SE)',
                    value: res.standardError?.toStringAsFixed(4) ?? '-',
                  ),
                  StatResultRow(
                    label: 'Interval Width (UCL - LCL)',
                    value: (res.upperBound - res.lowerBound).toStringAsFixed(4),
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
