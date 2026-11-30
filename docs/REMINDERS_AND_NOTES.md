# Reminders, Notification Centre and Notes

## Task reminders
`NotificationProvider.checkTaskDeadlines` examines active tasks using the device's local time. A task receives one **due soon** reminder when it enters the 15-minute window before its deadline, and one **overdue** reminder after the deadline passes. Completed tasks are ignored.

`AppShell` checks deadlines when the user enters the app, immediately after a task is created, and every 30 seconds while the app is open. A compact in-app reminder popup appears for newly generated reminders. The notification inbox keeps the reminder for later review.

## Notification centre
The bell button in the Home and Today's Tasks headers shows the unread count. The in-app notification centre supports marking one notification read by tapping it, marking all notifications read, dismissing an individual entry, and clearing the inbox.

## Notes
`NotesProvider` owns an in-memory note collection. The Notes tab provides an in-tree composer for creating notes and a delete control on each note card. The composer stays mounted while hidden to avoid unnecessary focus-scope teardown.

## Current limitations
- Notes and notification history are in-memory and reset when the app process restarts.
- Reminders are checked while the app is running. They are shown as in-app popups and inbox entries.
- Android/iOS system notifications while the app is backgrounded or terminated are not yet configured. That requires a local-notifications plugin, platform permissions, and scheduled-notification setup.
