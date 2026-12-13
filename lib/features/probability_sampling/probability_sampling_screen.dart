import 'package:flutter/material.dart';
import 'package:prob/features/solution_steps/solution_guide_spec.dart';
import 'package:prob/features/solution_steps/solution_steps_screen.dart';
import '../../core/widgets/charts/distribution_chart_widget.dart';
import '../../core/widgets/responsive_calc_layout.dart';
import '../../core/widgets/stat_result_row.dart';
import '../../domain/entities/anova_result.dart';
import '../../domain/entities/probability_result.dart';
import '../../domain/usecases/probability/calculate_probability.dart';
import 'widgets/anova_form.dart';
import 'widgets/anova_table_card.dart';

enum _ProbCategory { normalDist, samplingDist, anova }

enum _SamplingTarget { meanXBar, proportionPHat, varianceS2 }

class ProbabilitySamplingScreen extends StatefulWidget {
  const ProbabilitySamplingScreen({super.key});

  @override
  State<ProbabilitySamplingScreen> createState() =>
      _ProbabilitySamplingScreenState();
}

class _ProbabilitySamplingScreenState extends State<ProbabilitySamplingScreen> {
  _ProbCategory _category = _ProbCategory.normalDist;
  ProbQueryType _normalQuery = ProbQueryType.between;
  _SamplingTarget _samplingTarget = _SamplingTarget.proportionPHat;

  final _meanCtrl = TextEditingController(text: '100');
  final _stdCtrl = TextEditingController(text: '15');
  final _nCtrl = TextEditingController(text: '200');
  final _propCtrl = TextEditingController(text: '0.40');
  final _aCtrl = TextEditingController(text: '85');
  final _bCtrl = TextEditingController(text: '120');
  final _targetProbCtrl = TextEditingController(text: '0.95');

  ProbabilityResult? _probResult;
  AnovaResult? _anovaResult;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _calculateProbability();
  }

  @override
  void dispose() {
    _meanCtrl.dispose();
    _stdCtrl.dispose();
    _nCtrl.dispose();
    _propCtrl.dispose();
    _aCtrl.dispose();
    _bCtrl.dispose();
    _targetProbCtrl.dispose();
    super.dispose();
  }

  void _applyPreset(String key) {
    setState(() {
      if (key == 'lec1_p12') {
        _category = _ProbCategory.normalDist;
        _normalQuery = ProbQueryType.between;
        _meanCtrl.text = '100';
        _stdCtrl.text = '15';
        _aCtrl.text = '85';
        _bCtrl.text = '120';
      } else if (key == 'lec1_p14') {
        _category = _ProbCategory.normalDist;
        _normalQuery = ProbQueryType.inverseLeft;
        _meanCtrl.text = '0';
        _stdCtrl.text = '1';
        _targetProbCtrl.text = '0.95';
      } else if (key == 'lec3_p13') {
        _category = _ProbCategory.samplingDist;
        _samplingTarget = _SamplingTarget.proportionPHat;
        _normalQuery = ProbQueryType.greaterThan;
        _propCtrl.text = '0.40';
        _nCtrl.text = '200';
        _aCtrl.text = '0.45';
      }
    });
    _calculateProbability();
  }

  void _calculateProbability() {
    setState(() => _errorMessage = null);

    try {
      final ProbabilityResult res;
      if (_category == _ProbCategory.normalDist) {
        res = CalculateProbability.normal(
          mean: double.parse(_meanCtrl.text.trim()),
          stdDev: double.parse(_stdCtrl.text.trim()),
          queryType: _normalQuery,
          a: double.tryParse(_aCtrl.text.trim()),
          b: double.tryParse(_bCtrl.text.trim()),
          targetProb: double.tryParse(_targetProbCtrl.text.trim()),
        );
      } else if (_samplingTarget == _SamplingTarget.meanXBar) {
        res = CalculateProbability.samplingMean(
          mean: double.parse(_meanCtrl.text.trim()),
          stdDev: double.parse(_stdCtrl.text.trim()),
          n: int.parse(_nCtrl.text.trim()),
          queryType: _normalQuery,
          a: double.tryParse(_aCtrl.text.trim()),
          b: double.tryParse(_bCtrl.text.trim()),
          targetProb: double.tryParse(_targetProbCtrl.text.trim()),
        );
      } else if (_samplingTarget == _SamplingTarget.proportionPHat) {
        res = CalculateProbability.samplingProportion(
          p: double.parse(_propCtrl.text.trim()),
          n: int.parse(_nCtrl.text.trim()),
          queryType: _normalQuery,
          a: double.tryParse(_aCtrl.text.trim()),
          b: double.tryParse(_bCtrl.text.trim()),
          targetProb: double.tryParse(_targetProbCtrl.text.trim()),
        );
      } else {
        res = CalculateProbability.samplingVariance(
          sigma2: double.parse(_stdCtrl.text.trim()),
          n: int.parse(_nCtrl.text.trim()),
          isLessThan: _normalQuery == ProbQueryType.lessThan,
          targetS2: double.parse(_aCtrl.text.trim()),
        );
      }
      setState(() => _probResult = res);
    } catch (e) {
      setState(
        () => _errorMessage = e.toString().replaceFirst('Exception: ', ''),
      );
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
                      'Probabilities & ANOVA',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  if (_category != _ProbCategory.anova)
                    PopupMenuButton<String>(
                      tooltip: 'Lectures 1–3 Examples',
                      icon: const Icon(Icons.auto_stories_outlined),
                      onSelected: _applyPreset,
                      itemBuilder: (context) => const [
                        PopupMenuItem(
                          value: 'lec1_p12',
                          child: Text('Lec 1 (p.12): IQ P(85 < X < 120)'),
                        ),
                        PopupMenuItem(
                          value: 'lec1_p14',
                          child: Text('Lec 1 (p.14): Find k for P(Z < k)=0.95'),
                        ),
                        PopupMenuItem(
                          value: 'lec3_p13',
                          child: Text('Lec 3 (p.13): Smokers P(P̂ > 0.45)'),
                        ),
                      ],
                    ),
                ],
              ),
              const SizedBox(height: 10),
              SegmentedButton<_ProbCategory>(
                showSelectedIcon: false,
                segments: const [
                  ButtonSegment(
                    value: _ProbCategory.normalDist,
                    label: Text('Normal', maxLines: 1, softWrap: false),
                  ),
                  ButtonSegment(
                    value: _ProbCategory.samplingDist,
                    label: Text('Sampling', maxLines: 1, softWrap: false),
                  ),
                  ButtonSegment(
                    value: _ProbCategory.anova,
                    label: Text('ANOVA', maxLines: 1, softWrap: false),
                  ),
                ],
                selected: {_category},
                onSelectionChanged: (v) {
                  setState(() {
                    _category = v.first;
                    _errorMessage = null;
                  });
                  if (_category != _ProbCategory.anova) {
                    _calculateProbability();
                  }
                },
              ),
              const SizedBox(height: 12),
              if (_category == _ProbCategory.anova)
                AnovaForm(
                  onResult: (r) => setState(() => _anovaResult = r),
                  onError: (e) => setState(() => _errorMessage = e),
                )
              else
                _buildProbabilityInputs(),
            ],
          ),
        ),
      ),
      resultAndChartSection: _buildResult(context),
    );
  }

  Widget _buildProbabilityInputs() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_category == _ProbCategory.samplingDist) ...[
          SegmentedButton<_SamplingTarget>(
            showSelectedIcon: false,
            segments: const [
              ButtonSegment(
                value: _SamplingTarget.meanXBar,
                label: Text('Mean X̄', maxLines: 1, softWrap: false),
              ),
              ButtonSegment(
                value: _SamplingTarget.proportionPHat,
                label: Text('Prop P̂', maxLines: 1, softWrap: false),
              ),
              ButtonSegment(
                value: _SamplingTarget.varianceS2,
                label: Text('Var s²', maxLines: 1, softWrap: false),
              ),
            ],
            selected: {_samplingTarget},
            onSelectionChanged: (v) {
              setState(() => _samplingTarget = v.first);
              _calculateProbability();
            },
          ),
          const SizedBox(height: 12),
        ],
        if (_category == _ProbCategory.normalDist ||
            _samplingTarget == _SamplingTarget.meanXBar) ...[
          TextFormField(
            controller: _meanCtrl,
            decoration: const InputDecoration(labelText: 'Population Mean (μ)'),
            keyboardType: const TextInputType.numberWithOptions(
              decimal: true,
              signed: true,
            ),
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _stdCtrl,
            decoration: const InputDecoration(
              labelText: 'Population Std Dev (σ)',
            ),
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
          ),
        ] else if (_samplingTarget == _SamplingTarget.proportionPHat) ...[
          TextFormField(
            controller: _propCtrl,
            decoration: const InputDecoration(
              labelText: 'Population Proportion (P)',
            ),
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
          ),
        ] else ...[
          TextFormField(
            controller: _stdCtrl,
            decoration: const InputDecoration(
              labelText: 'Population Variance (σ²)',
            ),
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
          ),
        ],
        if (_category == _ProbCategory.samplingDist) ...[
          const SizedBox(height: 12),
          TextFormField(
            controller: _nCtrl,
            decoration: const InputDecoration(labelText: 'Sample Size (n)'),
            keyboardType: TextInputType.number,
          ),
        ],
        const SizedBox(height: 12),
        DropdownButtonFormField<ProbQueryType>(
          initialValue: _normalQuery,
          decoration: const InputDecoration(
            labelText: 'Probability Query Type',
          ),
          items: const [
            DropdownMenuItem(
              value: ProbQueryType.lessThan,
              child: Text('P(X < a) — Left Tail'),
            ),
            DropdownMenuItem(
              value: ProbQueryType.greaterThan,
              child: Text('P(X > a) — Right Tail'),
            ),
            DropdownMenuItem(
              value: ProbQueryType.between,
              child: Text('P(a < X < b) — Between'),
            ),
            DropdownMenuItem(
              value: ProbQueryType.inverseLeft,
              child: Text('Find k where P(X < k) = p'),
            ),
            DropdownMenuItem(
              value: ProbQueryType.inverseRight,
              child: Text('Find k where P(X > k) = p'),
            ),
          ],
          onChanged: (v) {
            if (v != null) {
              setState(() => _normalQuery = v);
              _calculateProbability();
            }
          },
        ),
        const SizedBox(height: 12),
        if (_normalQuery == ProbQueryType.inverseLeft ||
            _normalQuery == ProbQueryType.inverseRight)
          TextFormField(
            controller: _targetProbCtrl,
            decoration: const InputDecoration(
              labelText: 'Target Probability (p between 0 and 1)',
            ),
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
          )
        else ...[
          TextFormField(
            controller: _aCtrl,
            decoration: const InputDecoration(labelText: 'Value (a)'),
            keyboardType: const TextInputType.numberWithOptions(
              decimal: true,
              signed: true,
            ),
          ),
          if (_normalQuery == ProbQueryType.between) ...[
            const SizedBox(height: 12),
            TextFormField(
              controller: _bCtrl,
              decoration: const InputDecoration(labelText: 'Upper Value (b)'),
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
                signed: true,
              ),
            ),
          ],
        ],
        const SizedBox(height: 16),
        FilledButton.icon(
          onPressed: _calculateProbability,
          icon: const Icon(Icons.functions),
          label: const Text('Calculate Probability'),
        ),
      ],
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

    if (_category == _ProbCategory.anova) {
      final anova = _anovaResult;
      if (anova == null) return const SizedBox.shrink();
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AnovaTableCard(result: anova),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => SolutionStepsScreen(
                  guide: SolutionGuideSpec.fromAnova(anova),
                ),
              ),
            ),
            icon: const Icon(Icons.school_outlined),
            label: const Text('Show ANOVA Laws & Steps'),
          ),
          const SizedBox(height: 12),
          DistributionChartWidget(spec: anova.toPlotSpec()),
        ],
      );
    }

    final res = _probResult;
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
                if (res.conditionBadge != null) ...[
                  Chip(label: Text(res.conditionBadge!)),
                  const SizedBox(height: 8),
                ],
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
                    res.title,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                StatResultRow(
                  label: res.secondaryLabel,
                  value: res.secondaryValue,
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
                guide: SolutionGuideSpec.fromProbability(res),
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
