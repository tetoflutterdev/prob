import 'dart:math' as math;
import '../../entities/distribution_plot_spec.dart';
import '../../entities/hypothesis_result.dart';
import '../../math/chi_square_dist.dart';

class TestVarianceHypothesis {
  static HypothesisResult fromSummary({
    required double sigma0Squared,
    required int n,
    required double sampleValue,
    required bool isVarianceInput,
    required HypothesisTail tailType,
    required double alpha,
    bool useLectureNormalApprox = false,
  }) {
    if (sigma0Squared <= 0) {
      throw Exception('التباين المفترض σ₀² يجب أن يكون > 0.');
    }
    if (n < 2 || sampleValue <= 0) {
      throw Exception('تأكد أن حجم العينة n ≥ 2 وقيمة العينة > 0.');
    }
    final s2 = isVarianceInput ? sampleValue : sampleValue * sampleValue;
    return _compute(
      sigma0Squared: sigma0Squared,
      n: n,
      s2: s2,
      tailType: tailType,
      alpha: alpha,
      useLectureNormalApprox: useLectureNormalApprox,
      initialStep:
          'Given: σ₀² = $sigma0Squared, n = $n (df = ${n - 1}), Sample s² = ${s2.toStringAsFixed(5)}',
    );
  }

  static HypothesisResult fromRawValues({
    required double sigma0Squared,
    required List<double> values,
    required HypothesisTail tailType,
    required double alpha,
    bool useLectureNormalApprox = false,
  }) {
    if (sigma0Squared <= 0) {
      throw Exception('التباين المفترض σ₀² يجب أن يكون > 0.');
    }
    if (values.length < 2) {
      throw Exception('أدخل قيمتين على الأقل.');
    }
    final n = values.length;
    final mean = values.reduce((a, b) => a + b) / n;
    final s2 =
        values.fold(0.0, (sum, x) => sum + math.pow(x - mean, 2)) / (n - 1);
    if (s2 <= 0) {
      throw Exception('تباين العينة يساوي صفر.');
    }
    return _compute(
      sigma0Squared: sigma0Squared,
      n: n,
      s2: s2,
      tailType: tailType,
      alpha: alpha,
      useLectureNormalApprox: useLectureNormalApprox,
      initialStep:
          'From $n raw values: X̄ = ${mean.toStringAsFixed(4)}, Sample s² = ${s2.toStringAsFixed(5)}',
    );
  }

  static HypothesisResult _compute({
    required double sigma0Squared,
    required int n,
    required double s2,
    required HypothesisTail tailType,
    required double alpha,
    required bool useLectureNormalApprox,
    required String initialStep,
  }) {
    if (alpha <= 0 || alpha >= 1) {
      throw Exception('مستوى المعنوية α يجب أن يكون بين 0 و 1.');
    }

    final df = n - 1;
    final chiStat = (df * s2) / sigma0Squared;

    double leftCrit = double.negativeInfinity;
    double rightCrit = double.infinity;
    bool rejectH0 = false;
    double pValue = 0.0;
    String h1Text;
    String critText;

    if (tailType == HypothesisTail.left) {
      h1Text = 'H₁: σ² < $sigma0Squared (Left-Tailed)';
      leftCrit = ChiSquareDist.criticalChiSquare(
        1.0 - alpha,
        df,
        useLectureNormalApprox: useLectureNormalApprox,
      );
      rejectH0 = chiStat < leftCrit;
      pValue = ChiSquareDist.cdf(chiStat, df);
      critText = 'χ²_(${(1 - alpha).toStringAsFixed(3)}, $df) = ${leftCrit.toStringAsFixed(3)}';
    } else if (tailType == HypothesisTail.right) {
      h1Text = 'H₁: σ² > $sigma0Squared (Right-Tailed)';
      rightCrit = ChiSquareDist.criticalChiSquare(
        alpha,
        df,
        useLectureNormalApprox: useLectureNormalApprox,
      );
      rejectH0 = chiStat > rightCrit;
      pValue = ChiSquareDist.upperTailProb(chiStat, df);
      critText = 'χ²_($alpha, $df) = ${rightCrit.toStringAsFixed(3)}';
    } else {
      h1Text = 'H₁: σ² ≠ $sigma0Squared (Two-Tailed)';
      final halfAlpha = alpha / 2.0;
      leftCrit = ChiSquareDist.criticalChiSquare(
        1.0 - halfAlpha,
        df,
        useLectureNormalApprox: useLectureNormalApprox,
      );
      rightCrit = ChiSquareDist.criticalChiSquare(
        halfAlpha,
        df,
        useLectureNormalApprox: useLectureNormalApprox,
      );
      rejectH0 = chiStat < leftCrit || chiStat > rightCrit;
      final lowerP = ChiSquareDist.cdf(chiStat, df);
      final upperP = ChiSquareDist.upperTailProb(chiStat, df);
      pValue = (2.0 * math.min(lowerP, upperP)).clamp(0.0, 1.0);
      critText =
          'Left χ²_(${(1 - halfAlpha).toStringAsFixed(4)}, $df) = ${leftCrit.toStringAsFixed(3)}, Right χ²_(${halfAlpha.toStringAsFixed(4)}, $df) = ${rightCrit.toStringAsFixed(3)}';
    }

    // فترة الثقة المقابلة للتباين عند مستوى (1 - alpha)
    final ciChiRight = ChiSquareDist.criticalChiSquare(
      alpha / 2.0,
      df,
      useLectureNormalApprox: useLectureNormalApprox,
    );
    final ciChiLeft = ChiSquareDist.criticalChiSquare(
      1.0 - alpha / 2.0,
      df,
      useLectureNormalApprox: useLectureNormalApprox,
    );
    final ciLcl = (df * s2) / ciChiRight;
    final ciUcl = (df * s2) / ciChiLeft;

    return HypothesisResult(
      title: rejectH0
          ? 'Decision: Reject H₀ (Significant)'
          : 'Decision: Accept H₀ (Not Significant)',
      parameterSymbol: 'σ²',
      nullHypothesis: 'H₀: σ² = $sigma0Squared',
      alternativeHypothesis: h1Text,
      tailType: tailType,
      methodUsed: 'Chi-Square Variance Test — χ²(df = $df, α = $alpha)',
      distType: DistributionType.chiSquare,
      degreesOfFreedom: df,
      alpha: alpha,
      statisticSymbol: 'χ²',
      testStatistic: chiStat,
      leftCritical: leftCrit,
      rightCritical: rightCrit,
      pValue: pValue,
      isRejected: rejectH0,
      correspondingCi:
          '${ciLcl.toStringAsFixed(4)} < σ² < ${ciUcl.toStringAsFixed(4)}',
      steps: [
        initialStep,
        'Step 1 (Hypotheses): H₀: σ² = $sigma0Squared  vs  $h1Text',
        'Step 2 (Critical Value): $critText',
        'Step 3 (Test Statistic): χ² = (n - 1)s² / σ₀² = ($df × ${s2.toStringAsFixed(4)}) / $sigma0Squared = ${chiStat.toStringAsFixed(4)}',
        'Step 4 (Decision): ${rejectH0 ? "χ² falls in Rejection Region ⇒ Reject H₀ (Significant)" : "χ² falls in Acceptance Region ⇒ Accept H₀ (Not Significant)"}',
        'P-Value Check: P-value = ${pValue.toStringAsFixed(4)} ${pValue <= alpha ? "≤" : ">"} α ($alpha)',
      ],
    );
  }
}