import 'dart:math' as math;
import '../../entities/anova_result.dart';
import '../../math/fisher_f_dist.dart';

class CalculateOneWayAnova {
  static AnovaResult execute({
    required List<List<double>> groupsData,
    List<String>? groupLabels,
    required double alpha,
  }) {
    if (groupsData.length < 3) {
      throw Exception(
        'أدخل 3 مجموعات (Treatments) على الأقل لتحليل التباين ANOVA.',
      );
    }
    if (alpha <= 0 || alpha >= 1) {
      throw Exception('مستوى المعنوية α يجب أن يكون بين 0 و 1.');
    }

    final k = groupsData.length;
    final summaries = <AnovaGroupSummary>[];
    int totalN = 0;
    double grandTotal = 0.0;
    double sumAllSquares = 0.0;
    double sumGroupSqOverN = 0.0;

    for (int i = 0; i < k; i++) {
      final vals = groupsData[i];
      if (vals.length < 2) {
        throw Exception(
          'المجموعة رقم ${i + 1} يجب أن تحتوي على قيمتين على الأقل.',
        );
      }
      final ni = vals.length;
      final sumI = vals.reduce((a, b) => a + b);
      final meanI = sumI / ni;
      final varI =
          vals.fold(0.0, (s, x) => s + math.pow(x - meanI, 2)) / (ni - 1);

      totalN += ni;
      grandTotal += sumI;
      sumAllSquares += vals.fold(0.0, (s, x) => s + x * x);
      sumGroupSqOverN += (sumI * sumI) / ni;

      final label =
          (groupLabels != null &&
              i < groupLabels.length &&
              groupLabels[i].trim().isNotEmpty)
          ? groupLabels[i].trim()
          : 'Group ${i + 1}';

      summaries.add(
        AnovaGroupSummary(
          groupIndex: i + 1,
          label: label,
          values: vals,
          count: ni,
          sum: sumI,
          mean: meanI,
          variance: varI,
        ),
      );
    }

    final grandMean = grandTotal / totalN;
    final correctionFactor = (grandTotal * grandTotal) / totalN;

    final sst = (sumAllSquares - correctionFactor).clamp(0.0, double.infinity);
    final sstr = (sumGroupSqOverN - correctionFactor).clamp(
      0.0,
      double.infinity,
    );
    final sse = (sst - sstr).clamp(0.0, double.infinity);

    final dfBetween = k - 1;
    final dfWithin = totalN - k;
    final dfTotal = totalN - 1;

    final mstr = sstr / dfBetween;
    final mse = sse / dfWithin;

    if (mse <= 1e-12) {
      throw Exception(
        'التباين داخل المجموعات (MSE) يساوي صفر؛ لا يمكن حساب نسبة F.',
      );
    }

    final fStat = mstr / mse;
    final critF = FisherFDist.criticalF(alpha, dfBetween, dfWithin);
    final pValue = FisherFDist.rightTailProb(fStat, dfBetween, dfWithin);
    final rejectH0 = fStat > critF;

    final groupMeansText = summaries
        .map(
          (g) =>
              '${g.label}: n=${g.count}, y=${g.sum.toStringAsFixed(2)}, ȳ=${g.mean.toStringAsFixed(2)}',
        )
        .join(' | ');

    return AnovaResult(
      groups: summaries,
      k: k,
      totalN: totalN,
      grandTotal: grandTotal,
      grandMean: grandMean,
      sstr: sstr,
      sse: sse,
      sst: sst,
      dfBetween: dfBetween,
      dfWithin: dfWithin,
      dfTotal: dfTotal,
      mstr: mstr,
      mse: mse,
      fStatistic: fStat,
      criticalF: critF,
      pValue: pValue,
      alpha: alpha,
      isRejected: rejectH0,
      steps: [
        'Groups Summary ($k treatments, N = $totalN): $groupMeansText',
        'Grand Total y.. = ${grandTotal.toStringAsFixed(2)}, Grand Mean ȳ.. = ${grandMean.toStringAsFixed(3)}, CF = y..² / N = ${correctionFactor.toStringAsFixed(3)}',
        'Step 1 (Hypotheses): H₀: μ₁ = μ₂ = ... = μ_$k  vs  H₁: At least one mean differs',
        'Step 2 (Critical Value): F_($alpha, $dfBetween, $dfWithin) = ${critF.toStringAsFixed(4)}',
        'Step 3 (Sums of Squares): SST = ${sst.toStringAsFixed(3)}, SSTR = ${sstr.toStringAsFixed(3)}, SSE = SST - SSTR = ${sse.toStringAsFixed(3)}',
        'Step 4 (Mean Squares & F): MSTR = ${sstr.toStringAsFixed(3)} / $dfBetween = ${mstr.toStringAsFixed(3)}, MSE = ${sse.toStringAsFixed(3)} / $dfWithin = ${mse.toStringAsFixed(3)} ⇒ F = MSTR / MSE = ${fStat.toStringAsFixed(4)}',
        'Step 5 (Decision): ${rejectH0 ? "F (${fStat.toStringAsFixed(3)}) > F_crit (${critF.toStringAsFixed(3)}) ⇒ Reject H₀ (Significant difference)" : "F (${fStat.toStringAsFixed(3)}) ≤ F_crit (${critF.toStringAsFixed(3)}) ⇒ Fail to Reject H₀"} (P-value = ${pValue.toStringAsFixed(4)})',
      ],
    );
  }
}
