import 'dart:math' as math;
import 'special_functions.dart';

class StudentTDist {
  /// دالة الكثافة الاحتمالية (PDF) لتوزيع T بدرجات حرية df
  static double pdf(double t, int df) {
    final v = df.toDouble();
    final logCoeff =
        SpecialFunctions.logGamma((v + 1.0) / 2.0) -
        (0.5 * math.log(v * math.pi) + SpecialFunctions.logGamma(v / 2.0));
    return math.exp(logCoeff - ((v + 1.0) / 2.0) * math.log(1.0 + (t * t) / v));
  }

  /// احتمال الذيل الأيمن P(T > t) للقيم الموجبة t >= 0
  static double rightTailProb(double t, int df) {
    if (t <= 0) return 0.5;
    final v = df.toDouble();
    final x = v / (v + t * t);
    return SpecialFunctions.regularizedIncompleteBeta(x, v / 2.0, 0.5);
  }

  static double cdf(double t, int df) {
    if (t == 0) return 0.5;
    return t > 0 ? 1.0 - rightTailProb(t, df) : rightTailProb(-t, df);
  }

  /// القيمة الحرجة t_(alpha/2, df)
  static double criticalT(double alphaOverTwo, int df) {
    assert(df >= 1 && alphaOverTwo > 0 && alphaOverTwo < 0.5);
    double low = 0.0;
    double high = 1000.0;
    for (int i = 0; i < 70; i++) {
      final mid = (low + high) / 2.0;
      if (rightTailProb(mid, df) > alphaOverTwo) {
        low = mid;
      } else {
        high = mid;
      }
    }
    return (low + high) / 2.0;
  }
}
