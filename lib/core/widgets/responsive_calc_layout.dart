import 'package:flutter/material.dart';

class ResponsiveCalcLayout extends StatelessWidget {
  final Widget inputSection;
  final Widget resultAndChartSection;

  const ResponsiveCalcLayout({
    super.key,
    required this.inputSection,
    required this.resultAndChartSection,
  });

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    if (width >= 960) {
      return SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(flex: 5, child: inputSection),
            const SizedBox(width: 20),
            Expanded(flex: 6, child: resultAndChartSection),
          ],
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        inputSection,
        const SizedBox(height: 16),
        resultAndChartSection,
      ],
    );
  }
}
