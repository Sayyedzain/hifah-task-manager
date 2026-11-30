# Application Architecture

The project uses a lightweight feature-oriented layered structure. Widgets render state and send user actions to providers; providers own state transitions; models describe domain data; sample data is isolated from UI code.

## Data and state flow

```mermaid
flowchart TD
  Screens[Screen widgets] -->|watch/read| State[ChangeNotifier providers]
  State -->|load initial data| Contract[TaskRepository contract]
  Contract --> Adapter[InMemoryTaskRepository]
  Adapter --> Samples[SampleData]
  State --> Models[Immutable task models]
  Screens --> Components[Reusable widgets]
  Theme[AppTheme + AppColors] --> Screens
  Theme --> Components
```

## Folder responsibilities

```text
lib/
  core/
    theme/
      app_colors.dart       # Shared design palette
      app_theme.dart        # Global Material theme and Lexend Deca typography
  data/
    sample_data.dart        # Demo tasks and task groups
  models/
    task_item.dart          # Immutable task model and status enum
    task_filter.dart        # Typed task filter options
    task_group.dart         # Task-group display model
  repositories/
    task_repository.dart       # Storage contract
    in_memory_task_repository.dart # Current sample-data adapter
  providers/
    task_provider.dart      # Task list, filters, date selection and mutations
    profile_provider.dart   # Display name and notification preference
  screens/
    app_shell.dart          # App-level navigation and onboarding entry
    welcome_screen.dart     # Onboarding and supplied Figma artwork
    home_screen.dart        # Home dashboard composition
    today_tasks_screen.dart # Date selector, filters and task list
    notes_screen.dart       # Notes placeholder destination
    profile_screen.dart     # Profile and preferences
  widgets/
    app_background.dart
    app_bottom_navigation.dart
    add_task_panel.dart
    home_summary_card.dart
    profile_avatar.dart
    progress_ring.dart
    project_progress_card.dart
    section_heading.dart
    task_card.dart
    task_group_tile.dart
```

## State management

`provider` with `ChangeNotifier` is used for straightforward, testable application state:

- `TaskProvider` is the only owner of task data, selected date, typed task filter, and task status transitions. It receives a `TaskRepository`; the current `InMemoryTaskRepository` supplies the sample data.
- `ProfileProvider` owns profile name and notification preference.
- Screens use `context.select<T, R>()` for the smallest displayed state slices and dispatch changes with `context.read<T>()`; this prevents date/filter changes from refreshing unrelated dashboard/profile content.
- `TaskItem` is immutable. State changes replace an item with `copyWith`, rather than mutating an object shared by widgets.
- Providers expose unmodifiable task/group collections so presentation code cannot mutate app state directly.

## Reusable design system

`AppColors` centralizes the palette, `AppTheme` applies Lexend Deca globally, and common visual patterns are extracted into reusable widgets (progress rings, task cards, project cards, profile avatar, backgrounds, section headings and navigation). Domain models stay presentation-agnostic; group type-to-color/icon mapping is kept in the group tile widget.

## Data persistence boundary

This assessment version intentionally uses in-memory sample data. Replacing `InMemoryTaskRepository` with an implementation backed by SQLite, Firebase or an API can be done without rewriting the screen widgets or task-state API. Profile preferences and tasks reset when the app process is restarted.

## Tests

Provider tests cover task creation, filtering, status transitions, notification of listeners and profile updates. Run them with:

```bash
flutter test
```


## SDK baseline

This project targets Flutter 3.47+ / Dart 3.13+ and imports Material widgets from `package:material_ui/material_ui.dart`.

## UX and rendering decisions
- `AppShell` uses an `IndexedStack` with a controlled fade/slide transition to switch between Home, Tasks, Notes, and Profile while preserving each tab state.
- `TaskProvider` owns the selected `DateTime`, month movement, date-filtered task list, and derived progress calculations. Calendar UI does not contain task filtering logic.
- The selected date is stored as a date-only value; month movement clamps the day to the number of days in the target month.
- Progress widgets use tween-based rendering and repaint boundaries. Home progress derives from the real task statuses, not hard-coded percentages.
- The task list is lazy (`ListView.builder`) and its page selects only the displayed task list, selected date, and filter. The profile and dashboard also select specific primitive/derived values rather than watching the entire provider.


## Project summaries and task groups
`TaskProvider` derives `ProjectProgressSummary` instances from the current task collection. The Home screen renders a responsive horizontal list from those summaries, so newly created projects are included without adding fixed UI cards. `TaskGroup` supports predefined and custom groups; `TaskProvider.addGroup` validates unique names and publishes group changes. `TaskGroupTile` opens `TaskGroupTasksSheet`, which observes the provider and displays the selected group's current tasks.


## Task creation lifecycle
The Add Task form is an in-tree `AddTaskPanel` retained under `Offstage` by
`AppShell`, rather than a modal bottom-sheet route. Cancel only resets the
local draft and hides the panel; it does not mutate task state or pop a route.
Successful creation calls `TaskProvider.addTask` while the form remains mounted,
then hides the panel. This avoids disposing a focused route subtree during task
creation or cancellation. Widget coverage lives in
`test/widgets/add_task_sheet_test.dart`.


## Notes and reminders
`NotesProvider` owns the note collection and exposes add/delete operations to the Notes screen. `NotificationProvider` owns the in-app inbox and de-duplicates due-soon/overdue reminder events by task ID and reminder type. `AppShell` checks task deadlines on entry, after task creation, and every 30 seconds while the app is open. The Home and Tasks bell buttons display the unread count and open the shared notification centre.

These providers currently use in-memory state. They do not persist notes or notification history after the app process restarts. The deadline checker shows in-app reminders only; background/terminated-app OS notifications require a platform notification plugin and permissions.
