import 'dart:math' as math;
import '../../entities/ci_result.dart';
import '../../entities/distribution_plot_spec.dart';
import '../../math/chi_square_dist.dart';

class CalculateVarianceCi {
  static CiResult fromSummary({
    required int n,
    required double value,
    required bool isVarianceInput,
    required double confidenceLevel,
    bool useLectureNormalApprox = false,
  }) {
    if (n < 2 || value <= 0) {
      throw Exception('تأكد أن حجم العينة n ≥ 2 والقيمة المدخلة > 0.');
    }
    final s2 = isVarianceInput ? value : value * value;
    final steps = <String>[
      'Given: n = $n ⇒ df = n - 1 = ${n - 1}, s² = ${s2.toStringAsFixed(5)}',
    ];
    return _compute(
      n: n,
      s2: s2,
      confidenceLevel: confidenceLevel,
      useLectureNormalApprox: useLectureNormalApprox,
      initialSteps: steps,
    );
  }

  static CiResult fromRawValues({
    required List<double> values,
    required double confidenceLevel,
    bool useLectureNormalApprox = false,
  }) {
    if (values.length < 2) {
      throw Exception('أدخل قيمتين على الأقل لحساب تباين العينة.');
    }
    final n = values.length;
    final mean = values.reduce((a, b) => a + b) / n;
    final s2 =
        values.fold(0.0, (sum, x) => sum + math.pow(x - mean, 2)) / (n - 1);
    if (s2 <= 0) {
      throw Exception('تباين العينة يساوي صفر (جميع القيم متساوية).');
    }
    final steps = <String>[
      'From $n raw values: X̄ = ${mean.toStringAsFixed(4)}, Sample Variance s² = ${s2.toStringAsFixed(5)}',
    ];
    return _compute(
      n: n,
      s2: s2,
      confidenceLevel: confidenceLevel,
      useLectureNormalApprox: useLectureNormalApprox,
      initialSteps: steps,
    );
  }

  static CiResult _compute({
    required int n,
    required double s2,
    required double confidenceLevel,
    required bool useLectureNormalApprox,
    required List<String> initialSteps,
  }) {
    final df = n - 1;
    final alpha = 1.0 - confidenceLevel;
    final alphaOverTwo = alpha / 2.0;

    final chiRight = ChiSquareDist.criticalChiSquare(
      alphaOverTwo,
      df,
      useLectureNormalApprox: useLectureNormalApprox,
    );
    final chiLeft = ChiSquareDist.criticalChiSquare(
      1.0 - alphaOverTwo,
      df,
      useLectureNormalApprox: useLectureNormalApprox,
    );

    final double lclVar = (df * s2) / chiRight;
    final double uclVar = (df * s2) / chiLeft;
    final double lclStd = math.sqrt(lclVar);
    final double uclStd = math.sqrt(uclVar);

    final steps = <String>[
      ...initialSteps,
      'α = ${alpha.toStringAsFixed(3)} ⇒ α/2 = ${alphaOverTwo.toStringAsFixed(4)} and 1 - α/2 = ${(1 - alphaOverTwo).toStringAsFixed(4)}',
      'Critical Values (df = $df): χ²_(${alphaOverTwo.toStringAsFixed(4)}, $df) = ${chiRight.toStringAsFixed(3)},  χ²_(${(1 - alphaOverTwo).toStringAsFixed(4)}, $df) = ${chiLeft.toStringAsFixed(3)}',
      'Law: [ (n - 1)s² / χ²_(α/2, df) ] < σ² < [ (n - 1)s² / χ²_(1 - α/2, df) ]',
      'Substitution: [ ($df × ${s2.toStringAsFixed(4)}) / ${chiRight.toStringAsFixed(3)} ] < σ² < [ ($df × ${s2.toStringAsFixed(4)}) / ${chiLeft.toStringAsFixed(3)} ]',
      'Variance CI: ${lclVar.toStringAsFixed(4)} < σ² < ${uclVar.toStringAsFixed(4)}  ⇒  Std Dev CI: ${lclStd.toStringAsFixed(4)} < σ < ${uclStd.toStringAsFixed(4)}',
    ];

    return CiResult(
      title:
          '${(confidenceLevel * 100).toStringAsFixed(0)}% CI for Variance (σ²) & Std Dev (σ)',
      parameterSymbol: 'σ²',
      methodUsed: useLectureNormalApprox && df > 30
          ? 'Chi-Square Normal Approx (df = $df > 30)'
          : 'Chi-Square Distribution — χ²(df = $df)',
      distType: DistributionType.chiSquare,
      degreesOfFreedom: df,
      confidenceLevel: confidenceLevel,
      alpha: alpha,
      pointEstimate: s2,
      lowerBound: lclVar,
      upperBound: uclVar,
      leftCritical: chiLeft,
      rightCritical: chiRight,
      secondaryLabel: 'Std Dev CI (σ)',
      secondaryValue:
          '${lclStd.toStringAsFixed(4)} < σ < ${uclStd.toStringAsFixed(4)}',
      steps: steps,
    );
  }
}
