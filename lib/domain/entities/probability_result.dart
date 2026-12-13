import 'distribution_plot_spec.dart';

class ProbabilityResult {
  final String title;
  final String methodUsed;
  final DistributionType distType;
  final int degreesOfFreedom;

  final double probability;
  final double? inverseValue;
  final double leftCritical;
  final double rightCritical;

  final String secondaryLabel;
  final String secondaryValue;
  final String? conditionBadge;
  final List<String> steps;

  const ProbabilityResult({
    required this.title,
    required this.methodUsed,
    required this.distType,
    this.degreesOfFreedom = 1,
    required this.probability,
    this.inverseValue,
    required this.leftCritical,
    required this.rightCritical,
    required this.secondaryLabel,
    required this.secondaryValue,
    this.conditionBadge,
    this.steps = const [],
  });

  DistributionPlotSpec toPlotSpec() {
    return DistributionPlotSpec(
      distType: distType,
      degreesOfFreedom: degreesOfFreedom,
      alpha: (1.0 - probability).clamp(0.0, 1.0),
      leftCritical: leftCritical,
      rightCritical: rightCritical,
      isProbabilityMode: true,
    );
  }
}