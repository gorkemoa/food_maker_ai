import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/localization_service.dart';
import '../services/theme_service.dart';
import '../viewmodels/recipe_viewmodel.dart';
import 'home_view.dart';
import 'history_view.dart';
import 'favorites_view.dart';
import 'settings_view.dart';

class MainNavView extends StatefulWidget {
  const MainNavView({super.key});

  @override
  State<MainNavView> createState() => _MainNavViewState();
}

class _MainNavViewState extends State<MainNavView> {
  int _currentIndex = 0;

  static const List<Widget> _pages = [
    HomeView(),
    HistoryView(),
    FavoritesView(),
    SettingsView(),
  ];

  @override
  Widget build(BuildContext context) {
    final loc = context.watch<LocalizationService>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? AppTheme.darkSurface : AppTheme.lightSurface;
    final selected = isDark ? AppTheme.primaryGold : AppTheme.primaryGoldDark;
    final unselected =
        isDark ? AppTheme.darkTextSecondary : AppTheme.lightTextSecondary;
    final border =
        isDark ? AppTheme.darkSeparator : AppTheme.lightSeparator;

    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _pages,
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: bg,
          border: Border(
            top: BorderSide(color: border, width: 0.5),
          ),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _NavItem(
                  icon: Icons.home_rounded,
                  label: loc('nav_home'),
                  isSelected: _currentIndex == 0,
                  selectedColor: selected,
                  unselectedColor: unselected,
                  onTap: () => _onTap(0),
                ),
                _NavItem(
                  icon: Icons.history_rounded,
                  label: loc('nav_history'),
                  isSelected: _currentIndex == 1,
                  selectedColor: selected,
                  unselectedColor: unselected,
                  onTap: () => _onTap(1),
                ),
                _NavItem(
                  icon: Icons.bookmark_rounded,
                  label: loc('nav_favorites'),
                  isSelected: _currentIndex == 2,
                  selectedColor: selected,
                  unselectedColor: unselected,
                  onTap: () => _onTap(2),
                ),
                _NavItem(
                  icon: Icons.settings_rounded,
                  label: loc('nav_settings'),
                  isSelected: _currentIndex == 3,
                  selectedColor: selected,
                  unselectedColor: unselected,
                  onTap: () => _onTap(3),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _onTap(int index) {
    if (index == _currentIndex) return;
    if (index == 1 || index == 2) {
      context.read<RecipeViewModel>().refresh();
    }
    setState(() => _currentIndex = index);
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isSelected;
  final Color selectedColor;
  final Color unselectedColor;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.selectedColor,
    required this.unselectedColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = isSelected ? selectedColor : unselectedColor;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: isSelected
                    ? selectedColor.withValues(alpha: 0.12)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, size: 22, color: color),
            ),
            const SizedBox(height: 2),
            AnimatedDefaultTextStyle(
              duration: const Duration(milliseconds: 200),
              style: TextStyle(
                fontSize: 10,
                fontWeight:
                    isSelected ? FontWeight.w600 : FontWeight.w400,
                color: color,
              ),
              child: Text(label),
            ),
          ],
        ),
      ),
    );
  }
}
