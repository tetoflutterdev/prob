import 'distribution_plot_spec.dart';

class CiResult {
  final String title;
  final String parameterSymbol; // 'μ', 'σ²', 'P', 'n'
  final String methodUsed;
  final DistributionType distType;
  final int degreesOfFreedom;
  final double confidenceLevel;
  final double alpha;

  final double pointEstimate;
  final double lowerBound;
  final double upperBound;
  final double? standardError;

  final double leftCritical;
  final double rightCritical;

  final bool isSampleSizeMode;
  final double? exactSampleSize;

  final String? secondaryLabel;
  final String? secondaryValue;
  final List<String> steps;

  const CiResult({
    required this.title,
    required this.parameterSymbol,
    required this.methodUsed,
    required this.distType,
    this.degreesOfFreedom = 1,
    required this.confidenceLevel,
    required this.alpha,
    required this.pointEstimate,
    required this.lowerBound,
    required this.upperBound,
    this.standardError,
    required this.leftCritical,
    required this.rightCritical,
    this.isSampleSizeMode = false,
    this.exactSampleSize,
    this.secondaryLabel,
    this.secondaryValue,
    this.steps = const [],
  });

  DistributionPlotSpec toPlotSpec() {
    final isSymmetricNormalOrT =
        distType == DistributionType.normal ||
        distType == DistributionType.studentT;

    return DistributionPlotSpec(
      distType: distType,
      degreesOfFreedom: degreesOfFreedom,
      alpha: alpha,
      leftCritical: leftCritical,
      rightCritical: rightCritical,
      canToggleActualScale: !isSampleSizeMode && isSymmetricNormalOrT,
      pointEstimate: pointEstimate,
      actualLowerBound: lowerBound,
      actualUpperBound: upperBound,
    );
  }
}