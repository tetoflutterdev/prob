import 'package:flutter/material.dart';
import '../../../domain/entities/hypothesis_result.dart';
import '../../../domain/usecases/hypothesis/test_proportion_hypothesis.dart';

class ProportionHypothesisForm extends StatefulWidget {
  final ValueChanged<HypothesisResult> onResult;
  final ValueChanged<String?> onError;

  const ProportionHypothesisForm({
    super.key,
    required this.onResult,
    required this.onError,
  });

  @override
  State<ProportionHypothesisForm> createState() =>
      _ProportionHypothesisFormState();
}

class _ProportionHypothesisFormState extends State<ProportionHypothesisForm> {
  HypothesisTail _tailType = HypothesisTail.twoTailed;
  bool _isCountInput = true;
  double _alpha = 0.05;

  final _p0Ctrl = TextEditingController(text: '0.60');
  final _xCtrl = TextEditingController(text: '136');
  final _pHatCtrl = TextEditingController(text: '0.68');
  final _nCtrl = TextEditingController(text: '200');

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _calculate());
  }

  @override
  void dispose() {
    _p0Ctrl.dispose();
    _xCtrl.dispose();
    _pHatCtrl.dispose();
    _nCtrl.dispose();
    super.dispose();
  }

  void _applyPreset(String key) {
    setState(() {
      if (key == 'prop_two_tail') {
        _isCountInput = true;
        _tailType = HypothesisTail.twoTailed;
        _alpha = 0.05;
        _p0Ctrl.text = '0.60';
        _xCtrl.text = '136';
        _nCtrl.text = '200';
      } else if (key == 'prop_left_tail') {
        _isCountInput = false;
        _tailType = HypothesisTail.left;
        _alpha = 0.01;
        _p0Ctrl.text = '0.25';
        _pHatCtrl.text = '0.18';
        _nCtrl.text = '300';
      }
    });
    _calculate();
  }

  void _calculate() {
    widget.onError(null);
    try {
      final p0 = double.parse(_p0Ctrl.text.trim());
      final n = int.parse(_nCtrl.text.trim());
      final HypothesisResult res;
      if (_isCountInput) {
        res = TestProportionHypothesis.fromCount(
          p0: p0,
          x: int.parse(_xCtrl.text.trim()),
          n: n,
          tailType: _tailType,
          alpha: _alpha,
        );
      } else {
        res = TestProportionHypothesis.fromProportion(
          p0: p0,
          pHat: double.parse(_pHatCtrl.text.trim()),
          n: n,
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
                'Test for Population Proportion (P)',
                style: Theme.of(
                  context,
                ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
              ),
            ),
            PopupMenuButton<String>(
              tooltip: 'Proportion Test Examples',
              icon: const Icon(Icons.auto_stories_outlined),
              onSelected: _applyPreset,
              itemBuilder: (context) => const [
                PopupMenuItem(
                  value: 'prop_two_tail',
                  child: Text('Two-Tailed: P₀=0.60, X=136, n=200'),
                ),
                PopupMenuItem(
                  value: 'prop_left_tail',
                  child: Text('Left-Tailed: P₀=0.25, P̂=0.18, n=300'),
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
              label: Text('P < P₀', maxLines: 1, softWrap: false),
            ),
            ButtonSegment(
              value: HypothesisTail.twoTailed,
              label: Text('P ≠ P₀', maxLines: 1, softWrap: false),
            ),
            ButtonSegment(
              value: HypothesisTail.right,
              label: Text('P > P₀', maxLines: 1, softWrap: false),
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
          title: const Text('Input Success Count (X) instead of P̂'),
          value: _isCountInput,
          onChanged: (v) {
            setState(() => _isCountInput = v);
            _calculate();
          },
        ),
        TextFormField(
          controller: _p0Ctrl,
          decoration: const InputDecoration(
            labelText: 'Hypothesized Proportion (P₀)',
          ),
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
        ),
        const SizedBox(height: 12),
        if (_isCountInput)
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
              labelText: 'Sample Proportion (P̂)',
            ),
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
          ),
        const SizedBox(height: 12),
        TextFormField(
          controller: _nCtrl,
          decoration: const InputDecoration(labelText: 'Sample Size (n)'),
          keyboardType: TextInputType.number,
        ),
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
          label: const Text('Test Proportion Hypothesis'),
        ),
      ],
    );
  }
}
