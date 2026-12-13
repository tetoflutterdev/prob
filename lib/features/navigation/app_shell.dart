import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../hypothesis_test/hypothesis_screen.dart';
import '../mean_ci/mean_ci_screen.dart';
import '../probability_sampling/probability_sampling_screen.dart';
import '../proportion_ci/proportion_ci_screen.dart';
import '../tables_explorer/stat_tables_sheet.dart';
import '../variance_ci/variance_ci_screen.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _selectedIndex = 0;

  final List<Widget> _screens = const [
    MeanCiScreen(),
    VarianceCiScreen(),
    ProportionCiScreen(),
    HypothesisScreen(),
    ProbabilitySamplingScreen(),
  ];

  void _openTablesExplorer() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => const StatTablesSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.sizeOf(context).width >= 820;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final goldAccent = isDark ? AppTheme.imperialGold : AppTheme.burnishedGold;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.auto_graph_rounded, color: goldAccent, size: 22),
            const SizedBox(width: 8),
            const Flexible(
              child: Text(
                'HUE Statistics & CI',
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: OutlinedButton.icon(
              onPressed: _openTablesExplorer,
              icon: const Icon(Icons.table_chart_outlined, size: 17),
              label: const Text('Tables'),
            ),
          ),
        ],
      ),
      body: Row(
        children: [
          if (isDesktop)
            NavigationRail(
              selectedIndex: _selectedIndex,
              onDestinationSelected: (i) => setState(() => _selectedIndex = i),
              labelType: NavigationRailLabelType.all,
              destinations: const [
                NavigationRailDestination(
                  icon: Icon(Icons.functions),
                  label: Text('Mean (μ)'),
                ),
                NavigationRailDestination(
                  icon: Icon(Icons.show_chart),
                  label: Text('Variance (σ²)'),
                ),
                NavigationRailDestination(
                  icon: Icon(Icons.pie_chart_outline),
                  selectedIcon: Icon(Icons.pie_chart),
                  label: Text('Prop (P)'),
                ),
                NavigationRailDestination(
                  icon: Icon(Icons.rule_outlined),
                  selectedIcon: Icon(Icons.rule),
                  label: Text('Hypothesis'),
                ),
                NavigationRailDestination(
                  icon: Icon(Icons.analytics_outlined),
                  selectedIcon: Icon(Icons.analytics),
                  label: Text('Prob & ANOVA'),
                ),
              ],
            ),
          if (isDesktop)
            VerticalDivider(width: 1, color: goldAccent.withAlpha(80)),
          Expanded(child: _screens[_selectedIndex]),
        ],
      ),
      bottomNavigationBar: isDesktop
          ? null
          : Container(
              decoration: BoxDecoration(
                border: Border(
                  top: BorderSide(color: goldAccent.withAlpha(140), width: 1.2),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withAlpha(isDark ? 110 : 20),
                    blurRadius: 12,
                    offset: const Offset(0, -3),
                  ),
                ],
              ),
              child: NavigationBar(
                selectedIndex: _selectedIndex,
                onDestinationSelected: (i) =>
                    setState(() => _selectedIndex = i),
                destinations: const [
                  NavigationDestination(
                    icon: Icon(Icons.functions),
                    label: 'Mean μ',
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.show_chart),
                    label: 'Var σ²',
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.pie_chart_outline),
                    selectedIcon: Icon(Icons.pie_chart),
                    label: 'Prop P',
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.rule_outlined),
                    selectedIcon: Icon(Icons.rule),
                    label: 'Test H₀',
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.analytics_outlined),
                    selectedIcon: Icon(Icons.analytics),
                    label: 'ANOVA',
                  ),
                ],
              ),
            ),
    );
  }
}
