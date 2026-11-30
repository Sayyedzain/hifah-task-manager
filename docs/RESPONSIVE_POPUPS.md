# Responsive popups and tablet layouts

Popup surfaces now adapt at a 600 logical-pixel breakpoint.

## Phone layouts

- Add Task and Add Task Group remain bottom-aligned compact panels.
- The Notes composer remains bottom-aligned so it works naturally with the phone keyboard.
- Notifications remain a top-aligned panel.
- Project and Task Group details remain draggable bottom sheets.

## Tablet layouts

- Add Task and Add Task Group are centered cards with bounded widths and scrollable content.
- The Notes composer becomes a centered card and moves above the on-screen keyboard.
- Notifications are centered and constrained to a comfortable reading width.
- Project Details and Task Group Details open as centered dialogs rather than full-width bottom sheets.
- Reminder popups are centered and limited to a maximum width.
- Profile and delete confirmation dialogs use the standard constrained dialog layout.

## Layout limits

- Tablet breakpoint: 600 logical pixels.
- Standard form/notification popup max width: 560 logical pixels.
- Project details max width: 780 logical pixels.
- Task group details max width: 680 logical pixels.
- Popup bodies use scroll views or bounded lists to avoid clipping on short tablet windows and landscape orientation.

## Manual QA

Test the following viewports in Chrome DevTools or an emulator:

- Phone portrait: 390 × 844.
- Small phone landscape: 844 × 390.
- Tablet portrait: 768 × 1024.
- Tablet landscape: 1024 × 768.

For every viewport, open Add Task, Add Task Group, Notes composer, Notifications, Project Details, and Task Group Details. Check that each popup stays within the safe area, remains readable, scrolls when its content is taller than the available height, and can be dismissed without tapping outside the visible screen.
