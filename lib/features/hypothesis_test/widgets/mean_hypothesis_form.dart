import 'package:flutter/material.dart';
import '../../../domain/entities/hypothesis_result.dart';
import '../../../domain/usecases/hypothesis/test_mean_hypothesis.dart';

class MeanHypothesisForm extends StatefulWidget {
  final ValueChanged<HypothesisResult> onResult;
  final ValueChanged<String?> onError;

  const MeanHypothesisForm({
    super.key,
    required this.onResult,
    required this.onError,
  });

  @override
  State<MeanHypothesisForm> createState() => _MeanHypothesisFormState();
}

class _MeanHypothesisFormState extends State<MeanHypothesisForm> {
  HypothesisTail _tailType = HypothesisTail.right;
  bool _isSigmaKnown = true;
  bool _isRawData = false;
  double _alpha = 0.05;

  final _mu0Ctrl = TextEditingController(text: '42000');
  final _xBarCtrl = TextEditingController(text: '43260');
  final _stdCtrl = TextEditingController(text: '5230');
  final _nCtrl = TextEditingController(text: '30');
  final _rawCtrl = TextEditingController(
    text:
        '60, 70, 75, 55, 80, 55, 50, 40, 80, 70, 50, 95, 120, 90, 75, 85, 80, 60, 110, 65, 80, 85, 85, 95, 75, 60, 90, 90, 60, 45, 110, 85, 45, 90, 70, 70',
  );

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _calculate());
  }

  @override
  void dispose() {
    _mu0Ctrl.dispose();
    _xBarCtrl.dispose();
    _stdCtrl.dispose();
    _nCtrl.dispose();
    _rawCtrl.dispose();
    super.dispose();
  }

  void _applyPreset(String key) {
    setState(() {
      if (key == 'lec6_p15') {
        _isRawData = false;
        _isSigmaKnown = true;
        _tailType = HypothesisTail.right;
        _alpha = 0.05;
        _mu0Ctrl.text = '42000';
        _xBarCtrl.text = '43260';
        _stdCtrl.text = '5230';
        _nCtrl.text = '30';
      } else if (key == 'lec6_p17') {
        _isRawData = true;
        _isSigmaKnown = true;
        _tailType = HypothesisTail.left;
        _alpha = 0.10;
        _mu0Ctrl.text = '80';
        _stdCtrl.text = '19.2';
      }
    });
    _calculate();
  }

  void _calculate() {
    widget.onError(null);
    try {
      final mu0 = double.parse(_mu0Ctrl.text.trim());
      final HypothesisResult res;
      if (_isRawData) {
        final values = _rawCtrl.text
            .split(RegExp(r'[,\s]+'))
            .where((e) => e.trim().isNotEmpty)
            .map(double.parse)
            .toList();
        res = TestMeanHypothesis.fromRawValues(
          mu0: mu0,
          values: values,
          knownSigma: _isSigmaKnown ? double.parse(_stdCtrl.text.trim()) : null,
          tailType: _tailType,
          alpha: _alpha,
        );
      } else {
        res = TestMeanHypothesis.fromSummary(
          mu0: mu0,
          xBar: double.parse(_xBarCtrl.text.trim()),
          stdDev: double.parse(_stdCtrl.text.trim()),
          n: int.parse(_nCtrl.text.trim()),
          isSigmaKnown: _isSigmaKnown,
          tailType: _tailType,
          alpha: _alpha,
        );
      }
      widget.onResult(res);
    } catch (e) {
      widget.onError(e.toString().replaceFirst('Exception: ', ''));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                'Test for Population Mean (μ)',
                style: Theme.of(
                  context,
                ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
              ),
            ),
            PopupMenuButton<String>(
              tooltip: 'Lecture 6 Examples',
              icon: const Icon(Icons.auto_stories_outlined),
              onSelected: _applyPreset,
              itemBuilder: (context) => const [
                PopupMenuItem(
                  value: 'lec6_p15',
                  child: Text('Lec 6 (p.15): Professors Salary'),
                ),
                PopupMenuItem(
                  value: 'lec6_p17',
                  child: Text('Lec 6 (p.17): 36 Shoes (Raw Data)'),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 8),
        SegmentedButton<HypothesisTail>(
          showSelectedIcon: false,
          segments: const [
            ButtonSegment(
              value: HypothesisTail.left,
              label: Text('μ < μ₀', maxLines: 1, softWrap: false),
            ),
            ButtonSegment(
              value: HypothesisTail.twoTailed,
              label: Text('μ ≠ μ₀', maxLines: 1, softWrap: false),
            ),
            ButtonSegment(
              value: HypothesisTail.right,
              label: Text('μ > μ₀', maxLines: 1, softWrap: false),
            ),
          ],
          selected: {_tailType},
          onSelectionChanged: (v) {
            setState(() => _tailType = v.first);
            _calculate();
          },
        ),
        const SizedBox(height: 8),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Population σ is Known'),
          value: _isSigmaKnown,
          onChanged: (v) {
            setState(() => _isSigmaKnown = v);
            _calculate();
          },
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Enter Raw Sample Values'),
          value: _isRawData,
          onChanged: (v) {
            setState(() => _isRawData = v);
            _calculate();
          },
        ),
        TextFormField(
          controller: _mu0Ctrl,
          decoration: const InputDecoration(
            labelText: 'Hypothesized Mean (μ₀)',
          ),
          keyboardType: const TextInputType.numberWithOptions(
            decimal: true,
            signed: true,
          ),
        ),
        const SizedBox(height: 12),
        if (_isRawData) ...[
          TextFormField(
            controller: _rawCtrl,
            maxLines: 3,
            decoration: const InputDecoration(
              labelText: 'Sample Values (comma/space separated)',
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
            controller: _xBarCtrl,
            decoration: const InputDecoration(labelText: 'Sample Mean (X̄)'),
            keyboardType: const TextInputType.numberWithOptions(
              decimal: true,
              signed: true,
            ),
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _stdCtrl,
            decoration: InputDecoration(
              labelText: _isSigmaKnown ? 'Population σ' : 'Sample s',
            ),
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _nCtrl,
            decoration: const InputDecoration(labelText: 'Sample Size (n)'),
            keyboardType: TextInputType.number,
          ),
        ],
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          children: [0.10, 0.05, 0.01].map((a) {
            return ChoiceChip(
              label: Text('α = $a'),
              selected: _alpha == a,
              onSelected: (_) {
                setState(() => _alpha = a);
                _calculate();
              },
            );
          }).toList(),
        ),
        const SizedBox(height: 16),
        FilledButton.icon(
          onPressed: _calculate,
          icon: const Icon(Icons.rule),
          label: const Text('Test Mean Hypothesis'),
        ),
      ],
    );
  }
}
