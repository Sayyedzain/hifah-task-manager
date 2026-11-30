import 'package:flutter/foundation.dart';

import '../models/app_notification.dart';
import '../models/task_item.dart';

/// Owns in-app notifications and checks task deadlines while the app is open.
///
/// Due-soon reminders are generated once when a task enters the 15-minute
/// reminder window. An overdue notification is generated once after its
/// deadline passes. The notification inbox remains available for review.
class NotificationProvider extends ChangeNotifier {
  final List<AppNotification> _notifications = [];
  final Set<String> _issuedReminderKeys = <String>{};
  int _nextId = 1;

  List<AppNotification> get notifications => List.unmodifiable(_notifications);
  int get unreadCount => _notifications.where((item) => !item.isRead).length;
  bool get hasUnread => unreadCount > 0;

  List<AppNotification> checkTaskDeadlines(
    Iterable<TaskItem> tasks, {
    DateTime? now,
    Duration reminderWindow = const Duration(minutes: 15),
  }) {
    final currentTime = now ?? DateTime.now();
    final added = <AppNotification>[];

    for (final task in tasks) {
      if (task.status == TaskStatus.done) continue;

      final remaining = task.dueAt.difference(currentTime);
      if (remaining <= Duration.zero) {
        final notification = _addTaskReminder(
          task,
          AppNotificationType.overdue,
          title: 'Task overdue',
          message: '“${task.title}” in ${task.project} was due at ${task.time}. Review its status.',
          now: currentTime,
        );
        if (notification != null) added.add(notification);
      } else if (remaining <= reminderWindow) {
        final minutes = (remaining.inSeconds / 60).ceil();
        final label = remaining < const Duration(minutes: 1)
            ? 'less than a minute'
            : '$minutes minutes';
        final notification = _addTaskReminder(
          task,
          AppNotificationType.dueSoon,
          title: 'Task due soon',
          message: '“${task.title}” in ${task.project} is due in $label (${task.time}).',
          now: currentTime,
        );
        if (notification != null) added.add(notification);
      }
    }

    if (added.isNotEmpty) notifyListeners();
    return List.unmodifiable(added);
  }

  AppNotification? _addTaskReminder(
    TaskItem task,
    AppNotificationType type, {
    required String title,
    required String message,
    required DateTime now,
  }) {
    final key = '${task.id}:${type.name}';
    if (!_issuedReminderKeys.add(key)) return null;

    final notification = AppNotification(
      id: 'notification-${_nextId++}',
      title: title,
      message: message,
      createdAt: now,
      type: type,
      taskId: task.id,
    );
    _notifications.insert(0, notification);
    return notification;
  }

  void markRead(String notificationId) {
    final index = _notifications.indexWhere((item) => item.id == notificationId);
    if (index == -1 || _notifications[index].isRead) return;
    _notifications[index] = _notifications[index].copyWith(isRead: true);
    notifyListeners();
  }

  void markAllRead() {
    var changed = false;
    for (var index = 0; index < _notifications.length; index++) {
      if (!_notifications[index].isRead) {
        _notifications[index] = _notifications[index].copyWith(isRead: true);
        changed = true;
      }
    }
    if (changed) notifyListeners();
  }

  void remove(String notificationId) {
    final before = _notifications.length;
    _notifications.removeWhere((item) => item.id == notificationId);
    if (_notifications.length != before) notifyListeners();
  }

  void clearAll() {
    if (_notifications.isEmpty) return;
    _notifications.clear();
    notifyListeners();
  }
}
