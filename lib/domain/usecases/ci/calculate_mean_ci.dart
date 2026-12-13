import 'dart:math' as math;
import '../../entities/ci_result.dart';
import '../../entities/distribution_plot_spec.dart';
import '../../math/normal_dist.dart';
import '../../math/student_t_dist.dart';

class CalculateMeanCi {
  static CiResult fromSummary({
    required double xBar,
    required double stdDev,
    required int n,
    required bool isSigmaKnown,
    required double confidenceLevel,
  }) {
    if (n < 2 || stdDev <= 0) {
      throw Exception('تأكد أن حجم العينة n ≥ 2 والانحراف المعياري > 0.');
    }
    final steps = <String>[
      'Given: n = $n, X̄ = $xBar, ${isSigmaKnown ? "σ" : "s"} = $stdDev',
    ];
    return _compute(
      xBar: xBar,
      stdDev: stdDev,
      n: n,
      isSigmaKnown: isSigmaKnown,
      confidenceLevel: confidenceLevel,
      initialSteps: steps,
    );
  }

  static CiResult fromRawValues({
    required List<double> values,
    double? knownSigma,
    required double confidenceLevel,
  }) {
    if (values.length < 2) {
      throw Exception('أدخل قيمتين على الأقل لحساب فترة الثقة.');
    }
    final n = values.length;
    final xBar = values.reduce((a, b) => a + b) / n;
    final bool isSigmaKnown = knownSigma != null;
    final double stdDev;
    final List<String> steps;

    if (isSigmaKnown) {
      if (knownSigma <= 0)
        throw Exception('الانحراف المعياري σ يجب أن يكون > 0.');
      stdDev = knownSigma;
      steps = [
        'From $n raw values: X̄ = Σx / n = ${xBar.toStringAsFixed(4)}, Given σ = $stdDev',
      ];
    } else {
      final sumSqDiff = values.fold(
        0.0,
        (sum, x) => sum + math.pow(x - xBar, 2),
      );
      stdDev = math.sqrt(sumSqDiff / (n - 1));
      steps = [
        'From $n raw values: X̄ = Σx / n = ${xBar.toStringAsFixed(4)}, Sample s = ${stdDev.toStringAsFixed(4)}',
      ];
    }

    return _compute(
      xBar: xBar,
      stdDev: stdDev,
      n: n,
      isSigmaKnown: isSigmaKnown,
      confidenceLevel: confidenceLevel,
      initialSteps: steps,
    );
  }

  static CiResult fromSums({
    required int n,
    required double sumX,
    required double sumX2,
    double? knownSigma,
    required double confidenceLevel,
  }) {
    if (n < 2) throw Exception('حجم العينة n يجب أن يكون ≥ 2.');
    final xBar = sumX / n;
    final bool isSigmaKnown = knownSigma != null;
    final double stdDev;
    final List<String> steps = [
      'X̄ = Σx / n = $sumX / $n = ${xBar.toStringAsFixed(4)}',
    ];

    if (isSigmaKnown) {
      if (knownSigma <= 0)
        throw Exception('الانحراف المعياري σ يجب أن يكون > 0.');
      stdDev = knownSigma;
      steps.add('Given Population σ = $stdDev');
    } else {
      final variance = (sumX2 - (sumX * sumX) / n) / (n - 1);
      if (variance <= 0) {
        throw Exception('قيم المجاميع غير متناسقة (التباين ≤ 0).');
      }
      stdDev = math.sqrt(variance);
      steps.add(
        's² = [Σx² - (Σx)²/n] / (n - 1) = ${variance.toStringAsFixed(4)} ⇒ s = ${stdDev.toStringAsFixed(4)}',
      );
    }

    return _compute(
      xBar: xBar,
      stdDev: stdDev,
      n: n,
      isSigmaKnown: isSigmaKnown,
      confidenceLevel: confidenceLevel,
      initialSteps: steps,
    );
  }

  static CiResult requiredSampleSize({
    required double stdDev,
    required double marginOfError,
    required double confidenceLevel,
  }) {
    if (stdDev <= 0 || marginOfError <= 0) {
      throw Exception('تأكد أن الانحراف المعياري وهامش الخطأ > 0.');
    }
    final alpha = 1.0 - confidenceLevel;
    final alphaOverTwo = alpha / 2.0;
    final zCrit = NormalDist.criticalZ(alphaOverTwo);
    final exactN = math.pow((zCrit * stdDev) / marginOfError, 2).toDouble();
    final requiredN = exactN.ceil();

    return CiResult(
      title:
          'Required Sample Size (n) at ${(confidenceLevel * 100).toStringAsFixed(0)}% Confidence',
      parameterSymbol: 'n',
      methodUsed: 'Sample Size Formula — e = Z_(α/2) · (σ / √n)',
      distType: DistributionType.normal,
      confidenceLevel: confidenceLevel,
      alpha: alpha,
      pointEstimate: requiredN.toDouble(),
      lowerBound: -zCrit,
      upperBound: zCrit,
      leftCritical: -zCrit,
      rightCritical: zCrit,
      isSampleSizeMode: true,
      exactSampleSize: exactN,
      secondaryLabel: 'Exact Value before Rounding',
      secondaryValue: exactN.toStringAsFixed(2),
      steps: [
        'Given: σ = $stdDev, Margin of Error (e) = $marginOfError, 1 - α = $confidenceLevel ⇒ α/2 = ${alphaOverTwo.toStringAsFixed(4)}',
        'Critical Value: Z_(${alphaOverTwo.toStringAsFixed(4)}) = ${zCrit.toStringAsFixed(4)}',
        'Law: n = [ (Z_(α/2) · σ) / e ]²',
        'Substitution: n = [ (${zCrit.toStringAsFixed(3)} × $stdDev) / $marginOfError ]² = ${exactN.toStringAsFixed(2)}',
        'Required Sample Size (rounded up): n = $requiredN',
      ],
    );
  }

  static CiResult _compute({
    required double xBar,
    required double stdDev,
    required int n,
    required bool isSigmaKnown,
    required double confidenceLevel,
    required List<String> initialSteps,
  }) {
    if (n < 2 || stdDev <= 0) {
      throw Exception('تأكد أن n ≥ 2 والانحراف المعياري > 0.');
    }

    final alpha = 1.0 - confidenceLevel;
    final alphaOverTwo = alpha / 2.0;
    final bool useZ = isSigmaKnown || n >= 30;
    final double criticalVal = useZ
        ? NormalDist.criticalZ(alphaOverTwo)
        : StudentTDist.criticalT(alphaOverTwo, n - 1);

    final double se = stdDev / math.sqrt(n);
    final double marginOfError = criticalVal * se;
    final double lcl = xBar - marginOfError;
    final double ucl = xBar + marginOfError;

    final String critSymbol = useZ
        ? 'Z_(${alphaOverTwo.toStringAsFixed(4)})'
        : 't_(${alphaOverTwo.toStringAsFixed(4)}, ${n - 1})';
    final String stdSymbol = isSigmaKnown ? 'σ' : 's';

    final steps = <String>[
      ...initialSteps,
      'Confidence Level = ${(confidenceLevel * 100).toStringAsFixed(0)}% ⇒ α = ${alpha.toStringAsFixed(3)}, α/2 = ${alphaOverTwo.toStringAsFixed(4)}',
      'Critical Value: $critSymbol = ${criticalVal.toStringAsFixed(4)}',
      'Law: X̄ - $critSymbol · ($stdSymbol / √n) < μ < X̄ + $critSymbol · ($stdSymbol / √n)',
      'Substitution: ${xBar.toStringAsFixed(3)} ± ${criticalVal.toStringAsFixed(3)} × (${stdDev.toStringAsFixed(3)} / √$n) = ${xBar.toStringAsFixed(3)} ± ${marginOfError.toStringAsFixed(4)}',
      'Result: ${lcl.toStringAsFixed(4)} < μ < ${ucl.toStringAsFixed(4)}',
    ];

    final String methodLabel = useZ
        ? (isSigmaKnown
              ? 'Z-Distribution (σ Known)'
              : 'Z-Distribution (σ Unknown, n ≥ 30)')
        : 'Student-t Distribution (σ Unknown, n < 30, df = ${n - 1})';

    return CiResult(
      title:
          '${(confidenceLevel * 100).toStringAsFixed(0)}% Confidence Interval for Mean (μ)',
      parameterSymbol: 'μ',
      methodUsed: methodLabel,
      distType: useZ ? DistributionType.normal : DistributionType.studentT,
      degreesOfFreedom: n - 1,
      confidenceLevel: confidenceLevel,
      alpha: alpha,
      pointEstimate: xBar,
      lowerBound: lcl,
      upperBound: ucl,
      standardError: se,
      leftCritical: -criticalVal,
      rightCritical: criticalVal,
      secondaryLabel: 'Critical $critSymbol',
      secondaryValue: '±${criticalVal.toStringAsFixed(4)}',
      steps: steps,
    );
  }
}
