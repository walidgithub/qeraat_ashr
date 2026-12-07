import 'package:flutter/material.dart';
import '../data/sample_qiraat_data.dart';
import '../repositories/qiraat_repository.dart';
import 'mushaf_margin_screen.dart';
import 'qiraat_comparison_screen.dart';
import 'usul_explorer_screen.dart';

class HomeShell extends StatefulWidget {
  final QiraatRepository repository;
  final VoidCallback onToggleTheme;

  const HomeShell({
    super.key,
    required this.repository,
    required this.onToggleTheme,
  });

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _currentIndex = 0;
  String _activeRawiId = SampleQiraatData.defaultActiveRawiId;
  String _baselineRawiId = SampleQiraatData.defaultComparisonRawiId;
  String _compareFirstRawiId = 'hafs';
  String _compareSecondRawiId = 'warsh';

  void _openInMushaf(String rawiId) {
    setState(() {
      _activeRawiId = rawiId;
      _currentIndex = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      MushafMarginScreen(
        repository: widget.repository,
        activeRawiId: _activeRawiId,
        baselineRawiId: _baselineRawiId,
        onActiveRawiChanged: (id) => setState(() => _activeRawiId = id),
        onBaselineRawiChanged: (id) => setState(() => _baselineRawiId = id),
        onToggleTheme: widget.onToggleTheme,
      ),
      QiraatComparisonScreen(
        repository: widget.repository,
        firstRawiId: _compareFirstRawiId,
        secondRawiId: _compareSecondRawiId,
        onFirstRawiChanged: (id) => setState(() => _compareFirstRawiId = id),
        onSecondRawiChanged: (id) => setState(() => _compareSecondRawiId = id),
        onOpenInMushaf: _openInMushaf,
      ),
      UsulExplorerScreen(repository: widget.repository),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 900;

        if (isWide) {
          return Scaffold(
            body: Row(
              children: [
                NavigationRail(
                  selectedIndex: _currentIndex,
                  onDestinationSelected: (i) => setState(() => _currentIndex = i),
                  labelType: NavigationRailLabelType.all,
                  destinations: const [
                    NavigationRailDestination(
                      icon: Icon(Icons.menu_book_outlined),
                      selectedIcon: Icon(Icons.menu_book),
                      label: Text('المصحف والهامش'),
                    ),
                    NavigationRailDestination(
                      icon: Icon(Icons.compare_arrows_outlined),
                      selectedIcon: Icon(Icons.compare_arrows),
                      label: Text('مقارنة القراء'),
                    ),
                    NavigationRailDestination(
                      icon: Icon(Icons.account_tree_outlined),
                      selectedIcon: Icon(Icons.account_tree),
                      label: Text('أصول القراءات'),
                    ),
                  ],
                ),
                const VerticalDivider(width: 1),
                Expanded(child: pages[_currentIndex]),
              ],
            ),
          );
        }

        return Scaffold(
          body: pages[_currentIndex],
          bottomNavigationBar: NavigationBar(
            selectedIndex: _currentIndex,
            onDestinationSelected: (i) => setState(() => _currentIndex = i),
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.menu_book_outlined),
                selectedIcon: Icon(Icons.menu_book),
                label: 'المصحف والهامش',
              ),
              NavigationDestination(
                icon: Icon(Icons.compare_arrows_outlined),
                selectedIcon: Icon(Icons.compare_arrows),
                label: 'مقارنة القراء',
              ),
              NavigationDestination(
                icon: Icon(Icons.account_tree_outlined),
                selectedIcon: Icon(Icons.account_tree),
                label: 'أصول القراءات',
              ),
            ],
          ),
        );
      },
    );
  }
}
