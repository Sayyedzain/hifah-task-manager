# User Experience & Speed

This document maps the implemented UX behavior to the Hifah Technologies assessment focus: smooth navigation, working calendar/tabs, progress animations, and responsive performance.

## Navigation and tabs

- Home, Tasks, Notes, and Profile are separate destinations in the root `AppShell`.
- The bottom navigation highlights the selected destination with a short scale/color animation.
- Selecting a tab animates the `PageView` to the destination over 280 ms with an ease-out curve.
- Each page is wrapped in `_KeepAlivePage`, preserving its widget state and scroll position after the first visit.
- The PageView uses `NeverScrollableScrollPhysics`, keeping tab changes explicit and consistent through the bottom navigation.
- The floating add-task action is available on Home and Tasks only. The Home summary card also opens the Tasks destination.

## Calendar and task tabs

- The selected calendar value is a date-only `DateTime` owned by `TaskProvider`.
- The seven-day strip is centered on the current selection. Date tiles show the month abbreviation, date, weekday, and a dot when tasks are scheduled on that date.
- Previous/next month controls move the selected date by one month. The selected day is clamped to the target month's final day when needed.
- The Today shortcut returns to the device's current local date.
- Selecting a calendar date filters the task list to tasks assigned to that date. The initial sample data contains three tasks scheduled for today; newly created tasks add their own deadline dates to the calendar.
- The All, To do, In Progress, and Completed filters are state-driven. Empty dates/filters show an informative empty state.
- The add-task form includes separate deadline date and time pickers, and a group selector. Creating a task sets the selected calendar date to its deadline date so it is visible immediately in the Tasks tab. The Home dashboard stays focused on daily progress, project progress, and task groups; the complete task list is accessed from the Tasks tab.

## Progress and motion

- `ProgressRing` animates its value and percentage label using a 650 ms ease-out tween.
- Project progress bars animate over 700 ms.
- Home daily progress and project/group progress are calculated from task status and current task totals; they are not fixed visual percentages. Group counts and progress recalculate when tasks are created, completed, or deleted. The Home project cards also display the latest project name for each group.
- Task title completion styling and status chips animate when a task moves through To-do → In Progress → Done.
- Date selection, filter chips, empty/list transitions, and selected navigation icons use short animations (approximately 180–280 ms) to keep interactions responsive.

## Performance choices

- Task results use `ListView.builder` so long task lists are built lazily.
- Screens use Provider `context.select` for the state slices they display, rather than watching the entire task/profile provider.
- Group progress snapshots are refreshed only after task mutations, so changing the calendar date or filter does not force unrelated group widgets to update.
- Progress indicators use `RepaintBoundary` to isolate custom progress rendering from nearby UI updates.
- The app avoids adding animation controllers or timers for these effects; built-in implicit/tween animations manage their lifecycle.

## Manual QA checklist

1. Tap Home, Tasks, Notes, and Profile repeatedly; verify the active icon follows the selected page and transitions remain smooth.
2. Scroll Home, visit another tab, return to Home, and verify the scroll position is retained.
3. In Tasks, tap a day with a dot and verify only that date's tasks appear. Select a date without a dot to confirm the empty state, then create a task with a deadline on that date.
4. Use previous/next month and Today; check month/year changes and confirm month-end dates do not overflow.
5. Select each status filter and verify results and empty states.
6. Cycle a task's status and verify its chip/title animate and Home progress rings/bars update.
7. Add a task with a chosen deadline date and time; verify it appears at the top of Home and on the selected deadline date in Tasks.
8. Delete a task from Home and from Tasks; confirm it disappears and group counts/progress update.
9. Complete a task and verify daily, project, and group progress bars recalculate.
10. Repeat on a narrow phone, a larger phone, and a tablet/emulator viewport to check for clipping or horizontal overflow.

No frame-rate or benchmark figure is claimed here. Run these checks on target devices and use Flutter DevTools' Performance view if measured frame timings are required for the submission.

## Responsive bottom navigation when the FAB is hidden

The bottom navigation receives `showFab` from `AppShell`, using the same
condition as the floating action button. While the FAB is visible, the bar
reserves a centered notch slot. On Notes and Profile, the notch is removed and
all four navigation destinations expand into equal-width slots, so there is no
empty center gap. The bar cross-fades between the two layouts over 220 ms.

Manual check: switch from Home/Tasks to Notes or Profile and confirm the four
navigation items spread evenly across the bar; return to Home/Tasks and confirm
the centered FAB notch and spacing return.



## Project details interaction
- The dashboard's three-dot action is positioned at the upper-right of the daily summary card.
- The complete 40×40-pixel menu hit target stays inside the summary card's Stack bounds so taps are not lost to overflowing layout.
- Tapping it opens a draggable Project Details sheet.
- The sheet groups tasks by project name and displays the group, total task count, completed/in-progress counts, calculated completion progress, next pending deadline, and each task's due date/time and status.
- The sheet observes `TaskProvider`, so task creation, status changes and deletions are reflected while it is open.


## Dynamic project progress and task groups
- The Home progress carousel is generated from live project summaries, so it displays every project that has tasks instead of a fixed Office/Personal pair.
- Each project card displays completed-task count, total tasks, and animated completion progress.
- Project summaries are recalculated from task state when tasks are added, deleted, or have their status changed.
- Task group tiles are tappable and open a draggable detail sheet showing the selected group's task list and completion progress.
- The Home Task Groups heading includes an Add group action. Custom groups are validated for unique names and become selectable in the Add Task form.
