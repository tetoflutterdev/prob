import 'dart:math' as math;
import '../../entities/ci_result.dart';
import '../../entities/distribution_plot_spec.dart';
import '../../math/normal_dist.dart';

class CalculateProportionCi {
  static CiResult fromCount({
    required int x,
    required int n,
    required double confidenceLevel,
  }) {
    if (n <= 0) throw Exception('حجم العينة n يجب أن يكون > 0.');
    if (x < 0 || x > n)
      throw Exception('عدد النجاحات X يجب أن يكون بين 0 و n.');
    final pHat = x / n;
    if (pHat <= 0 || pHat >= 1) {
      throw Exception(
        'نسبة العينة P̂ = $pHat يجب أن تكون أكبر من 0 وأقل من 1.',
      );
    }
    return _compute(
      pHat: pHat,
      n: n,
      confidenceLevel: confidenceLevel,
      initialStep:
          'Sample Proportion: P̂ = X / n = $x / $n = ${pHat.toStringAsFixed(4)}',
    );
  }

  static CiResult fromProportion({
    required double pHat,
    required int n,
    required double confidenceLevel,
  }) {
    if (n <= 0) throw Exception('حجم العينة n يجب أن يكون > 0.');
    if (pHat <= 0 || pHat >= 1) {
      throw Exception('نسبة العينة P̂ يجب أن تكون بين 0 و 1.');
    }
    return _compute(
      pHat: pHat,
      n: n,
      confidenceLevel: confidenceLevel,
      initialStep: 'Given: n = $n, P̂ = $pHat',
    );
  }

  static CiResult requiredSampleSize({
    required double pEstimate,
    required double marginOfError,
    required double confidenceLevel,
  }) {
    if (pEstimate <= 0 || pEstimate >= 1 || marginOfError <= 0) {
      throw Exception('تأكد أن P̂ بين 0 و 1، وهامش الخطأ e > 0.');
    }
    final alpha = 1.0 - confidenceLevel;
    final alphaOverTwo = alpha / 2.0;
    final zCrit = NormalDist.criticalZ(alphaOverTwo);
    final exactN =
        pEstimate * (1.0 - pEstimate) * math.pow(zCrit / marginOfError, 2);
    final reqN = exactN.ceil();

    return CiResult(
      title: 'Required Sample Size (n) for Proportion',
      parameterSymbol: 'n',
      methodUsed: 'Sample Size Formula — n = P̂(1 - P̂) · (Z_(α/2) / e)²',
      distType: DistributionType.normal,
      confidenceLevel: confidenceLevel,
      alpha: alpha,
      pointEstimate: reqN.toDouble(),
      lowerBound: -zCrit,
      upperBound: zCrit,
      leftCritical: -zCrit,
      rightCritical: zCrit,
      isSampleSizeMode: true,
      exactSampleSize: exactN,
      secondaryLabel: 'Exact Value before Rounding',
      secondaryValue: exactN.toStringAsFixed(2),
      steps: [
        'Given: P̂ = $pEstimate, Margin of Error (e) = $marginOfError, Z_(${alphaOverTwo.toStringAsFixed(4)}) = ${zCrit.toStringAsFixed(4)}',
        'Law: n = P̂(1 - P̂) · (Z_(α/2) / e)²',
        'Substitution: n = $pEstimate × ${(1 - pEstimate).toStringAsFixed(2)} × (${zCrit.toStringAsFixed(3)} / $marginOfError)² = ${exactN.toStringAsFixed(2)}',
        'Required Sample Size (rounded up): n = $reqN',
      ],
    );
  }

  static CiResult _compute({
    required double pHat,
    required int n,
    required double confidenceLevel,
    required String initialStep,
  }) {
    final alpha = 1.0 - confidenceLevel;
    final alphaOverTwo = alpha / 2.0;
    final zCrit = NormalDist.criticalZ(alphaOverTwo);

    final se = math.sqrt((pHat * (1.0 - pHat)) / n);
    final margin = zCrit * se;
    final lcl = (pHat - margin).clamp(0.0, 1.0);
    final ucl = (pHat + margin).clamp(0.0, 1.0);

    return CiResult(
      title:
          '${(confidenceLevel * 100).toStringAsFixed(0)}% Confidence Interval for Proportion (P)',
      parameterSymbol: 'P',
      methodUsed: 'Z-Approximation for Population Proportion',
      distType: DistributionType.normal,
      confidenceLevel: confidenceLevel,
      alpha: alpha,
      pointEstimate: pHat,
      lowerBound: lcl,
      upperBound: ucl,
      standardError: se,
      leftCritical: -zCrit,
      rightCritical: zCrit,
      secondaryLabel: 'Critical Z_(α/2)',
      secondaryValue: '±${zCrit.toStringAsFixed(4)}',
      steps: [
        initialStep,
        'Critical Value: Z_(${alphaOverTwo.toStringAsFixed(4)}) = ${zCrit.toStringAsFixed(4)}',
        'Law: P̂ - Z_(α/2) · √[ P̂(1 - P̂) / n ] < P < P̂ + Z_(α/2) · √[ P̂(1 - P̂) / n ]',
        'Substitution: ${pHat.toStringAsFixed(4)} ± ${zCrit.toStringAsFixed(3)} × ${se.toStringAsFixed(5)} = ${pHat.toStringAsFixed(4)} ± ${margin.toStringAsFixed(4)}',
        'Result: ${lcl.toStringAsFixed(4)} < P < ${ucl.toStringAsFixed(4)}',
      ],
    );
  }
}
