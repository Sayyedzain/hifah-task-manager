/// Shared dimensions for small, supplied interface icons.
abstract final class AppDimensions {
  /// Display size for navigation, notification, and project-type icons.
  static const double icon = 20;

  /// Breakpoint where compact phone popups become centered tablet dialogs.
  static const double tabletBreakpoint = 600;

  /// Maximum width for form and notification popups on wider screens.
  static const double popupMaxWidth = 560;

  /// Maximum width for project details dialogs on tablets.
  static const double detailsPopupMaxWidth = 780;

  /// Maximum width for task-group details dialogs on tablets.
  static const double taskGroupPopupMaxWidth = 680;

  /// Maximum width for floating reminder messages on tablets.
  static const double reminderPopupMaxWidth = 620;

  /// Horizontal breathing room around centered tablet popups.
  static const double tabletPopupInset = 32;

  /// Task-group icon background tile dimensions from the supplied layout.
  static const double taskGroupIconTile = 34;
  static const double taskGroupIconRadius = 9;
}
