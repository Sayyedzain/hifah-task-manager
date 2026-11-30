# Add Task Group Focus Lifecycle Fix

## Symptom

The Add Group flow reported a Flutter assertion while building
`_FocusInheritedScope` (`_dependents.isEmpty`). A subsequent scheduler error
could also report that Flutter tried to build a dirty widget in the wrong
build scope.

## Why the implementation changed

The previous implementation opened a separate dialog route containing a text
field. Even after moving its controller into a stateful dialog and delaying the
Provider update until route completion, the focus-scope assertion persisted in
the user's runtime. The failure was tied to opening/closing the Add Group UI,
so the route-based form has been removed rather than applying more delays to
route teardown.

## Current implementation

The Add Group form is an in-tree overlay owned by `HomeScreen`:

- It is retained inside `Offstage` while closed, instead of pushing/popping a
  Navigator route.
- `AddTaskGroupPanel` owns one `TextEditingController`; the text field's own
  focus state remains in the retained subtree for the lifetime of the Home tab.
- The field does not request autofocus. It receives focus only after the user
  taps it.
- Focus is cleared before create/cancel callbacks run.
- The Provider update occurs in the button event, not during build or route
  teardown.
- Empty names and duplicate names remain validated in the panel.

This design avoids destroying and recreating the dialog's FocusScope during
repeated Add Group interactions.

## Regression tests

Run the focused test first, then the full suite:

```bash
flutter test test/widgets/add_task_group_panel_test.dart
flutter test
flutter analyze
```

The widget tests cover successful creation, cancellation after editing the
field, empty-name validation, and duplicate-name validation.
