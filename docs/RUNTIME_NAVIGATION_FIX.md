# Runtime navigation lifecycle fix

## Symptom

The debug console reported both:

- `InheritedElement.debugDeactivated`: `_dependents.isEmpty` assertion
- `Tried to build dirty widget in the wrong build scope`

The second message indicates that an active element remained scheduled for rebuild after its owning build scope changed. The previous app shell used a `PageView`, a `PageController`, and an additional `AutomaticKeepAliveClientMixin` wrapper around each page. That combination was redundant because the app's tabs are not swipeable and tab state must remain mounted.

## Change

The app shell now uses `IndexedStack` for the four tab screens. This:

- keeps all tab screens mounted and preserves their state/scroll positions;
- removes the separate PageView/sliver build scope and page-controller animation lifecycle;
- removes the redundant custom keep-alive wrapper;
- changes tabs by updating the selected index only;
- guards tab changes against invalid indexes and callbacks after disposal.

The bottom navigation's icon and selection animations remain in place. Project and task-group detail sheets continue to be presented above the app shell; Add Group is an in-tree panel.

## Verification

Run on the target Flutter installation:

```bash
flutter clean
flutter pub get
flutter analyze
flutter test
flutter run -d chrome
```

Manual lifecycle checks:

1. Switch repeatedly between Home, Tasks, Notes and Profile.
2. Scroll Home and Tasks, switch tabs, and confirm scroll positions remain.
3. Open and dismiss Project Details and Task Group sheets.
4. Create a task, delete a task, and change a task status.
5. Repeat tab switching while each sheet is opened and dismissed.

This refactor addresses a likely source of stale page elements, but the original first-exception stack trace is still needed if the assertion persists. The assertion can also be a secondary symptom of an earlier widget exception.

## Add-task-group focus lifecycle fix

The Add Group form now lives in the Home screen's widget tree and is retained
inside `Offstage` while closed. It no longer pushes or pops a dialog route; the
form retains its text-field focus subtree, clears focus before create/cancel, and applies
Provider updates directly from the user event. See
`docs/ADD_TASK_GROUP_FOCUS_FIX.md` and
`test/widgets/add_task_group_panel_test.dart`.
