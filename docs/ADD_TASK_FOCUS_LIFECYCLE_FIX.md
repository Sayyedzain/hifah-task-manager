# Add Task Focus and Cancellation Lifecycle

## Problem

The Add Task form previously used `showModalBottomSheet`. Cancelling while a
text field held focus could pop the modal route while Flutter was processing
its focus-scope teardown. The cancellation widget test used `tester.pageBack()`
with a focused field, reproducing this route/focus lifecycle path.

## Change

- Replaced the modal bottom-sheet route with `AddTaskPanel`, rendered in the
  root `AppShell` widget tree.
- `AppShell` keeps the panel mounted and toggles its visibility with `Offstage`.
- Added an explicit Cancel button, Close button, backdrop dismissal, and system
  back handling through `PopScope`; none of these pops the task form route.
- The `isVisible` transition resets draft text and releases focus while the
  form's widget state and focus subtree remain mounted.
- Successful creation calls `TaskProvider.addTask` while the form remains
  mounted, then hides the panel.
- Controllers are owned and disposed by the persistent panel's `State`.
- Date/time picker callbacks check `mounted` before updating local state.

## Regression coverage

`test/widgets/add_task_sheet_test.dart` covers:

1. Creating a task in a custom group.
2. Cancelling with system back while the title field has focus, without
   changing task state.
3. Cancelling with the in-form Cancel button, without changing task state.
4. Empty-title validation without closing the panel.

## Local verification

Run:

```bash
flutter clean
flutter pub get
flutter test test/widgets/add_task_sheet_test.dart
flutter test
flutter analyze
```

## System-back widget test

The Add Task form is an in-tree panel rather than a pushed route. Do not use `WidgetTester.pageBack()` in its tests: that helper searches for a `CupertinoNavigationBarBackButton`, which the panel does not have. Simulate the platform back event with `tester.binding.handlePopRoute()` and assert that the enclosing `PopScope` handles it.
