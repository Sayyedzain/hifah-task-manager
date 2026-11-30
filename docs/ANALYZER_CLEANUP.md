# Analyzer cleanup

This update addresses the analyzer output reported for the tablet-responsive project:

- Made the notification icon's static widget subtree const.
- Removed the redundant `dart:ui` import from the responsive dialog test because `material_ui.dart` already exports `Size`.
- Added const widget construction in the icon and task-group tests.
- Replaced invalid `Container.width` / `Container.height` test access with assertions against the container's tight `BoxConstraints` and measured rendered size.

Run locally with:

```bash
flutter analyze
flutter test
```

The Flutter SDK is not available in the packaging environment, so analyzer and test execution must be confirmed locally.


## Follow-up runtime/test fixes

- Wrapped Profile account `ListTile` widgets in a local transparent `Material` so their ink effects are painted above the decorated profile card.
- Made `SectionHeading` text flexible and ellipsized, and moved the Task Groups action onto its own row on compact screens to prevent narrow-phone `RenderFlex` overflow.
- Clamped seeded sample task deadlines to the end of the current day so all three samples remain in the initial Today collection even when the app launches late in the day.
