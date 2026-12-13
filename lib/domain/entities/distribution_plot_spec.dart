enum DistributionType { normal, studentT, chiSquare, fisherF }

/// مواصفات موحدة لرسم أي توزيع احتمالي أو منطقة رفض بدون ربط الرسام بنوع شاشة معين
class DistributionPlotSpec {
  final DistributionType distType;
  final int degreesOfFreedom;
  final int degreesOfFreedom2;
  final double alpha;

  final double leftCritical;
  final double rightCritical;
  final double? testStatistic;

  /// بيانات اختيارية لتبديل المحور للقيم الفعلية في فترات ثقة المتوسط والنسبة
  final bool canToggleActualScale;
  final double? pointEstimate;
  final double? actualLowerBound;
  final double? actualUpperBound;

  final bool isProbabilityMode;

  const DistributionPlotSpec({
    required this.distType,
    this.degreesOfFreedom = 1,
    this.degreesOfFreedom2 = 1,
    required this.alpha,
    required this.leftCritical,
    required this.rightCritical,
    this.testStatistic,
    this.canToggleActualScale = false,
    this.pointEstimate,
    this.actualLowerBound,
    this.actualUpperBound,
    this.isProbabilityMode = false,
  });
}