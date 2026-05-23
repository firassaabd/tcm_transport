import 'package:flutter/material.dart';

/// TabShell — wraps a set of pages in a [PageView] with a bottom nav.
///
/// Tapping the nav calls [PageController.animateToPage] → native sliding feel.
/// GoRouter stays in sync via [onTabChanged] callback → context.go(route).
///
/// Usage in ShellRoute builder:
///   builder: (context, state, child) => TabShell(
///     pages: [ HomePage(), BookingsPage(), ProfilePage() ],
///     currentIndex: _indexFromLocation(state.matchedLocation),
///     onTabChanged: (i) => context.go(routes[i]),
///     bottomNav: ClientBottomNav(...),
///   ),
///
/// NOTE: `child` from ShellRoute is intentionally ignored —
/// all pages are kept alive in the PageView, matching the jumpToPage pattern.
class TabShell extends StatefulWidget {
  const TabShell({
    super.key,
    required this.pages,
    required this.currentIndex,
    required this.onTabChanged,
    required this.bottomNav,
  });

  final List<Widget> pages;
  final int currentIndex;
  final ValueChanged<int> onTabChanged;
  final Widget bottomNav;

  @override
  State<TabShell> createState() => _TabShellState();
}

class _TabShellState extends State<TabShell> {
  late final PageController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = PageController(initialPage: widget.currentIndex);
  }

  @override
  void didUpdateWidget(TabShell old) {
    super.didUpdateWidget(old);
    // Sync PageView when GoRouter changes the route externally
    // (e.g. deep link, back button, programmatic navigation)
    if (widget.currentIndex != old.currentIndex &&
        _ctrl.hasClients &&
        _ctrl.page?.round() != widget.currentIndex) {
      _ctrl.animateToPage(
        widget.currentIndex,
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOutCubic,
      );
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _onPageChanged(int index) {
    // User swiped the PageView manually — tell GoRouter
    widget.onTabChanged(index);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: PageView(
        controller: _ctrl,
        onPageChanged: _onPageChanged,
        // Allow horizontal swipe between tabs — feels native
        physics: const BouncingScrollPhysics(),
        children: widget.pages,
      ),
      bottomNavigationBar: widget.bottomNav,
    );
  }
}

/// Helper — wraps a page so it stays alive when the user switches tabs.
/// Equivalent to AutomaticKeepAliveClientMixin but without boilerplate.
class KeepAlivePage extends StatefulWidget {
  const KeepAlivePage({super.key, required this.child});
  final Widget child;

  @override
  State<KeepAlivePage> createState() => _KeepAlivePageState();
}

class _KeepAlivePageState extends State<KeepAlivePage>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return widget.child;
  }
}
