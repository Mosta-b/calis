import 'package:material_ui/material_ui.dart';

import 'package:calis/core/config/app_theme.dart';
import 'package:calis/src/exercise_library/presentation/widgets/pages/exercise_library_screen.dart';
import 'package:calis/src/home/presentation/widgets/pages/home_screen.dart';
import 'package:calis/src/progress/presentation/widgets/pages/progress_screen.dart';
import 'package:calis/src/timer/presentation/widgets/pages/timer_screen.dart';
import 'package:calis/src/workouts/presentation/widgets/pages/workouts_screen.dart';

/// Lets a tab ask the shell to switch to another tab.
class RootShellScope extends InheritedWidget {
  const RootShellScope({
    super.key,
    required this.goToTab,
    required super.child,
  });

  final ValueChanged<int> goToTab;

  static RootShellScope? maybeOf(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<RootShellScope>();
  }

  @override
  bool updateShouldNotify(RootShellScope oldWidget) =>
      goToTab != oldWidget.goToTab;
}

class RootShell extends StatefulWidget {
  const RootShell({super.key});

  @override
  State<RootShell> createState() => _RootShellState();
}

class _RootShellState extends State<RootShell> {
  int _index = 0;

  void _goToTab(int index) {
    if (index == _index) return;
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() => _index = index);
  }

  @override
  Widget build(BuildContext context) {
    return RootShellScope(
      goToTab: _goToTab,
      child: Scaffold(
        body: IndexedStack(
          index: _index,
          children: const [
            HomeScreen(),
            WorkoutsScreen(),
            ExerciseLibraryScreen(browse: true),
            TimerScreen(),
            ProgressScreen(),
          ],
        ),
        bottomNavigationBar: _CalisBottomBar(
          index: _index,
          onSelected: _goToTab,
        ),
      ),
    );
  }
}

class _CalisBottomBar extends StatelessWidget {
  const _CalisBottomBar({required this.index, required this.onSelected});

  final int index;
  final ValueChanged<int> onSelected;

  static const List<_NavDestination> _destinations = [
    _NavDestination(
      label: 'Today',
      icon: Icons.home_rounded,
      activeIcon: Icons.home_rounded,
    ),
    _NavDestination(
      label: 'Workouts',
      icon: Icons.fitness_center_outlined,
      activeIcon: Icons.fitness_center_rounded,
    ),
    _NavDestination(
      label: 'Library',
      icon: Icons.menu_book_outlined,
      activeIcon: Icons.menu_book_rounded,
    ),
    _NavDestination(
      label: 'Timer',
      icon: Icons.timer_outlined,
      activeIcon: Icons.timer_rounded,
    ),
    _NavDestination(
      label: 'Progress',
      icon: Icons.insights_outlined,
      activeIcon: Icons.insights_rounded,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: const Color(0xFF0E1116),
        border: Border(
          top: BorderSide(color: AppColors.stroke.withValues(alpha: 0.7)),
        ),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 68,
          child: Row(
            children: [
              for (var i = 0; i < _destinations.length; i++)
                Expanded(
                  child: _NavButton(
                    destination: _destinations[i],
                    selected: index == i,
                    onTap: () => onSelected(i),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavDestination {
  const _NavDestination({
    required this.label,
    required this.icon,
    required this.activeIcon,
  });

  final String label;
  final IconData icon;
  final IconData activeIcon;
}

class _NavButton extends StatelessWidget {
  const _NavButton({
    required this.destination,
    required this.selected,
    required this.onTap,
  });

  final _NavDestination destination;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppColors.orange : AppColors.muted;
    return Semantics(
      button: true,
      selected: selected,
      label: destination.label,
      child: InkWell(
        onTap: onTap,
        splashColor: AppColors.orange.withValues(alpha: 0.08),
        highlightColor: Colors.transparent,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              curve: Curves.easeOut,
              width: 48,
              height: 30,
              decoration: BoxDecoration(
                color: selected
                    ? AppColors.orange.withValues(alpha: 0.15)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Icon(
                selected ? destination.activeIcon : destination.icon,
                size: 21,
                color: color,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              destination.label,
              style: TextStyle(
                color: color,
                fontSize: 11.5,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                letterSpacing: 0.2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
