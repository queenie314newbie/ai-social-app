import 'package:flutter/material.dart';

import 'ai_tools_screen.dart';
import 'photo_grid_screen.dart';
import 'video_feed_screen.dart';

/// Hosts the three top-level surfaces behind a bottom navigation bar.
///
/// Owns the [PageController] (created in [initState], disposed in [dispose]) and
/// keeps it in sync with the selected destination in both directions: tapping a
/// destination animates the page view, and swiping the page view updates the
/// bar.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  static const List<_Destination> _destinations = <_Destination>[
    _Destination(
      label: 'Feed',
      icon: Icons.play_circle_outline,
      selectedIcon: Icons.play_circle,
    ),
    _Destination(
      label: 'Photos',
      icon: Icons.grid_view_outlined,
      selectedIcon: Icons.grid_view,
    ),
    _Destination(
      label: 'AI',
      icon: Icons.auto_awesome_outlined,
      selectedIcon: Icons.auto_awesome,
    ),
  ];

  late final PageController _pageController;
  int _selectedIndex = 0;

  /// Destination index the page view is currently animating towards, if any.
  ///
  /// Animating from tab 0 to tab 2 passes through page 1, which fires
  /// `onPageChanged(1)` and would briefly highlight the middle tab. While an
  /// animation is in flight we let the selection stand and ignore page changes.
  int? _animatingTo;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: _selectedIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _onDestinationSelected(int index) {
    if (index == _selectedIndex && _animatingTo == null) {
      return;
    }

    setState(() => _selectedIndex = index);
    _animatingTo = index;

    _pageController
        .animateToPage(
          index,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeInOut,
        )
        .whenComplete(() {
      if (!mounted) {
        return;
      }
      // Only clear the guard if no later tap retargeted the animation.
      if (_animatingTo == index) {
        _animatingTo = null;
      }
    });
  }

  void _onPageChanged(int index) {
    if (_animatingTo != null || index == _selectedIndex) {
      return;
    }
    setState(() => _selectedIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: PageView(
        controller: _pageController,
        onPageChanged: _onPageChanged,
        children: const <Widget>[
          VideoFeedScreen(),
          PhotoGridScreen(),
          AiToolsScreen(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: _onDestinationSelected,
        destinations: <Widget>[
          for (final destination in _destinations)
            NavigationDestination(
              icon: Icon(destination.icon),
              selectedIcon: Icon(destination.selectedIcon),
              label: destination.label,
            ),
        ],
      ),
    );
  }
}

class _Destination {
  const _Destination({
    required this.label,
    required this.icon,
    required this.selectedIcon,
  });

  final String label;
  final IconData icon;
  final IconData selectedIcon;
}
