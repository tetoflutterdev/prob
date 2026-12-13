import 'package:flutter/material.dart';
import '../../../domain/entities/hypothesis_result.dart';
import '../../../domain/usecases/hypothesis/test_variance_hypothesis.dart';

class VarianceHypothesisForm extends StatefulWidget {
  final ValueChanged<HypothesisResult> onResult;
  final ValueChanged<String?> onError;

  const VarianceHypothesisForm({
    super.key,
    required this.onResult,
    required this.onError,
  });

  @override
  State<VarianceHypothesisForm> createState() => _VarianceHypothesisFormState();
}

class _VarianceHypothesisFormState extends State<VarianceHypothesisForm> {
  HypothesisTail _tailType = HypothesisTail.twoTailed;
  bool _isRawData = false;
  bool _isVarianceInput = true;
  bool _useLectureApprox = false;
  double _alpha = 0.05;

  final _sigma0Ctrl = TextEditingController(text: '4.0');
  final _nCtrl = TextEditingController(text: '20');
  final _sampleValCtrl = TextEditingController(text: '6.25');
  final _rawCtrl = TextEditingController(
    text: '12.1, 14.5, 11.8, 15.2, 13.4, 16.0, 12.9, 14.1, 11.5, 13.8',
  );

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _calculate());
  }

  @override
  void dispose() {
    _sigma0Ctrl.dispose();
    _nCtrl.dispose();
    _sampleValCtrl.dispose();
    _rawCtrl.dispose();
    super.dispose();
  }

  void _applyPreset(String key) {
    setState(() {
      if (key == 'var_two_tail') {
        _isRawData = false;
        _isVarianceInput = true;
        _tailType = HypothesisTail.twoTailed;
        _alpha = 0.05;
        _sigma0Ctrl.text = '4.0';
        _nCtrl.text = '20';
        _sampleValCtrl.text = '6.25';
      } else if (key == 'var_right_tail') {
        _isRawData = false;
        _isVarianceInput = false;
        _tailType = HypothesisTail.right;
        _alpha = 0.01;
        _sigma0Ctrl.text = '0.25';
        _nCtrl.text = '15';
        _sampleValCtrl.text = '0.72';
      }
    });
    _calculate();
  }

  void _calculate() {
    widget.onError(null);
    try {
      final sigma0Sq = double.parse(_sigma0Ctrl.text.trim());
      final HypothesisResult res;
      if (_isRawData) {
        final values = _rawCtrl.text
            .split(RegExp(r'[,\s]+'))
            .where((e) => e.trim().isNotEmpty)
            .map(double.parse)
            .toList();
        res = TestVarianceHypothesis.fromRawValues(
          sigma0Squared: sigma0Sq,
          values: values,
          tailType: _tailType,
          alpha: _alpha,
          useLectureNormalApprox: _useLectureApprox,
        );
      } else {
        res = TestVarianceHypothesis.fromSummary(
          sigma0Squared: sigma0Sq,
          n: int.parse(_nCtrl.text.trim()),
          sampleValue: double.parse(_sampleValCtrl.text.trim()),
          isVarianceInput: _isVarianceInput,
          tailType: _tailType,
          alpha: _alpha,
          useLectureNormalApprox: _useLectureApprox,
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
                'Test for Population Variance (σ²)',
                style: Theme.of(
                  context,
                ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
              ),
            ),
            PopupMenuButton<String>(
              tooltip: 'Variance Test Examples',
              icon: const Icon(Icons.auto_stories_outlined),
              onSelected: _applyPreset,
              itemBuilder: (context) => const [
                PopupMenuItem(
                  value: 'var_two_tail',
                  child: Text('Two-Tailed: σ₀²=4, s²=6.25, n=20'),
                ),
                PopupMenuItem(
                  value: 'var_right_tail',
                  child: Text('Right-Tailed: σ₀²=0.25, s=0.72, n=15'),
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
              label: Text('σ² < σ₀²', maxLines: 1, softWrap: false),
            ),
            ButtonSegment(
              value: HypothesisTail.twoTailed,
              label: Text('σ² ≠ σ₀²', maxLines: 1, softWrap: false),
            ),
            ButtonSegment(
              value: HypothesisTail.right,
              label: Text('σ² > σ₀²', maxLines: 1, softWrap: false),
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
          title: const Text('Enter Raw Sample Values'),
          value: _isRawData,
          onChanged: (v) {
            setState(() => _isRawData = v);
            _calculate();
          },
        ),
        TextFormField(
          controller: _sigma0Ctrl,
          decoration: const InputDecoration(
            labelText: 'Hypothesized Variance (σ₀²)',
          ),
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
        ),
        const SizedBox(height: 12),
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
            decoration: const InputDecoration(labelText: 'Sample Size (n)'),
            keyboardType: TextInputType.number,
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _sampleValCtrl,
            decoration: InputDecoration(
              labelText: _isVarianceInput
                  ? 'Sample Variance (s²)'
                  : 'Sample Std Dev (s)',
            ),
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
          ),
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Input is already Variance (s²)'),
            value: _isVarianceInput,
            onChanged: (v) {
              setState(() => _isVarianceInput = v ?? true);
              _calculate();
            },
          ),
        ],
        CheckboxListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Use Lec 2 Normal Approx when df > 30'),
          value: _useLectureApprox,
          onChanged: (v) {
            setState(() => _useLectureApprox = v ?? false);
            _calculate();
          },
        ),
        const SizedBox(height: 8),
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
          label: const Text('Test Variance Hypothesis'),
        ),
      ],
    );
  }
}
