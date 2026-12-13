import 'dart:math' as math;

/// دوال رياضية خاصة مشتركة بين التوزيعات الاحتمالية (Pure Dart)
class SpecialFunctions {
  /// حساب ln(Gamma(z)) باستخدام تقريب Lanczos وصيغة الانعكاس للقيم z < 0.5
  static double logGamma(double z) {
    const coeffs = [
      0.99999999999980993,
      676.5203681218851,
      -1259.1392167224028,
      771.32342877765313,
      -176.61502916214059,
      12.507343278686905,
      -0.13857109526572012,
      9.9843695780195716e-6,
      1.5056327351493116e-7,
    ];

    if (z < 0.5) {
      return math.log(math.pi / math.sin(math.pi * z)) - logGamma(1.0 - z);
    }

    z -= 1.0;
    double x = coeffs[0];
    for (int i = 1; i < coeffs.length; i++) {
      x += coeffs[i] / (z + i);
    }
    final t = z + 7.5;
    return 0.5 * math.log(2.0 * math.pi) +
        (z + 0.5) * math.log(t) -
        t +
        math.log(x);
  }

  /// دالة بيتا غير المكتملة المنتظمة I_x(a, b) لتوزيعي Student-t و Fisher-F
  static double regularizedIncompleteBeta(double x, double a, double b) {
    if (x <= 0.0) return 0.0;
    if (x >= 1.0) return 1.0;

    final bt = math.exp(
      logGamma(a + b) -
          logGamma(a) -
          logGamma(b) +
          a * math.log(x) +
          b * math.log(1.0 - x),
    );

    if (x < (a + 1.0) / (a + b + 2.0)) {
      return bt * _betaContinuedFraction(x, a, b) / a;
    } else {
      return 1.0 - bt * _betaContinuedFraction(1.0 - x, b, a) / b;
    }
  }

  /// طريقة الكسر المستمر (Lentz's Method) لدالة بيتا
  static double _betaContinuedFraction(double x, double a, double b) {
    const int maxIter = 200;
    const double eps = 1e-12;
    const double fpMin = 1e-30;

    final qab = a + b;
    final qap = a + 1.0;
    final qam = a - 1.0;
    double c = 1.0;
    double d = 1.0 - qab * x / qap;
    if (d.abs() < fpMin) d = fpMin;
    d = 1.0 / d;
    double h = d;

    for (int m = 1; m <= maxIter; m++) {
      final m2 = 2 * m;
      double aa = m * (b - m) * x / ((qam + m2) * (a + m2));
      d = 1.0 + aa * d;
      if (d.abs() < fpMin) d = fpMin;
      c = 1.0 + aa / c;
      if (c.abs() < fpMin) c = fpMin;
      d = 1.0 / d;
      h *= d * c;

      aa = -(a + m) * (qab + m) * x / ((a + m2) * (qap + m2));
      d = 1.0 + aa * d;
      if (d.abs() < fpMin) d = fpMin;
      c = 1.0 + aa / c;
      if (c.abs() < fpMin) c = fpMin;
      d = 1.0 / d;
      final del = d * c;
      h *= del;
      if ((del - 1.0).abs() < eps) break;
    }
    return h;
  }

  /// دالة جاما العلوية المنتظمة Q(a, x) = 1 - P(a, x) لتوزيع Chi-Square
  static double regularizedGammaQ(double a, double x) {
    if (x <= 0.0) return 1.0;
    if (x < a + 1.0) {
      return (1.0 - _gammaSeriesP(a, x)).clamp(0.0, 1.0);
    }
    return _gammaContinuedFractionQ(a, x).clamp(0.0, 1.0);
  }

  /// دالة جاما السفلية المنتظمة P(a, x)
  static double regularizedGammaP(double a, double x) {
    if (x <= 0.0) return 0.0;
    if (x < a + 1.0) {
      return _gammaSeriesP(a, x).clamp(0.0, 1.0);
    }
    return (1.0 - _gammaContinuedFractionQ(a, x)).clamp(0.0, 1.0);
  }

  static double _gammaSeriesP(double a, double x) {
    double sum = 1.0 / a;
    double term = sum;
    double ap = a;
    for (int n = 1; n <= 200; n++) {
      ap += 1.0;
      term *= x / ap;
      sum += term;
      if (term.abs() < sum.abs() * 1e-12) break;
    }
    return sum * math.exp(-x + a * math.log(x) - logGamma(a));
  }

  static double _gammaContinuedFractionQ(double a, double x) {
    double b = x + 1.0 - a;
    double c = 1e30;
    double d = 1.0 / b;
    double h = d;
    for (int i = 1; i <= 200; i++) {
      final an = -i * (i - a);
      b += 2.0;
      d = an * d + b;
      if (d.abs() < 1e-30) d = 1e-30;
      c = b + an / c;
      if (c.abs() < 1e-30) c = 1e-30;
      d = 1.0 / d;
      final del = d * c;
      h *= del;
      if ((del - 1.0).abs() < 1e-12) break;
    }
    return math.exp(-x + a * math.log(x) - logGamma(a)) * h;
  }
}