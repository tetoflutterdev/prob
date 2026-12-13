import 'package:flutter/material.dart';
import '../../../domain/entities/anova_result.dart';
import '../../../domain/usecases/anova/calculate_one_way_anova.dart';

class _AnovaGroupField {
  final TextEditingController labelCtrl;
  final TextEditingController valuesCtrl;

  _AnovaGroupField({required String label, required String values})
    : labelCtrl = TextEditingController(text: label),
      valuesCtrl = TextEditingController(text: values);

  void dispose() {
    labelCtrl.dispose();
    valuesCtrl.dispose();
  }
}

class AnovaForm extends StatefulWidget {
  final ValueChanged<AnovaResult> onResult;
  final ValueChanged<String?> onError;

  const AnovaForm({super.key, required this.onResult, required this.onError});

  @override
  State<AnovaForm> createState() => _AnovaFormState();
}

class _AnovaFormState extends State<AnovaForm> {
  double _alpha = 0.05;
  final List<_AnovaGroupField> _groups = [];

  @override
  void initState() {
    super.initState();
    _loadLecture8Example();
    WidgetsBinding.instance.addPostFrameCallback((_) => _calculate());
  }

  @override
  void dispose() {
    for (final g in _groups) {
      g.dispose();
    }
    super.dispose();
  }

  void _clearGroups() {
    for (final g in _groups) {
      g.dispose();
    }
    _groups.clear();
  }

  void _loadLecture8Example() {
    _clearGroups();
    _alpha = 0.05;
    _groups.addAll([
      _AnovaGroupField(
        label: 'First Row (F)',
        values: '82, 83, 97, 93, 55, 67, 53',
      ),
      _AnovaGroupField(
        label: 'Second Row (S)',
        values: '83, 78, 68, 61, 77, 54, 69, 51, 63',
      ),
      _AnovaGroupField(
        label: 'Third Row (T)',
        values: '38, 59, 55, 66, 45, 52, 52, 61',
      ),
    ]);
  }

  void _loadEqualMeansExample() {
    _clearGroups();
    _alpha = 0.05;
    _groups.addAll([
      _AnovaGroupField(label: 'Method A', values: '22, 24, 21, 25, 23'),
      _AnovaGroupField(label: 'Method B', values: '23, 22, 24, 21, 25'),
      _AnovaGroupField(label: 'Method C', values: '21, 23, 22, 24, 22'),
    ]);
  }

  void _addGroup() {
    setState(() {
      final idx = _groups.length + 1;
      _groups.add(_AnovaGroupField(label: 'Group $idx', values: ''));
    });
  }

  void _removeGroup(int index) {
    if (_groups.length <= 3) return;
    setState(() {
      _groups[index].dispose();
      _groups.removeAt(index);
    });
    _calculate();
  }

  void _calculate() {
    widget.onError(null);
    try {
      final groupsData = <List<double>>[];
      final groupLabels = <String>[];

      for (int i = 0; i < _groups.length; i++) {
        final rawText = _groups[i].valuesCtrl.text.trim();
        if (rawText.isEmpty) {
          throw Exception('أدخل قيم المجموعة رقم ${i + 1}.');
        }
        final parsed = rawText
            .split(RegExp(r'[,\s]+'))
            .where((e) => e.trim().isNotEmpty)
            .map(double.parse)
            .toList();
        groupsData.add(parsed);
        groupLabels.add(_groups[i].labelCtrl.text.trim());
      }

      final res = CalculateOneWayAnova.execute(
        groupsData: groupsData,
        groupLabels: groupLabels,
        alpha: _alpha,
      );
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
                'One-Way ANOVA (Lecture 8)',
                style: Theme.of(
                  context,
                ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
              ),
            ),
            PopupMenuButton<String>(
              tooltip: 'ANOVA Examples',
              icon: const Icon(Icons.auto_stories_outlined),
              onSelected: (key) {
                setState(() {
                  if (key == 'lec8_rows') {
                    _loadLecture8Example();
                  } else if (key == 'equal_means') {
                    _loadEqualMeansExample();
                  }
                });
                _calculate();
              },
              itemBuilder: (context) => const [
                PopupMenuItem(
                  value: 'lec8_rows',
                  child: Text('Lec 8 (p.19): Classroom Rows (Reject H₀)'),
                ),
                PopupMenuItem(
                  value: 'equal_means',
                  child: Text('Balanced Example: Equal Means (Accept H₀)'),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 8),
        for (int i = 0; i < _groups.length; i++) ...[
          Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: Theme.of(context).colorScheme.outlineVariant,
              ),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _groups[i].labelCtrl,
                        decoration: InputDecoration(
                          labelText: 'Treatment ${i + 1} Name',
                          isDense: true,
                        ),
                      ),
                    ),
                    if (_groups.length > 3) ...[
                      const SizedBox(width: 6),
                      IconButton(
                        tooltip: 'Remove Group',
                        icon: const Icon(Icons.delete_outline, size: 20),
                        onPressed: () => _removeGroup(i),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _groups[i].valuesCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Observations (comma or space separated)',
                    isDense: true,
                  ),
                ),
              ],
            ),
          ),
        ],
        OutlinedButton.icon(
          onPressed: _addGroup,
          icon: const Icon(Icons.add),
          label: const Text('Add Treatment Group (k + 1)'),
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
          icon: const Icon(Icons.table_rows_outlined),
          label: const Text('Run One-Way ANOVA'),
        ),
      ],
    );
  }
}
