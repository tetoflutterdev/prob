import 'distribution_plot_spec.dart';

class AnovaGroupSummary {
  final int groupIndex; // 1-based
  final String label;
  final List<double> values;
  final int count;
  final double sum;
  final double mean;
  final double variance;

  const AnovaGroupSummary({
    required this.groupIndex,
    required this.label,
    required this.values,
    required this.count,
    required this.sum,
    required this.mean,
    required this.variance,
  });
}

class AnovaResult {
  final List<AnovaGroupSummary> groups;
  final int k; // عدد المجموعات (Treatments)
  final int totalN; // إجمالي المشاهدات N
  final double grandTotal; // y_..
  final double grandMean; // y_bar_..

  final double sstr; // Sum of Squares Between Treatments
  final double sse; // Sum of Squares Error (Within)
  final double sst; // Total Sum of Squares

  final int dfBetween; // k - 1
  final int dfWithin; // N - k
  final int dfTotal; // N - 1

  final double mstr; // SSTR / (k - 1)
  final double mse; // SSE / (N - k)
  final double fStatistic; // MSTR / MSE
  final double criticalF; // F_(alpha, k - 1, N - k)
  final double pValue;
  final double alpha;
  final bool isRejected;

  final List<String> steps;

  const AnovaResult({
    required this.groups,
    required this.k,
    required this.totalN,
    required this.grandTotal,
    required this.grandMean,
    required this.sstr,
    required this.sse,
    required this.sst,
    required this.dfBetween,
    required this.dfWithin,
    required this.dfTotal,
    required this.mstr,
    required this.mse,
    required this.fStatistic,
    required this.criticalF,
    required this.pValue,
    required this.alpha,
    required this.isRejected,
    this.steps = const [],
  });

  DistributionPlotSpec toPlotSpec() {
    return DistributionPlotSpec(
      distType: DistributionType.fisherF,
      degreesOfFreedom: dfBetween,
      degreesOfFreedom2: dfWithin,
      alpha: alpha,
      leftCritical: double.negativeInfinity, // اختبار ANOVA دائماً ذيل أيمن
      rightCritical: criticalF,
      testStatistic: fStatistic,
    );
  }
}
