# Hifah Task Management App

Flutter implementation of the Hifah Technologies Mobile App Development Internship assessment, using the supplied design screenshots and PNG assets.

## Recent task-group and progress features
- The Home dashboard renders one responsive progress card for every distinct project.
- Project progress is calculated from its tasks and updates after task creation, status changes, and deletion.
- Task group tiles are interactive and open a live group-specific task list.
- Users can create custom task groups from the Home dashboard; new groups are immediately available in the Add Task form.

## Features
- Context-aware bottom action button: creates tasks on Home/Tasks and notes on Notes

- Shared PNG-based back button on Tasks, Notes and Profile with previous-tab navigation.

- Onboarding welcome screen with supplied artwork, pastel gradients and arrow asset
- Lexend Deca typography applied through the global Material theme
- Home dashboard with profile avatar, daily progress, project cards and task groups
- Top-right dashboard more button opens a live Project Details sheet with project summaries, task lists, progress, task statuses and upcoming deadlines
- Interactive date calendar with previous/next month controls, a Today shortcut, date indicators, and task-by-date filtering
- All / To do / In Progress / Completed filters with animated selection and list transitions
- Task status cycling: To-do → In Progress → Done → To-do, with live dashboard/group progress and animated progress indicators
- Add-task in-tree panel with explicit Cancel/Close actions, selectable due date and due time, and task-group assignment
- New tasks appear immediately in the Home dashboard and on their selected deadline date
- Delete tasks from Home or the Tasks list with a confirmation prompt
- Task-group counts and completion progress recalculate when tasks are created, completed or deleted
- Initial demo list contains three sample tasks
- Animated bottom navigation for Home, Tasks, Notes and Profile, with 280 ms page transitions and preserved tab state
- Profile page with the supplied avatar, editable display name, activity totals and notification preference
- In-app reminders 15 minutes before task deadlines and again when tasks become overdue; notification inbox with unread badge, mark-read, dismiss and clear actions
- Notes tab with an in-tree note composer and delete controls
- Responsive layouts built with Flutter widgets

## Requirements

- Flutter SDK 3.47+ (Dart 3.13+)
- Android Studio / Xcode or a configured Flutter device

## Run locally

```bash
flutter pub get
flutter run
```

Run in Chrome:

```bash
flutter run -d chrome
```

## Quality checks

```bash
flutter analyze
flutter test
```

## Build Android APK

```bash
flutter build apk --release
```

APK output: `build/app/outputs/flutter-apk/app-release.apk`

## Build iOS

```bash
flutter build ios --release
```

An iOS build requires macOS and Xcode signing configuration.

## Project structure

```text
lib/
  core/theme/       Shared app colors and global theme
  data/             Demo seed data
  models/           Immutable task, task-group, notification and note models
  repositories/     Storage contract and in-memory data adapter
  providers/         ChangeNotifier state management for tasks, profile, reminders and notes
  screens/           App shell and individual screens
  widgets/           Reusable presentation components
assets/images/       Supplied onboarding and profile PNG/WebP assets
test/providers/      Unit tests for task, profile, reminder and note state
test/widgets/        Widget tests for Add Task, Add Group and Notes lifecycle/validation
docs/                Architecture and Git workflow notes
```

See [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) for separation of concerns and state flow, [docs/UX_PERFORMANCE.md](docs/UX_PERFORMANCE.md) for the assessment UX criterion, and [docs/GIT_WORKFLOW.md](docs/GIT_WORKFLOW.md) for a clean Git workflow.

## State and storage note

The app uses Provider and ChangeNotifier to separate UI from application state. Task, profile, notification and note changes are held in memory during the current app session only; persistence, authentication and remote APIs are not configured in this assessment build.

## Typography and assets

Lexend Deca is applied globally using `google_fonts`. The first launch needs internet access to fetch the font. All supplied PNG/WebP assets are bundled under `assets/images/` and declared in `pubspec.yaml`.


## SDK and UI package compatibility

This version targets Flutter 3.47+ and Dart 3.13+. It uses Flutter's standalone
`material_ui` package and `google_fonts` 9.x so the Material widgets and Lexend
Deca text theme use the same Material UI types. The code uses `Color.withValues`
for alpha adjustments and `Switch.activeThumbColor` for current APIs.

After upgrading Flutter, run:

```bash
flutter clean
flutter pub get
flutter analyze
flutter test
```

## User experience and performance
- Bottom navigation uses a short eased fade/slide transition around an IndexedStack; tab pages stay mounted and preserve their state.
- The calendar shows a seven-day strip centered on the selected date, supports previous/next month navigation, and has a Today shortcut.
- Tasks store a complete deadline DateTime. The add-task panel lets users select a due date and due time; tasks appear on that date in the calendar and at the top of the Home task list.
- Status filters and date changes animate the task-list transition. Calendar tiles, filter chips, navigation selection, task status labels, progress rings, and progress bars use short implicit/tween animations.
- Dashboard and project progress values are derived from task state, so they animate to their updated values when a task status changes.
- Task lists use `ListView.builder`; provider selectors limit screen rebuilds to the values each screen displays; progress indicators are isolated with `RepaintBoundary`.
- The floating add button is available on Home and Tasks, where task creation is contextually relevant.

## UX tests
`test/providers/task_provider_test.dart` covers selected-date filtering, month navigation including end-of-month clamping, adding tasks to the selected date, task status transitions, and live progress calculations.


## Add Group focus lifecycle
The Add Group form is an in-tree overlay retained with `Offstage` while hidden.
It does not push a dialog route or request autofocus. It keeps the text field
mounted while hidden and clears active focus before create/cancel operations. See
`docs/ADD_TASK_GROUP_FOCUS_FIX.md`.

Run the targeted regression tests with:
```bash
flutter test test/widgets/add_task_group_panel_test.dart
```

## Add-task focus and cancellation lifecycle

The Add Task form is rendered as an in-tree panel retained with `Offstage` by
`AppShell`. It does not push or pop a modal route when creating or cancelling
a task. The Cancel button, backdrop, and system-back action all dismiss the
panel without changing task state; successful creation updates Provider state
with the form still mounted. See
`docs/ADD_TASK_FOCUS_LIFECYCLE_FIX.md` and
`test/widgets/add_task_sheet_test.dart`.

## Reminders, notifications and notes
- The app checks active task deadlines every 30 seconds while it is open.
- A due-soon reminder is generated within 15 minutes of a task deadline; an overdue reminder is generated after the deadline passes.
- Reminder entries are shown in the in-app notification centre, opened with the bell icon. Unread notifications are indicated by a badge; items can be marked read, dismissed, or cleared.
- The Notes tab supports creating and deleting notes.
- Task reminders, notification history and notes are currently held in memory. They reset when the app process is restarted.
- Reminders currently appear only while the app is running in the foreground. Operating-system notifications while the app is closed/backgrounded require a local-notifications integration and platform permission setup, which is not part of this build.


## Home dashboard

The Home screen focuses on the daily completion summary, dynamic project progress cards, and clickable task groups. The full task list is kept in the Tasks tab rather than repeated on Home. The summary card's three-dot control has an in-bounds touch target and opens Project Details.


## Shared bottom action button

The bottom + button is context-aware: it opens task creation on Home and Tasks, and opens the note composer on Notes. The separate top Add note button has been removed.
