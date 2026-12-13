import 'dart:math' as math;
import '../../entities/distribution_plot_spec.dart';
import '../../entities/hypothesis_result.dart';
import '../../math/normal_dist.dart';

class TestProportionHypothesis {
  static HypothesisResult fromCount({
    required double p0,
    required int x,
    required int n,
    required HypothesisTail tailType,
    required double alpha,
  }) {
    if (n < 1) throw Exception('حجم العينة n يجب أن يكون ≥ 1.');
    if (x < 0 || x > n)
      throw Exception('عدد النجاحات X يجب أن يكون بين 0 و n.');
    final pHat = x / n;
    return _compute(
      p0: p0,
      pHat: pHat,
      n: n,
      tailType: tailType,
      alpha: alpha,
      initialStep:
          'Sample Proportion: P̂ = X / n = $x / $n = ${pHat.toStringAsFixed(4)}',
    );
  }

  static HypothesisResult fromProportion({
    required double p0,
    required double pHat,
    required int n,
    required HypothesisTail tailType,
    required double alpha,
  }) {
    if (n < 1) throw Exception('حجم العينة n يجب أن يكون ≥ 1.');
    if (pHat < 0 || pHat > 1) {
      throw Exception('نسبة العينة P̂ يجب أن تكون بين 0 و 1.');
    }
    return _compute(
      p0: p0,
      pHat: pHat,
      n: n,
      tailType: tailType,
      alpha: alpha,
      initialStep: 'Given: P̂ = $pHat, n = $n',
    );
  }

  static HypothesisResult _compute({
    required double p0,
    required double pHat,
    required int n,
    required HypothesisTail tailType,
    required double alpha,
    required String initialStep,
  }) {
    if (p0 <= 0 || p0 >= 1) {
      throw Exception('النسبة المفترضة P₀ يجب أن تكون بين 0 و 1.');
    }
    if (alpha <= 0 || alpha >= 1) {
      throw Exception('مستوى المعنوية α يجب أن يكون بين 0 و 1.');
    }

    final np0 = n * p0;
    final nq0 = n * (1.0 - p0);
    final isValid = np0 >= 5.0 && nq0 >= 5.0;
    final conditionNote = isValid
        ? 'Normal Approx Valid: nP₀ = ${np0.toStringAsFixed(1)} ≥ 5 & n(1-P₀) = ${nq0.toStringAsFixed(1)} ≥ 5'
        : 'Warning: nP₀ = ${np0.toStringAsFixed(1)} or n(1-P₀) = ${nq0.toStringAsFixed(1)} < 5';

    // المقام في اختبار الفروض يستخدم P0 المفترضة
    final se0 = math.sqrt((p0 * (1.0 - p0)) / n);
    final zStat = (pHat - p0) / se0;

    double leftCrit = double.negativeInfinity;
    double rightCrit = double.infinity;
    bool rejectH0 = false;
    double pValue = 0.0;
    String h1Text;

    if (tailType == HypothesisTail.left) {
      h1Text = 'H₁: P < $p0 (Left-Tailed)';
      leftCrit = -NormalDist.criticalZ(alpha);
      rejectH0 = zStat < leftCrit;
      pValue = NormalDist.cdf(zStat);
    } else if (tailType == HypothesisTail.right) {
      h1Text = 'H₁: P > $p0 (Right-Tailed)';
      rightCrit = NormalDist.criticalZ(alpha);
      rejectH0 = zStat > rightCrit;
      pValue = 1.0 - NormalDist.cdf(zStat);
    } else {
      h1Text = 'H₁: P ≠ $p0 (Two-Tailed)';
      final crit = NormalDist.criticalZ(alpha / 2.0);
      leftCrit = -crit;
      rightCrit = crit;
      rejectH0 = zStat < leftCrit || zStat > rightCrit;
      pValue = (2.0 * (1.0 - NormalDist.cdf(zStat.abs()))).clamp(0.0, 1.0);
    }

    // فترة الثقة المقابلة للنسبة (تستخدم P_hat)
    final zTwoTail = NormalDist.criticalZ(alpha / 2.0);
    final seHat = math.sqrt((pHat * (1.0 - pHat)) / n);
    final ciLcl = (pHat - zTwoTail * seHat).clamp(0.0, 1.0);
    final ciUcl = (pHat + zTwoTail * seHat).clamp(0.0, 1.0);

    return HypothesisResult(
      title: rejectH0
          ? 'Decision: Reject H₀ (Significant)'
          : 'Decision: Accept H₀ (Not Significant)',
      parameterSymbol: 'P',
      nullHypothesis: 'H₀: P = $p0',
      alternativeHypothesis: h1Text,
      tailType: tailType,
      methodUsed: 'Z-Test for Proportion (α = $alpha)',
      distType: DistributionType.normal,
      alpha: alpha,
      statisticSymbol: 'Z',
      testStatistic: zStat,
      leftCritical: leftCrit,
      rightCritical: rightCrit,
      pValue: pValue,
      isRejected: rejectH0,
      correspondingCi:
          '${ciLcl.toStringAsFixed(4)} < P < ${ciUcl.toStringAsFixed(4)}',
      conditionNote: conditionNote,
      steps: [
        initialStep,
        'Condition Check: $conditionNote',
        'Step 1 (Hypotheses): H₀: P = $p0  vs  $h1Text',
        'Step 2 (Critical Value at α = $alpha): ${leftCrit.isFinite ? "Left = ${leftCrit.toStringAsFixed(3)} " : ""}${rightCrit.isFinite ? "Right = ${rightCrit.toStringAsFixed(3)}" : ""}',
        'Step 3 (Test Statistic): Z = (P̂ - P₀) / √[P₀(1 - P₀)/n] = (${pHat.toStringAsFixed(4)} - $p0) / ${se0.toStringAsFixed(5)} = ${zStat.toStringAsFixed(4)}',
        'Step 4 (Decision): ${rejectH0 ? "Z falls in Rejection Region ⇒ Reject H₀ (Significant)" : "Z falls in Acceptance Region ⇒ Accept H₀ (Not Significant)"}',
        'P-Value Check: P-value = ${pValue.toStringAsFixed(4)} ${pValue <= alpha ? "≤" : ">"} α ($alpha)',
      ],
    );
  }
}
