import 'package:flutter_test/flutter_test.dart';
import 'package:hifah_task_manager/models/task_item.dart';
import 'package:hifah_task_manager/providers/notification_provider.dart';

void main() {
  group('NotificationProvider', () {
    late NotificationProvider provider;
    late DateTime now;

    setUp(() {
      provider = NotificationProvider();
      now = DateTime(2026, 11, 29, 12);
    });

    test('creates one due-soon reminder inside the 15-minute window', () {
      final task = TaskItem(
        id: 'test-task',
        title: 'Submit report',
        project: 'Office',
        group: 'Office Project',
        dueAt: now.add(const Duration(minutes: 10)),
      );

      final firstCheck = provider.checkTaskDeadlines([task], now: now);
      final secondCheck = provider.checkTaskDeadlines([task], now: now);

      expect(firstCheck, hasLength(1));
      expect(firstCheck.single.title, 'Task due soon');
      expect(secondCheck, isEmpty);
      expect(provider.notifications, hasLength(1));
      expect(provider.unreadCount, 1);
    });

    test('creates a one-time overdue reminder after the deadline', () {
      final task = TaskItem(
        id: 'late-task',
        title: 'Review design',
        project: 'Design',
        group: 'Personal Project',
        dueAt: now.subtract(const Duration(minutes: 2)),
      );

      expect(provider.checkTaskDeadlines([task], now: now), hasLength(1));
      expect(provider.checkTaskDeadlines([task], now: now), isEmpty);
      expect(provider.notifications.single.title, 'Task overdue');
    });

    test('does not create reminders for completed tasks', () {
      final task = TaskItem(
        id: 'done-task',
        title: 'Finished task',
        project: 'Office',
        group: 'Office Project',
        dueAt: now.subtract(const Duration(minutes: 1)),
        status: TaskStatus.done,
      );

      expect(provider.checkTaskDeadlines([task], now: now), isEmpty);
      expect(provider.notifications, isEmpty);
    });

    test('supports read and dismiss actions', () {
      final task = TaskItem(
        id: 'read-task',
        title: 'Read task',
        project: 'Office',
        group: 'Office Project',
        dueAt: now.add(const Duration(minutes: 2)),
      );
      provider.checkTaskDeadlines([task], now: now);
      final id = provider.notifications.single.id;

      provider.markRead(id);
      expect(provider.unreadCount, 0);

      provider.remove(id);
      expect(provider.notifications, isEmpty);
    });
  });
}
