import 'distribution_plot_spec.dart';

enum HypothesisTail { left, twoTailed, right }

class HypothesisResult {
  final String title;
  final String parameterSymbol; // 'μ', 'σ²', 'P'
  final String nullHypothesis;
  final String alternativeHypothesis;
  final HypothesisTail tailType;
  final String methodUsed;

  final DistributionType distType;
  final int degreesOfFreedom;
  final double alpha;

  final String statisticSymbol; // 'Z', 'T', 'χ²'
  final double testStatistic;
  final double leftCritical;
  final double rightCritical;
  final double pValue;
  final bool isRejected;

  final String? correspondingCi;
  final String? conditionNote;
  final List<String> steps;

  const HypothesisResult({
    required this.title,
    required this.parameterSymbol,
    required this.nullHypothesis,
    required this.alternativeHypothesis,
    required this.tailType,
    required this.methodUsed,
    required this.distType,
    this.degreesOfFreedom = 1,
    required this.alpha,
    required this.statisticSymbol,
    required this.testStatistic,
    required this.leftCritical,
    required this.rightCritical,
    required this.pValue,
    required this.isRejected,
    this.correspondingCi,
    this.conditionNote,
    this.steps = const [],
  });

  DistributionPlotSpec toPlotSpec() {
    return DistributionPlotSpec(
      distType: distType,
      degreesOfFreedom: degreesOfFreedom,
      alpha: alpha,
      leftCritical: leftCritical,
      rightCritical: rightCritical,
      testStatistic: testStatistic,
    );
  }
}