import 'dart:math' as math;
import '../../entities/distribution_plot_spec.dart';
import '../../entities/hypothesis_result.dart';
import '../../math/normal_dist.dart';
import '../../math/student_t_dist.dart';

class TestMeanHypothesis {
  static HypothesisResult fromSummary({
    required double mu0,
    required double xBar,
    required double stdDev,
    required int n,
    required bool isSigmaKnown,
    required HypothesisTail tailType,
    required double alpha,
  }) {
    if (n < 2 || stdDev <= 0) {
      throw Exception('تأكد أن n ≥ 2 والانحراف المعياري > 0.');
    }
    return _compute(
      mu0: mu0,
      xBar: xBar,
      stdDev: stdDev,
      n: n,
      isSigmaKnown: isSigmaKnown,
      tailType: tailType,
      alpha: alpha,
      initialStep: 'Given: μ₀ = $mu0, X̄ = $xBar, ${isSigmaKnown ? "σ" : "s"} = $stdDev, n = $n',
    );
  }

  static HypothesisResult fromRawValues({
    required double mu0,
    required List<double> values,
    double? knownSigma,
    required HypothesisTail tailType,
    required double alpha,
  }) {
    if (values.length < 2) {
      throw Exception('أدخل قيمتين على الأقل.');
    }
    final n = values.length;
    final xBar = values.reduce((a, b) => a + b) / n;
    final bool isSigmaKnown = knownSigma != null;
    final double stdDev;
    if (isSigmaKnown) {
      if (knownSigma <= 0) throw Exception('الانحراف المعياري σ يجب أن يكون > 0.');
      stdDev = knownSigma;
    } else {
      final s2 =
          values.fold(0.0, (sum, x) => sum + math.pow(x - xBar, 2)) / (n - 1);
      if (s2 <= 0) throw Exception('تباين العينة يساوي صفر.');
      stdDev = math.sqrt(s2);
    }

    return _compute(
      mu0: mu0,
      xBar: xBar,
      stdDev: stdDev,
      n: n,
      isSigmaKnown: isSigmaKnown,
      tailType: tailType,
      alpha: alpha,
      initialStep:
          'From $n raw values: X̄ = ${xBar.toStringAsFixed(4)}, ${isSigmaKnown ? "σ" : "s"} = ${stdDev.toStringAsFixed(4)}',
    );
  }

  static HypothesisResult _compute({
    required double mu0,
    required double xBar,
    required double stdDev,
    required int n,
    required bool isSigmaKnown,
    required HypothesisTail tailType,
    required double alpha,
    required String initialStep,
  }) {
    if (alpha <= 0 || alpha >= 1) {
      throw Exception('مستوى المعنوية α يجب أن يكون بين 0 و 1.');
    }

    final useZ = isSigmaKnown || n >= 30;
    final df = n - 1;
    final se = stdDev / math.sqrt(n);
    final testStat = (xBar - mu0) / se;

    double leftCrit = double.negativeInfinity;
    double rightCrit = double.infinity;
    bool rejectH0 = false;
    double pValue = 0.0;
    String h1Text;

    if (tailType == HypothesisTail.left) {
      h1Text = 'H₁: μ < $mu0 (Left-Tailed)';
      final crit = useZ
          ? NormalDist.criticalZ(alpha)
          : StudentTDist.criticalT(alpha, df);
      leftCrit = -crit;
      rejectH0 = testStat < leftCrit;
      pValue = useZ
          ? NormalDist.cdf(testStat)
          : StudentTDist.cdf(testStat, df);
    } else if (tailType == HypothesisTail.right) {
      h1Text = 'H₁: μ > $mu0 (Right-Tailed)';
      final crit = useZ
          ? NormalDist.criticalZ(alpha)
          : StudentTDist.criticalT(alpha, df);
      rightCrit = crit;
      rejectH0 = testStat > rightCrit;
      pValue = useZ
          ? 1.0 - NormalDist.cdf(testStat)
          : StudentTDist.rightTailProb(testStat, df);
    } else {
      h1Text = 'H₁: μ ≠ $mu0 (Two-Tailed)';
      final crit = useZ
          ? NormalDist.criticalZ(alpha / 2.0)
          : StudentTDist.criticalT(alpha / 2.0, df);
      leftCrit = -crit;
      rightCrit = crit;
      rejectH0 = testStat < leftCrit || testStat > rightCrit;
      final singleTail = useZ
          ? (1.0 - NormalDist.cdf(testStat.abs()))
          : StudentTDist.rightTailProb(testStat.abs(), df);
      pValue = (2.0 * singleTail).clamp(0.0, 1.0);
    }

    final twoTailCrit = useZ
        ? NormalDist.criticalZ(alpha / 2.0)
        : StudentTDist.criticalT(alpha / 2.0, df);
    final ciLcl = xBar - twoTailCrit * se;
    final ciUcl = xBar + twoTailCrit * se;
    final statSymbol = useZ ? 'Z' : 'T';

    return HypothesisResult(
      title: rejectH0
          ? 'Decision: Reject H₀ (Significant)'
          : 'Decision: Accept H₀ (Not Significant)',
      parameterSymbol: 'μ',
      nullHypothesis: 'H₀: μ = $mu0',
      alternativeHypothesis: h1Text,
      tailType: tailType,
      methodUsed: useZ
          ? 'Z-Test (α = $alpha)'
          : 'T-Test (df = $df, α = $alpha)',
      distType: useZ ? DistributionType.normal : DistributionType.studentT,
      degreesOfFreedom: df,
      alpha: alpha,
      statisticSymbol: statSymbol,
      testStatistic: testStat,
      leftCritical: leftCrit,
      rightCritical: rightCrit,
      pValue: pValue,
      isRejected: rejectH0,
      correspondingCi:
          '${ciLcl.toStringAsFixed(2)} < μ < ${ciUcl.toStringAsFixed(2)}',
      steps: [
        initialStep,
        'Step 1 (Hypotheses): H₀: μ = $mu0  vs  $h1Text',
        'Step 2 (Critical Value at α = $alpha): ${leftCrit.isFinite ? "Left = ${leftCrit.toStringAsFixed(3)} " : ""}${rightCrit.isFinite ? "Right = ${rightCrit.toStringAsFixed(3)}" : ""}',
        'Step 3 (Test Statistic): $statSymbol = (X̄ - μ₀) / (${isSigmaKnown ? "σ" : "s"} / √n) = (${xBar.toStringAsFixed(2)} - $mu0) / ($stdDev / √$n) = ${testStat.toStringAsFixed(4)}',
        'Step 4 (Decision): ${rejectH0 ? "Test value falls in Rejection Region ⇒ Reject H₀ (Significant)" : "Test value falls in Acceptance Region ⇒ Accept H₀ (Not Significant)"}',
        'P-Value Check: P-value = ${pValue.toStringAsFixed(4)} ${pValue <= alpha ? "≤" : ">"} α ($alpha)',
      ],
    );
  }
}