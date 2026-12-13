import 'dart:math' as math;
import '../../entities/distribution_plot_spec.dart';
import '../../entities/probability_result.dart';
import '../../math/chi_square_dist.dart';
import '../../math/normal_dist.dart';

enum ProbQueryType { lessThan, greaterThan, between, inverseLeft, inverseRight }

class CalculateProbability {
  static ProbabilityResult normal({
    required double mean,
    required double stdDev,
    required ProbQueryType queryType,
    double? a,
    double? b,
    double? targetProb,
  }) {
    if (stdDev <= 0) {
      throw Exception('الانحراف المعياري σ يجب أن يكون أكبر من الصفر.');
    }
    return _computeNormalFamily(
      center: mean,
      scale: stdDev,
      varSymbol: 'X',
      queryType: queryType,
      a: a,
      b: b,
      targetProb: targetProb,
      initialSteps: [
        'Given: X ~ N(μ = $mean, σ² = ${(stdDev * stdDev).toStringAsFixed(4)})',
      ],
    );
  }

  static ProbabilityResult samplingMean({
    required double mean,
    required double stdDev,
    required int n,
    required ProbQueryType queryType,
    double? a,
    double? b,
    double? targetProb,
  }) {
    if (n < 1 || stdDev <= 0) {
      throw Exception('تأكد أن n ≥ 1 و σ > 0.');
    }
    final se = stdDev / math.sqrt(n);
    return _computeNormalFamily(
      center: mean,
      scale: se,
      varSymbol: 'X̄',
      queryType: queryType,
      a: a,
      b: b,
      targetProb: targetProb,
      initialSteps: [
        'Sampling Distribution of Mean: X̄ ~ N(μ = $mean, SE = σ/√n = ${se.toStringAsFixed(4)})',
      ],
    );
  }

  static ProbabilityResult samplingProportion({
    required double p,
    required int n,
    required ProbQueryType queryType,
    double? a,
    double? b,
    double? targetProb,
  }) {
    if (p <= 0 || p >= 1 || n < 1) {
      throw Exception('تأكد أن P بين 0 و 1 و n ≥ 1.');
    }
    final np = n * p;
    final nq = n * (1.0 - p);
    final isValid = np >= 5.0 && nq >= 5.0;
    final badge = isValid
        ? 'Normal Approx Valid: nP = ${np.toStringAsFixed(1)} ≥ 5 & n(1-P) = ${nq.toStringAsFixed(1)} ≥ 5'
        : 'Warning: nP = ${np.toStringAsFixed(1)} or n(1-P) = ${nq.toStringAsFixed(1)} < 5';

    final se = math.sqrt((p * (1.0 - p)) / n);
    return _computeNormalFamily(
      center: p,
      scale: se,
      varSymbol: 'P̂',
      queryType: queryType,
      a: a,
      b: b,
      targetProb: targetProb,
      conditionBadge: badge,
      initialSteps: [
        'Condition Check (Lec 3): nP = ${np.toStringAsFixed(1)}, n(1-P) = ${nq.toStringAsFixed(1)} (${isValid ? "Both ≥ 5 ✓" : "< 5 ⚠"})',
        'Standard Error: SE = √[ P(1 - P) / n ] = ${se.toStringAsFixed(5)}',
      ],
    );
  }

  static ProbabilityResult samplingVariance({
    required double sigma2,
    required int n,
    required bool isLessThan,
    required double targetS2,
  }) {
    if (n < 2 || sigma2 <= 0 || targetS2 < 0) {
      throw Exception('تأكد من صحة القيم المدخلة (n ≥ 2, σ² > 0, s² ≥ 0).');
    }
    final df = n - 1;
    final chiStat = (df * targetS2) / sigma2;
    final prob = isLessThan
        ? ChiSquareDist.cdf(chiStat, df)
        : ChiSquareDist.upperTailProb(chiStat, df);

    return ProbabilityResult(
      title: isLessThan
          ? 'P(s² < $targetS2) = ${prob.toStringAsFixed(4)}'
          : 'P(s² > $targetS2) = ${prob.toStringAsFixed(4)}',
      methodUsed: 'χ² = (n - 1)s² / σ² ~ χ²(df = $df)',
      distType: DistributionType.chiSquare,
      degreesOfFreedom: df,
      probability: prob,
      leftCritical: isLessThan ? double.negativeInfinity : chiStat,
      rightCritical: isLessThan ? chiStat : double.infinity,
      secondaryLabel: 'Computed χ² Statistic',
      secondaryValue: chiStat.toStringAsFixed(4),
      steps: [
        'Given: σ² = $sigma2, n = $n (df = $df), target s² = $targetS2',
        'Transform to Chi-Square: χ² = [ ($n - 1) × $targetS2 ] / $sigma2 = ${chiStat.toStringAsFixed(4)}',
        'Probability: ${isLessThan ? "P(s² < $targetS2) = P(χ² < ${chiStat.toStringAsFixed(3)})" : "P(s² > $targetS2) = P(χ² > ${chiStat.toStringAsFixed(3)})"} = ${prob.toStringAsFixed(4)} (${(prob * 100).toStringAsFixed(2)}%)',
      ],
    );
  }

  static ProbabilityResult _computeNormalFamily({
    required double center,
    required double scale,
    required String varSymbol,
    required ProbQueryType queryType,
    double? a,
    double? b,
    double? targetProb,
    String? conditionBadge,
    required List<String> initialSteps,
  }) {
    final steps = <String>[...initialSteps];

    if (queryType == ProbQueryType.inverseLeft ||
        queryType == ProbQueryType.inverseRight) {
      if (targetProb == null || targetProb <= 0 || targetProb >= 1) {
        throw Exception('الاحتمال المطلوب يجب أن يكون بين 0 و 1.');
      }
      final z = queryType == ProbQueryType.inverseLeft
          ? NormalDist.criticalZ(1.0 - targetProb)
          : NormalDist.criticalZ(targetProb);
      final kVal = center + z * scale;

      steps.add(
        'Given Target Probability: ${queryType == ProbQueryType.inverseLeft ? "P($varSymbol < k) = $targetProb" : "P($varSymbol > k) = $targetProb"}',
      );
      steps.add('From Z-Table: Z = ${z.toStringAsFixed(4)}');
      steps.add(
        'Inverse Transformation: k = μ + Z·σ = $center + (${z.toStringAsFixed(4)}) × ${scale.toStringAsFixed(4)} = ${kVal.toStringAsFixed(4)}',
      );

      return ProbabilityResult(
        title: 'Inverse Normal Value: k = ${kVal.toStringAsFixed(4)}',
        methodUsed: 'Z-Score = ${z.toStringAsFixed(4)}',
        distType: DistributionType.normal,
        probability: targetProb,
        inverseValue: kVal,
        leftCritical: queryType == ProbQueryType.inverseLeft
            ? double.negativeInfinity
            : z,
        rightCritical: queryType == ProbQueryType.inverseLeft
            ? z
            : double.infinity,
        secondaryLabel: 'Critical Z-Score',
        secondaryValue: z.toStringAsFixed(4),
        conditionBadge: conditionBadge,
        steps: steps,
      );
    }

    if (a == null) throw Exception('أدخل القيمة a.');

    if (queryType == ProbQueryType.lessThan) {
      final zA = (a - center) / scale;
      final prob = NormalDist.cdf(zA);
      steps.add(
        'Standardize: Z = ($a - ${center.toStringAsFixed(3)}) / ${scale.toStringAsFixed(4)} = ${zA.toStringAsFixed(4)}',
      );
      steps.add(
        'From Z-Table: Φ(${zA.toStringAsFixed(3)}) = ${prob.toStringAsFixed(4)} (${(prob * 100).toStringAsFixed(2)}%)',
      );
      return ProbabilityResult(
        title: 'P($varSymbol < $a) = ${prob.toStringAsFixed(4)}',
        methodUsed:
            'Standard Normal Transformation — Z = ($varSymbol - μ) / SE',
        distType: DistributionType.normal,
        probability: prob,
        leftCritical: double.negativeInfinity,
        rightCritical: zA,
        secondaryLabel: 'Percentage',
        secondaryValue: '${(prob * 100).toStringAsFixed(2)}%',
        conditionBadge: conditionBadge,
        steps: steps,
      );
    } else if (queryType == ProbQueryType.greaterThan) {
      final zA = (a - center) / scale;
      final prob = 1.0 - NormalDist.cdf(zA);
      steps.add(
        'Standardize: Z = ($a - ${center.toStringAsFixed(3)}) / ${scale.toStringAsFixed(4)} = ${zA.toStringAsFixed(4)}',
      );
      steps.add(
        'From Z-Table: 1 - Φ(${zA.toStringAsFixed(3)}) = ${prob.toStringAsFixed(4)} (${(prob * 100).toStringAsFixed(2)}%)',
      );
      return ProbabilityResult(
        title: 'P($varSymbol > $a) = ${prob.toStringAsFixed(4)}',
        methodUsed:
            'Standard Normal Transformation — Z = ($varSymbol - μ) / SE',
        distType: DistributionType.normal,
        probability: prob,
        leftCritical: zA,
        rightCritical: double.infinity,
        secondaryLabel: 'Percentage',
        secondaryValue: '${(prob * 100).toStringAsFixed(2)}%',
        conditionBadge: conditionBadge,
        steps: steps,
      );
    } else {
      if (b == null || b <= a) {
        throw Exception('القيمة العليا b يجب أن تكون أكبر من a.');
      }
      final zA = (a - center) / scale;
      final zB = (b - center) / scale;
      final prob = (NormalDist.cdf(zB) - NormalDist.cdf(zA)).clamp(0.0, 1.0);
      steps.add(
        'Standardize: Z₁ = ${zA.toStringAsFixed(4)},  Z₂ = ${zB.toStringAsFixed(4)}',
      );
      steps.add(
        'From Z-Table: Φ(${zB.toStringAsFixed(3)}) - Φ(${zA.toStringAsFixed(3)}) = ${prob.toStringAsFixed(4)} (${(prob * 100).toStringAsFixed(2)}%)',
      );
      return ProbabilityResult(
        title: 'P($a < $varSymbol < $b) = ${prob.toStringAsFixed(4)}',
        methodUsed:
            'Standard Normal Transformation — Z = ($varSymbol - μ) / SE',
        distType: DistributionType.normal,
        probability: prob,
        leftCritical: zA,
        rightCritical: zB,
        secondaryLabel: 'Percentage',
        secondaryValue: '${(prob * 100).toStringAsFixed(2)}%',
        conditionBadge: conditionBadge,
        steps: steps,
      );
    }
  }
}
