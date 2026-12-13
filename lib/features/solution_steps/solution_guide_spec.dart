import '../../core/widgets/math_formula_widgets.dart';
import '../../domain/entities/anova_result.dart';
import '../../domain/entities/ci_result.dart';
import '../../domain/entities/distribution_plot_spec.dart';
import '../../domain/entities/hypothesis_result.dart';
import '../../domain/entities/probability_result.dart';

class LectureStepBlock {
  final String stepTitle;
  final String? lawName;
  final List<MathNode>? lawFormula;
  final List<MathNode>? substitutionFormula;
  final String explanation;
  final bool isFinalConclusion;

  const LectureStepBlock({
    required this.stepTitle,
    this.lawName,
    this.lawFormula,
    this.substitutionFormula,
    required this.explanation,
    this.isFinalConclusion = false,
  });
}

class SolutionGuideSpec {
  final String screenTitle;
  final String subtitle;
  final String finalAnswerBanner;
  final bool? isPositiveOutcome;
  final List<LectureStepBlock> blocks;

  const SolutionGuideSpec({
    required this.screenTitle,
    required this.subtitle,
    required this.finalAnswerBanner,
    this.isPositiveOutcome,
    required this.blocks,
  });

  /// 1. محول تابات فترات الثقة وحجم العينة (Mean μ, Variance σ², Proportion P)
  factory SolutionGuideSpec.fromCi(CiResult res) {
    final halfA = (res.alpha / 2.0).toStringAsFixed(4);
    final oneMinusHalfA = (1.0 - res.alpha / 2.0).toStringAsFixed(4);

    if (res.isSampleSizeMode) {
      final isMean = res.methodUsed.contains('σ / √n');
      return SolutionGuideSpec(
        screenTitle: 'Sample Size Derivation (n)',
        subtitle: res.methodUsed,
        finalAnswerBanner:
            'Required Sample Size:  n = ${res.pointEstimate.toInt()}',
        blocks: [
          LectureStepBlock(
            stepTitle: 'Step 1: Confidence Level & Critical Z',
            explanation: res.steps.take(2).join('\n'),
          ),
          LectureStepBlock(
            stepTitle: 'Step 2: Lecture Sample Size Formula',
            lawName: isMean
                ? 'Sample Size for Mean (Lec 4)'
                : 'Sample Size for Proportion (Lec 5)',
            lawFormula: isMean
                ? [
                    const MathText('n = ', isBold: true),
                    MathParen([
                      MathFraction(
                        numerator: [
                          const MathSymbol('Z', sub: 'α/2', isBold: true),
                          const MathText(' · σ'),
                        ],
                        denominator: const [MathText('e')],
                      ),
                    ], sup: '2'),
                  ]
                : [
                    const MathText('n = ', isBold: true),
                    const MathSymbol('P', sup: '^', isBold: true),
                    const MathText('(1 − '),
                    const MathSymbol('P', sup: '^', isBold: true),
                    const MathText(') · '),
                    MathParen([
                      MathFraction(
                        numerator: const [
                          MathSymbol('Z', sub: 'α/2', isBold: true),
                        ],
                        denominator: const [MathText('e')],
                      ),
                    ], sup: '2'),
                  ],
            explanation: res.steps.length > 3 ? res.steps[3] : res.steps.last,
          ),
          LectureStepBlock(
            stepTitle: 'Step 3: Rounding Rule (Always Round Up)',
            explanation: res.steps.last,
            isFinalConclusion: true,
          ),
        ],
      );
    }

    if (res.parameterSymbol == 'μ') {
      final isZ = res.distType == DistributionType.normal;
      final critBase = isZ ? 'Z' : 't';
      final critSub = isZ ? 'α/2' : 'α/2, ${res.degreesOfFreedom}';
      final critNumSub = isZ ? halfA : '$halfA, ${res.degreesOfFreedom}';
      final stdSym = res.methodUsed.contains('σ Known') ? 'σ' : 's';

      return SolutionGuideSpec(
        screenTitle: 'Confidence Interval for Mean (μ)',
        subtitle: res.methodUsed,
        finalAnswerBanner:
            '${res.lowerBound.toStringAsFixed(4)}  <  μ  <  ${res.upperBound.toStringAsFixed(4)}',
        blocks: [
          LectureStepBlock(
            stepTitle: 'Step 1: Sample Statistics & α',
            explanation: res.steps.take(3).join('\n'),
          ),
          LectureStepBlock(
            stepTitle: 'Step 2: Confidence Interval Law (Lecture 4)',
            lawName: isZ
                ? 'Normal Z-Interval'
                : 'Student-t Interval (df = n - 1)',
            lawFormula: [
              const MathSymbol('X', sup: '—', isBold: true),
              const MathText(' − '),
              MathSymbol(critBase, sub: critSub, isBold: true),
              const MathText(' · '),
              MathFraction(
                numerator: [MathText(stdSym, isBold: true)],
                denominator: const [
                  MathSqrt([MathText('n')]),
                ],
              ),
              const MathText('  <  μ  <  ', isBold: true),
              const MathSymbol('X', sup: '—', isBold: true),
              const MathText(' + '),
              MathSymbol(critBase, sub: critSub, isBold: true),
              const MathText(' · '),
              MathFraction(
                numerator: [MathText(stdSym, isBold: true)],
                denominator: const [
                  MathSqrt([MathText('n')]),
                ],
              ),
            ],
            substitutionFormula: [
              MathText('${res.pointEstimate.toStringAsFixed(3)} ± '),
              MathSymbol(critBase, sub: critNumSub, isBold: true),
              MathText(' × (${res.standardError?.toStringAsFixed(4) ?? ""})'),
            ],
            explanation: res.steps[res.steps.length - 2],
          ),
          LectureStepBlock(
            stepTitle: 'Step 3: Final Interval Conclusion',
            explanation: res.steps.last,
            isFinalConclusion: true,
          ),
        ],
      );
    }

    if (res.parameterSymbol == 'σ²') {
      final df = res.degreesOfFreedom;
      return SolutionGuideSpec(
        screenTitle: 'Confidence Interval for Variance (σ²)',
        subtitle: res.methodUsed,
        finalAnswerBanner:
            '${res.lowerBound.toStringAsFixed(4)}  <  σ²  <  ${res.upperBound.toStringAsFixed(4)}',
        blocks: [
          LectureStepBlock(
            stepTitle: 'Step 1: Degrees of Freedom & Critical χ²',
            explanation: res.steps.take(3).join('\n'),
          ),
          LectureStepBlock(
            stepTitle: 'Step 2: Chi-Square Variance Law (Lecture 5)',
            lawName: 'Variance (σ²) & Standard Deviation (σ) Bounds',
            lawFormula: [
              MathFraction(
                numerator: const [
                  MathText('(n − 1)'),
                  MathSymbol('s', sup: '2', isBold: true),
                ],
                denominator: const [
                  MathSymbol('χ', sup: '2', sub: 'α/2, df', isBold: true),
                ],
              ),
              const MathText('  <  ', isBold: true),
              const MathSymbol('σ', sup: '2', isBold: true),
              const MathText('  <  ', isBold: true),
              MathFraction(
                numerator: const [
                  MathText('(n − 1)'),
                  MathSymbol('s', sup: '2', isBold: true),
                ],
                denominator: const [
                  MathSymbol('χ', sup: '2', sub: '1 - α/2, df', isBold: true),
                ],
              ),
            ],
            substitutionFormula: [
              MathFraction(
                numerator: [
                  MathText('$df × ${res.pointEstimate.toStringAsFixed(4)}'),
                ],
                denominator: [
                  MathText(res.rightCritical.toStringAsFixed(3), isBold: true),
                ],
              ),
              const MathText('  <  '),
              const MathSymbol('σ', sup: '2', isBold: true),
              const MathText('  <  '),
              MathFraction(
                numerator: [
                  MathText('$df × ${res.pointEstimate.toStringAsFixed(4)}'),
                ],
                denominator: [
                  MathText(res.leftCritical.toStringAsFixed(3), isBold: true),
                ],
              ),
            ],
            explanation:
                'Note: χ²_(α/2) = ${res.rightCritical.toStringAsFixed(3)} goes in the Left denominator, while χ²_(1 - α/2) = ${res.leftCritical.toStringAsFixed(3)} ($oneMinusHalfA) goes in the Right denominator.',
          ),
          LectureStepBlock(
            stepTitle: 'Step 3: Variance & Std Dev Result',
            explanation: res.steps.last,
            isFinalConclusion: true,
          ),
        ],
      );
    }

    // Proportion CI (P)
    return SolutionGuideSpec(
      screenTitle: 'Confidence Interval for Proportion (P)',
      subtitle: res.methodUsed,
      finalAnswerBanner:
          '${res.lowerBound.toStringAsFixed(4)}  <  P  <  ${res.upperBound.toStringAsFixed(4)}',
      blocks: [
        LectureStepBlock(
          stepTitle: 'Step 1: Sample Proportion & Critical Z',
          explanation: res.steps.take(2).join('\n'),
        ),
        LectureStepBlock(
          stepTitle: 'Step 2: Proportion Confidence Law (Lecture 5)',
          lawName: 'Large-Sample Z-Interval for P',
          lawFormula: [
            const MathSymbol('P', sup: '^', isBold: true),
            const MathText(' − '),
            const MathSymbol('Z', sub: 'α/2', isBold: true),
            MathSqrt([
              MathFraction(
                numerator: const [
                  MathSymbol('P', sup: '^'),
                  MathText('(1 − '),
                  MathSymbol('P', sup: '^'),
                  MathText(')'),
                ],
                denominator: const [MathText('n')],
              ),
            ]),
            const MathText('  <  P  <  ', isBold: true),
            const MathSymbol('P', sup: '^', isBold: true),
            const MathText(' + '),
            const MathSymbol('Z', sub: 'α/2', isBold: true),
            MathSqrt([
              MathFraction(
                numerator: const [
                  MathSymbol('P', sup: '^'),
                  MathText('(1 − '),
                  MathSymbol('P', sup: '^'),
                  MathText(')'),
                ],
                denominator: const [MathText('n')],
              ),
            ]),
          ],
          substitutionFormula: [
            MathText(
              '${res.pointEstimate.toStringAsFixed(4)} ± ${res.rightCritical.toStringAsFixed(3)} × ${res.standardError?.toStringAsFixed(5) ?? ""}',
            ),
          ],
          explanation: res.steps[res.steps.length - 2],
        ),
        LectureStepBlock(
          stepTitle: 'Step 3: Final Interval Conclusion',
          explanation: res.steps.last,
          isFinalConclusion: true,
        ),
      ],
    );
  }

  /// 2. محول تابات اختبار الفروض (Mean μ, Variance σ², Proportion P)
  factory SolutionGuideSpec.fromHypothesis(HypothesisResult res) {
    final List<MathNode> lawNodes;
    final String lawTitle;

    if (res.parameterSymbol == 'μ') {
      final isZ = res.statisticSymbol == 'Z';
      final stdSym = res.steps.any((s) => s.contains('(σ /')) ? 'σ' : 's';
      lawTitle = isZ
          ? 'Z-Test Statistic (Lecture 6)'
          : 'Student-t Test Statistic (Lecture 6)';
      lawNodes = [
        MathText('${res.statisticSymbol} = ', isBold: true),
        MathFraction(
          numerator: const [
            MathSymbol('X', sup: '—', isBold: true),
            MathText(' − '),
            MathSymbol('μ', sub: '0', isBold: true),
          ],
          denominator: [
            MathText('$stdSym / '),
            const MathSqrt([MathText('n')]),
          ],
        ),
      ];
    } else if (res.parameterSymbol == 'σ²') {
      lawTitle = 'Chi-Square Variance Test Statistic';
      lawNodes = [
        const MathSymbol('χ', sup: '2', isBold: true),
        const MathText(' = ', isBold: true),
        MathFraction(
          numerator: const [
            MathText('(n − 1)'),
            MathSymbol('s', sup: '2', isBold: true),
          ],
          denominator: const [
            MathSymbol('σ', sup: '2', sub: '0', isBold: true),
          ],
        ),
      ];
    } else {
      lawTitle = 'Z-Test Statistic for Proportion (P)';
      lawNodes = [
        const MathText('Z = ', isBold: true),
        MathFraction(
          numerator: const [
            MathSymbol('P', sup: '^', isBold: true),
            MathText(' − '),
            MathSymbol('P', sub: '0', isBold: true),
          ],
          denominator: [
            MathSqrt([
              MathFraction(
                numerator: const [
                  MathSymbol('P', sub: '0'),
                  MathText('(1 − '),
                  MathSymbol('P', sub: '0'),
                  MathText(')'),
                ],
                denominator: const [MathText('n')],
              ),
            ]),
          ],
        ),
      ];
    }

    return SolutionGuideSpec(
      screenTitle: 'Hypothesis Test for ${res.parameterSymbol}',
      subtitle: res.methodUsed,
      finalAnswerBanner: res.title,
      isPositiveOutcome: !res.isRejected,
      blocks: [
        LectureStepBlock(
          stepTitle: 'Step 1: Statistical Hypotheses',
          explanation: '${res.nullHypothesis}\n${res.alternativeHypothesis}',
        ),
        LectureStepBlock(
          stepTitle: 'Step 2: Critical Region (α = ${res.alpha})',
          explanation: res.steps
              .where((s) => s.startsWith('Step 2') || s.startsWith('Condition'))
              .join('\n'),
        ),
        LectureStepBlock(
          stepTitle: 'Step 3: Test Statistic Law & Calculation',
          lawName: lawTitle,
          lawFormula: lawNodes,
          substitutionFormula: [
            MathText(
              '${res.statisticSymbol} = ${res.testStatistic.toStringAsFixed(4)}',
              isBold: true,
            ),
          ],
          explanation: res.steps.firstWhere(
            (s) => s.startsWith('Step 3'),
            orElse: () => '',
          ),
        ),
        LectureStepBlock(
          stepTitle: 'Step 4: Statistical Decision & P-Value',
          explanation: res.steps
              .where((s) => s.startsWith('Step 4') || s.startsWith('P-Value'))
              .join('\n'),
          isFinalConclusion: true,
        ),
      ],
    );
  }

  /// 3. محول تحليل التباين One-Way ANOVA (محاضرة 8)
  factory SolutionGuideSpec.fromAnova(AnovaResult res) {
    return SolutionGuideSpec(
      screenTitle: 'One-Way ANOVA Solution (Lecture 8)',
      subtitle:
          'k = ${res.k} Treatments | Total N = ${res.totalN} | α = ${res.alpha}',
      finalAnswerBanner: res.isRejected
          ? 'Reject H₀: At least one mean differs'
          : 'Accept H₀: All treatment means are equal',
      isPositiveOutcome: !res.isRejected,
      blocks: [
        LectureStepBlock(
          stepTitle: 'Step 1: Hypotheses & Critical F Value',
          lawName: 'Right-Tailed F Distribution',
          lawFormula: [
            const MathText('F ~ ', isBold: true),
            MathSymbol('F', sub: 'α', isBold: true),
            const MathText('(k − 1, N − k) = '),
            MathText(
              'F_(${res.alpha}, ${res.dfBetween}, ${res.dfWithin}) = ${res.criticalF.toStringAsFixed(4)}',
              isBold: true,
            ),
          ],
          explanation:
              'H₀: μ₁ = μ₂ = ... = μ_${res.k}\nH₁: At least one population mean is different.',
        ),
        LectureStepBlock(
          stepTitle: 'Step 2: Sums of Squares (SST, SSTR, SSE)',
          lawName: 'Lecture 8 Partitioning Formulas',
          lawFormula: [
            const MathText('SST = ∑∑'),
            const MathSymbol('y', sup: '2', sub: 'ij'),
            const MathText(' − '),
            MathFraction(
              numerator: const [MathSymbol('y', sup: '2', sub: '..')],
              denominator: const [MathText('N')],
            ),
            const MathText('   |   SSTR = ∑'),
            MathFraction(
              numerator: const [MathSymbol('y', sup: '2', sub: 'i.')],
              denominator: const [MathSymbol('n', sub: 'i')],
            ),
            const MathText(' − '),
            MathFraction(
              numerator: const [MathSymbol('y', sup: '2', sub: '..')],
              denominator: const [MathText('N')],
            ),
          ],
          substitutionFormula: [
            MathText(
              'SST = ${res.sst.toStringAsFixed(2)},  SSTR = ${res.sstr.toStringAsFixed(2)},  SSE = SST − SSTR = ${res.sse.toStringAsFixed(2)}',
            ),
          ],
          explanation: res.steps[1],
        ),
        LectureStepBlock(
          stepTitle: 'Step 3: Mean Squares & F-Ratio',
          lawName: 'ANOVA Table Equations',
          lawFormula: [
            const MathText('MSTR = '),
            MathFraction(
              numerator: const [MathText('SSTR')],
              denominator: const [MathText('k − 1')],
            ),
            const MathText('  ,   MSE = '),
            MathFraction(
              numerator: const [MathText('SSE')],
              denominator: const [MathText('N − k')],
            ),
            const MathText('  ,   F = ', isBold: true),
            MathFraction(
              numerator: const [MathText('MSTR', isBold: true)],
              denominator: const [MathText('MSE', isBold: true)],
            ),
          ],
          substitutionFormula: [
            const MathText('F = '),
            MathFraction(
              numerator: [MathText(res.mstr.toStringAsFixed(3))],
              denominator: [MathText(res.mse.toStringAsFixed(3))],
            ),
            MathText(' = ${res.fStatistic.toStringAsFixed(4)}', isBold: true),
          ],
          explanation: res.steps[5],
        ),
        LectureStepBlock(
          stepTitle: 'Step 4: Final ANOVA Decision',
          explanation: res.steps.last,
          isFinalConclusion: true,
        ),
      ],
    );
  }

  /// 4. محول التوزيع الطبيعي وتوزيعات المعاينة (محاضرات 1 و 3)
  factory SolutionGuideSpec.fromProbability(ProbabilityResult res) {
    final List<MathNode> lawNodes;
    if (res.distType == DistributionType.chiSquare) {
      lawNodes = [
        const MathSymbol('χ', sup: '2', isBold: true),
        const MathText(' = ', isBold: true),
        MathFraction(
          numerator: const [
            MathText('(n − 1)'),
            MathSymbol('s', sup: '2', isBold: true),
          ],
          denominator: const [MathSymbol('σ', sup: '2', isBold: true)],
        ),
      ];
    } else if (res.methodUsed.contains('P̂')) {
      lawNodes = [
        const MathText('Z = ', isBold: true),
        MathFraction(
          numerator: const [
            MathSymbol('P', sup: '^', isBold: true),
            MathText(' − P'),
          ],
          denominator: [
            MathSqrt([
              MathFraction(
                numerator: const [MathText('P(1 − P)')],
                denominator: const [MathText('n')],
              ),
            ]),
          ],
        ),
      ];
    } else if (res.methodUsed.contains('X̄')) {
      lawNodes = [
        const MathText('Z = ', isBold: true),
        MathFraction(
          numerator: const [
            MathSymbol('X', sup: '—', isBold: true),
            MathText(' − μ'),
          ],
          denominator: [
            MathFraction(
              numerator: const [MathText('σ')],
              denominator: const [
                MathSqrt([MathText('n')]),
              ],
            ),
          ],
        ),
      ];
    } else if (res.inverseValue != null) {
      lawNodes = const [MathText('k = μ + Z · σ', isBold: true)];
    } else {
      lawNodes = const [
        MathText('Z = ', isBold: true),
        MathFraction(
          numerator: [MathText('X − μ')],
          denominator: [MathText('σ')],
        ),
      ];
    }

    return SolutionGuideSpec(
      screenTitle: 'Probability & Sampling Steps',
      subtitle: res.methodUsed,
      finalAnswerBanner: res.title,
      blocks: [
        LectureStepBlock(
          stepTitle: 'Step 1: Distribution Parameters',
          explanation: res.steps.first,
        ),
        LectureStepBlock(
          stepTitle: 'Step 2: Standardization / Transformation Law',
          lawName: 'Lecture 1 & 3 Transformation',
          lawFormula: lawNodes,
          explanation: res.steps.skip(1).join('\n'),
          isFinalConclusion: true,
        ),
      ],
    );
  }
}
