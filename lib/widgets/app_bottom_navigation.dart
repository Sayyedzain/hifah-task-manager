import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../core/theme/app_colors.dart';

/// Compact animated navigation bar. The shell keeps each tab mounted in its
/// IndexedStack so switching tabs preserves state and scroll positions.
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
          // Keep the bar itself flat; shadows belong to the FAB and icons.
          elevation: 0,
          shape: showFab ? const CircularNotchedRectangle() : null,
          notchMargin: showFab ? 8 : 0,
          child: SizedBox(
            height: 58,
            child: Stack(
              alignment: Alignment.center,
              children: [
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 220),
                  switchInCurve: Curves.easeOutCubic,
                  switchOutCurve: Curves.easeInCubic,
                  child: Row(
                    key: ValueKey<bool>(showFab),
                    children: [
                      Expanded(
                        child: _NavigationItem(
                          assetPath: 'assets/icons/task_bar/home.png',
                          label: 'Home',
                          index: 0,
                          selectedIndex: selectedIndex,
                          onSelect: onSelect,
                        ),
                      ),
                      Expanded(
                        child: _NavigationItem(
                          assetPath: 'assets/icons/task_bar/calendar.png',
                          label: 'Tasks',
                          index: 1,
                          selectedIndex: selectedIndex,
                          onSelect: onSelect,
                        ),
                      ),
                      if (showFab) const SizedBox(width: 56),
                      Expanded(
                        child: _NavigationItem(
                          assetPath: 'assets/icons/task_bar/document-text.png',
                          label: 'Notes',
                          index: 2,
                          selectedIndex: selectedIndex,
                          onSelect: onSelect,
                        ),
                      ),
                      Expanded(
                        child: _NavigationItem(
                          assetPath: 'assets/icons/task_bar/profile-2user.png',
                          label: 'Profile',
                          index: 3,
                          selectedIndex: selectedIndex,
                          onSelect: onSelect,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      );
}

class _NavigationItem extends StatelessWidget {
  const _NavigationItem({
    required this.assetPath,
    required this.label,
    required this.index,
    required this.selectedIndex,
    required this.onSelect,
  });

  final String assetPath;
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
            // The active state is communicated by the filled purple icon,
            // not by a background tile, ripple, or hover highlight.
            splashFactory: NoSplash.splashFactory,
            splashColor: Colors.transparent,
            highlightColor: Colors.transparent,
            hoverColor: Colors.transparent,
            focusColor: Colors.transparent,
            child: SizedBox(
              width: 56,
              height: 58,
              child: Center(
                child: AnimatedScale(
                  duration: const Duration(milliseconds: 210),
                  scale: selected ? 1.08 : 1,
                  curve: Curves.easeOutBack,
                  child: Stack(
                    alignment: Alignment.center,
                    clipBehavior: Clip.none,
                    children: [
                      // Duplicate the icon's alpha silhouette, tint it purple,
                      // move it slightly down and blur it to create a soft
                      // drop shadow like the supplied reference screenshot.
                      IgnorePointer(
                        child: Transform.translate(
                          offset: const Offset(0, 5),
                          child: ImageFiltered(
                            imageFilter: ui.ImageFilter.blur(
                              sigmaX: 3.5,
                              sigmaY: 3.5,
                            ),
                            child: ColorFiltered(
                              colorFilter: ColorFilter.mode(
                                AppColors.primary.withValues(
                                  alpha: selected ? .38 : .22,
                                ),
                                BlendMode.srcIn,
                              ),
                              child: Image.asset(
                                assetPath,
                                width: 24,
                                height: 24,
                                fit: BoxFit.contain,
                                filterQuality: FilterQuality.high,
                              ),
                            ),
                          ),
                        ),
                      ),
                      ColorFiltered(
                        colorFilter: ColorFilter.mode(
                          selected ? AppColors.primary : const Color(0xFFB6A8E8),
                          BlendMode.srcIn,
                        ),
                        child: Image.asset(
                          assetPath,
                          width: 24,
                          height: 24,
                          fit: BoxFit.contain,
                          filterQuality: FilterQuality.high,
                        ),
                      ),
                    ],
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
