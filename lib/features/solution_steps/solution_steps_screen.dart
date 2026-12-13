import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/math_formula_widgets.dart';
import 'solution_guide_spec.dart';

class SolutionStepsScreen extends StatelessWidget {
  final SolutionGuideSpec guide;

  const SolutionStepsScreen({super.key, required this.guide});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final goldAccent = isDark ? AppTheme.imperialGold : AppTheme.burnishedGold;

    final bannerColor = guide.isPositiveOutcome == null
        ? goldAccent
        : (guide.isPositiveOutcome!
              ? AppTheme.statusAcceptColor(Theme.of(context).brightness)
              : AppTheme.rejectTailColor);

    return Scaffold(
      appBar: AppBar(title: const Text('Lecture Formulas & Steps')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 820),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // ترويسة شبيهة بسلايدات المحاضرة
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: colorScheme.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: goldAccent, width: 1.4),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.school_rounded, color: goldAccent, size: 22),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            guide.screenTitle,
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      guide.subtitle,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: goldAccent,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: bannerColor.withAlpha(32),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: bannerColor.withAlpha(130)),
                      ),
                      child: SelectableText(
                        guide.finalAnswerBanner,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: bannerColor,
                            ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // خطوات الحل بالقوانين المرسومة
              for (int i = 0; i < guide.blocks.length; i++) ...[
                _LectureBlockCard(
                  index: i + 1,
                  block: guide.blocks[i],
                  goldAccent: goldAccent,
                ),
                const SizedBox(height: 12),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _LectureBlockCard extends StatelessWidget {
  final int index;
  final LectureStepBlock block;
  final Color goldAccent;

  const _LectureBlockCard({
    required this.index,
    required this.block,
    required this.goldAccent,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: block.isFinalConclusion
              ? goldAccent
              : colorScheme.outlineVariant,
          width: block.isFinalConclusion ? 1.5 : 1,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 13,
                  backgroundColor: colorScheme.primary,
                  child: Text(
                    '$index',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    block.stepTitle,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: goldAccent,
                    ),
                  ),
                ),
              ],
            ),

            // صندوق القانون المرسوم (بسط ومقام وجذور)
            if (block.lawFormula != null) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: colorScheme.surfaceContainerHighest.withAlpha(110),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: goldAccent.withAlpha(120)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (block.lawName != null) ...[
                      Text(
                        block.lawName!,
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: goldAccent,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                    ],
                    MathExpressionView(nodes: block.lawFormula!, fontSize: 16),
                    if (block.substitutionFormula != null) ...[
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Divider(
                          height: 1,
                          color: colorScheme.outlineVariant,
                        ),
                      ),
                      MathExpressionView(
                        nodes: block.substitutionFormula!,
                        fontSize: 15,
                        defaultColor: colorScheme.primary,
                      ),
                    ],
                  ],
                ),
              ),
            ],

            if (block.explanation.trim().isNotEmpty) ...[
              const SizedBox(height: 12),
              SelectableText(
                block.explanation,
                style: Theme.of(
                  context,
                ).textTheme.bodyMedium?.copyWith(height: 1.5),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
