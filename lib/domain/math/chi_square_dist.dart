import 'dart:math' as math;
import 'normal_dist.dart';
import 'special_functions.dart';

class ChiSquareDist {
  /// دالة الكثافة الاحتمالية (PDF) لرسم منحنى Chi-Square (x > 0)
  static double pdf(double x, int df) {
    if (x <= 0) return 0.0;
    final k = df.toDouble();
    final halfK = k / 2.0;
    final logVal = (halfK - 1.0) * math.log(x) -
        (x / 2.0) -
        (halfK * math.ln2 + SpecialFunctions.logGamma(halfK));
    return math.exp(logVal);
  }

  /// احتمال الذيل الأيمن P(Chi^2 > x)
  static double upperTailProb(double x, int df) {
    if (x <= 0) return 1.0;
    return SpecialFunctions.regularizedGammaQ(df / 2.0, x / 2.0);
  }

  /// دالة التوزيع التراكمي P(Chi^2 <= x)
  static double cdf(double x, int df) {
    if (x <= 0) return 0.0;
    return SpecialFunctions.regularizedGammaP(df / 2.0, x / 2.0);
  }

  /// استخراج القيمة الحرجة Chi^2_(rightTailAlpha, df)
  static double criticalChiSquare(
    double rightTailAlpha,
    int df, {
    bool useLectureNormalApprox = false,
  }) {
    assert(df >= 1 && rightTailAlpha > 0 && rightTailAlpha < 1);

    // تقريب المحاضرة الثانية في حالة v > 30
    if (useLectureNormalApprox && df > 30) {
      final z = NormalDist.invCdf(1.0 - rightTailAlpha);
      final term = z + math.sqrt(2.0 * df - 1.0);
      return 0.5 * term * term;
    }

    double low = 0.0;
    double high = math.max(100.0, df * 10.0);
    while (upperTailProb(high, df) > rightTailAlpha && high < 1e7) {
      high *= 2.0;
    }

    for (int i = 0; i < 80; i++) {
      final mid = (low + high) / 2.0;
      if (upperTailProb(mid, df) > rightTailAlpha) {
        low = mid;
      } else {
        high = mid;
      }
    }
    return (low + high) / 2.0;
  }
}