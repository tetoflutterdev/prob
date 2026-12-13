import 'package:flutter/material.dart';

/// عقدة رياضية لتمثيل المعادلات بنفس تنسيق سلايدات المحاضرات
abstract class MathNode {
  const MathNode();
}

/// نص رياضي عادي أو رمز (مثل X̄, μ, σ, =, <, +)
class MathText extends MathNode {
  final String text;
  final bool isBold;
  final Color? color;

  const MathText(this.text, {this.isBold = false, this.color});
}

/// رمز مع دليل سفلي وأس علوي (مثل χ²_(α/2, df) أو Z_(α/2) أو σ₀²)
class MathSymbol extends MathNode {
  final String base;
  final String? sub;
  final String? sup;
  final bool isBold;
  final Color? color;

  const MathSymbol(
    this.base, {
    this.sub,
    this.sup,
    this.isBold = false,
    this.color,
  });
}

/// كسر حقيقي: بسط فوق خط أفقي فوق مقام
class MathFraction extends MathNode {
  final List<MathNode> numerator;
  final List<MathNode> denominator;

  const MathFraction({required this.numerator, required this.denominator});
}

/// جذر تربيعي حقيقي بعلامة الجذر وخط علوي يغطي المحتوى بالكامل
class MathSqrt extends MathNode {
  final List<MathNode> content;

  const MathSqrt(this.content);
}

/// قوسان كبيران يحيطان بتعبير مركب (مثل (Z·σ / e)²)
class MathParen extends MathNode {
  final List<MathNode> content;
  final String? sup;

  const MathParen(this.content, {this.sup});
}

/// ويدجت عرض المعادلة الرياضية مع تحجيم تلقائي لمنع أي Overflow
class MathExpressionView extends StatelessWidget {
  final List<MathNode> nodes;
  final double fontSize;
  final Color? defaultColor;

  const MathExpressionView({
    super.key,
    required this.nodes,
    this.fontSize = 15.5,
    this.defaultColor,
  });

  @override
  Widget build(BuildContext context) {
    final baseColor = defaultColor ?? Theme.of(context).colorScheme.onSurface;
    return Directionality(
      textDirection: TextDirection.ltr,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.centerLeft,
        child: _buildRow(nodes, fontSize, baseColor),
      ),
    );
  }

  Widget _buildRow(List<MathNode> items, double size, Color baseColor) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [for (final node in items) _buildNode(node, size, baseColor)],
    );
  }

  Widget _buildNode(MathNode node, double size, Color baseColor) {
    if (node is MathText) {
      return Text(
        node.text,
        style: TextStyle(
          fontSize: size,
          fontWeight: node.isBold ? FontWeight.bold : FontWeight.w500,
          color: node.color ?? baseColor,
          height: 1.25,
        ),
      );
    }

    if (node is MathSymbol) {
      final c = node.color ?? baseColor;
      return Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            node.base,
            style: TextStyle(
              fontSize: size,
              fontWeight: node.isBold ? FontWeight.bold : FontWeight.w600,
              color: c,
            ),
          ),
          if (node.sub != null || node.sup != null)
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (node.sup != null)
                  Text(
                    node.sup!,
                    style: TextStyle(
                      fontSize: size * 0.68,
                      fontWeight: FontWeight.bold,
                      color: c,
                      height: 1.0,
                    ),
                  ),
                if (node.sub != null)
                  Padding(
                    padding: EdgeInsets.only(top: node.sup != null ? 1.5 : 4.0),
                    child: Text(
                      node.sub!,
                      style: TextStyle(
                        fontSize: size * 0.68,
                        fontWeight: FontWeight.w600,
                        color: c.withAlpha(220),
                        height: 1.0,
                      ),
                    ),
                  ),
              ],
            ),
        ],
      );
    }

    if (node is MathFraction) {
      final subSize = size * 0.86;
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: IntrinsicWidth(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Padding(
                padding: const EdgeInsets.only(bottom: 2.5, left: 3, right: 3),
                child: _buildRow(node.numerator, subSize, baseColor),
              ),
              Container(height: 1.4, color: baseColor.withAlpha(210)),
              Padding(
                padding: const EdgeInsets.only(top: 2.5, left: 3, right: 3),
                child: _buildRow(node.denominator, subSize, baseColor),
              ),
            ],
          ),
        ),
      );
    }

    if (node is MathSqrt) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 3),
        child: IntrinsicHeight(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              CustomPaint(
                size: const Size(11, 22),
                painter: _RadicalPainter(color: baseColor),
              ),
              Container(
                padding: const EdgeInsets.only(top: 3, left: 2, right: 3),
                decoration: BoxDecoration(
                  border: Border(
                    top: BorderSide(color: baseColor, width: 1.35),
                  ),
                ),
                child: Center(
                  child: _buildRow(node.content, size * 0.92, baseColor),
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (node is MathParen) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '(',
            style: TextStyle(
              fontSize: size * 1.45,
              fontWeight: FontWeight.w300,
              color: baseColor,
              height: 1.05,
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: _buildRow(node.content, size, baseColor),
          ),
          Text(
            ')',
            style: TextStyle(
              fontSize: size * 1.45,
              fontWeight: FontWeight.w300,
              color: baseColor,
              height: 1.05,
            ),
          ),
          if (node.sup != null)
            Text(
              node.sup!,
              style: TextStyle(
                fontSize: size * 0.72,
                fontWeight: FontWeight.bold,
                color: baseColor,
              ),
            ),
        ],
      );
    }

    return const SizedBox.shrink();
  }
}

class _RadicalPainter extends CustomPainter {
  final Color color;
  _RadicalPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.4
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final path = Path()
      ..moveTo(0, size.height * 0.58)
      ..lineTo(size.width * 0.32, size.height * 0.52)
      ..lineTo(size.width * 0.62, size.height * 0.94)
      ..lineTo(size.width, 0.7);

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _RadicalPainter oldDelegate) =>
      oldDelegate.color != color;
}
