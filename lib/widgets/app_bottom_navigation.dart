import 'package:material_ui/material_ui.dart';
import '../core/theme/app_colors.dart';

/// Compact animated navigation bar. The shell keeps tab pages alive in its
/// PageView, preserving state and avoiding unnecessary rebuilds.
class AppBottomNavigation extends StatelessWidget {
  const AppBottomNavigation({
    super.key,
    required this.selectedIndex,
    required this.onSelect,
    required this.showFab,
  });

  final int selectedIndex;
  final ValueChanged<int> onSelect;
  final bool showFab;

  @override
  Widget build(BuildContext context) => ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
        child: BottomAppBar(
          color: AppColors.navBackground,
          elevation: 12,
          // Keep the center notch only while the floating action button is
          // visible. When it is hidden, all four destinations share the
          // available width equally, leaving no empty center slot.
          shape: showFab ? const CircularNotchedRectangle() : null,
          notchMargin: showFab ? 8 : 0,
          child: SizedBox(
            height: 58,
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 220),
              switchInCurve: Curves.easeOutCubic,
              switchOutCurve: Curves.easeInCubic,
              child: Row(
                key: ValueKey<bool>(showFab),
                children: [
                  Expanded(
                    child: _NavigationItem(icon: Icons.home_rounded, label: 'Home', index: 0, selectedIndex: selectedIndex, onSelect: onSelect),
                  ),
                  Expanded(
                    child: _NavigationItem(icon: Icons.calendar_month_rounded, label: 'Tasks', index: 1, selectedIndex: selectedIndex, onSelect: onSelect),
                  ),
                  if (showFab) const SizedBox(width: 56),
                  Expanded(
                    child: _NavigationItem(icon: Icons.description_rounded, label: 'Notes', index: 2, selectedIndex: selectedIndex, onSelect: onSelect),
                  ),
                  Expanded(
                    child: _NavigationItem(icon: Icons.person_rounded, label: 'Profile', index: 3, selectedIndex: selectedIndex, onSelect: onSelect),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
}

class _NavigationItem extends StatelessWidget {
  const _NavigationItem({
    required this.icon,
    required this.label,
    required this.index,
    required this.selectedIndex,
    required this.onSelect,
  });

  final IconData icon;
  final String label;
  final int index;
  final int selectedIndex;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final selected = selectedIndex == index;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: Tooltip(
        message: label,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: () => onSelect(index),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 210),
              curve: Curves.easeOutCubic,
              width: 53,
              height: 43,
              decoration: BoxDecoration(
                color: selected ? Colors.white.withValues(alpha: .72) : Colors.transparent,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Center(
                child: AnimatedScale(
                  duration: const Duration(milliseconds: 210),
                  scale: selected ? 1.12 : 1,
                  curve: Curves.easeOutBack,
                  child: Icon(
                    icon,
                    color: selected ? AppColors.primary : const Color(0xFFB6A8E8),
                    size: 24,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
