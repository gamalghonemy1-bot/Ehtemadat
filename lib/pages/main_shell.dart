import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/app_state.dart';
import '../core/theme.dart';
import '../widgets/common.dart';
import 'compare_page.dart';
import 'distributors_page.dart';
import 'favorites_page.dart';
import 'home_page.dart';
import 'more_page.dart';

/// App frame: four tabs and the developer credit under the navigation bar on every screen.
class MainShell extends StatefulWidget {
  const MainShell({super.key});
  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _i = 0;
  final _visited = <int>{0}; // tabs are built on first visit (the distributors tab asks for GPS)

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    const pages = <Widget>[HomeTab(), DistributorsView(), FavoritesTab(), MoreTab()];
    return Directionality(
      textDirection: s.lang == 'ar' ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        body: Column(children: [
          Container(height: MediaQuery.of(context).padding.top, color: kHero),
          Expanded(
            child: IndexedStack(
              index: _i,
              children: [for (var k = 0; k < pages.length; k++) _visited.contains(k) ? pages[k] : const SizedBox.shrink()],
            ),
          ),
        ]),
        floatingActionButton: (s.compare.length >= 2 && (_i == 0 || _i == 2))
            ? FloatingActionButton.extended(
                icon: const Icon(Icons.compare_arrows_rounded),
                label: Text('${s.t('compare')} (${s.compare.length})'),
                onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ComparePage())),
              )
            : null,
        bottomNavigationBar: SafeArea(
          top: false,
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            NavigationBar(
              selectedIndex: _i,
              labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
              onDestinationSelected: (v) => setState(() {
                _i = v;
                _visited.add(v);
              }),
              destinations: [
                NavigationDestination(icon: const Icon(Icons.verified_outlined), selectedIcon: const Icon(Icons.verified), label: s.t('tab_approvals')),
                NavigationDestination(icon: const Icon(Icons.storefront_outlined), selectedIcon: const Icon(Icons.storefront), label: s.t('tab_distributors')),
                NavigationDestination(icon: const Icon(Icons.star_border_rounded), selectedIcon: const Icon(Icons.star_rounded), label: s.t('tab_favorites')),
                NavigationDestination(icon: const Icon(Icons.more_horiz), selectedIcon: const Icon(Icons.more_horiz), label: s.t('tab_more')),
              ],
            ),
            const CreditStrip(),
          ]),
        ),
      ),
    );
  }
}
