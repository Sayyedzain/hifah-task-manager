import '../models/task_group.dart';
import '../models/task_item.dart';

abstract final class SampleData {
  /// Three initial tasks receive near-future deadlines so the dashboard has
  /// useful sample content without triggering overdue reminders at startup.
  static List<TaskItem> get tasks {
    // Keep demo deadlines relative to launch time. Fixed clock times (such as
    // 10:00 AM) become overdue whenever the app is first opened later in the
    // day, which can unexpectedly display reminder popups during onboarding
    // and make the initial experience noisy.
    final now = DateTime.now();
    final endOfToday = DateTime(now.year, now.month, now.day, 23, 59, 59);

    // Keep every demo task on today's calendar date. A simple now + 2/4/6
    // hours can cross midnight and make the seeded tasks disappear from the
    // initial Today view (and make date-based provider tests time-dependent).
    DateTime deadlineAfter(Duration offset) {
      final candidate = now.add(offset);
      return candidate.isBefore(endOfToday) ? candidate : endOfToday;
    }

    return [
      TaskItem(
        id: 'task-1',
        project: 'Grocery shopping app design',
        title: 'Market Research',
        group: 'Office Project',
        dueAt: deadlineAfter(const Duration(hours: 2)),
        status: TaskStatus.done,
      ),
      TaskItem(
        id: 'task-2',
        project: 'Grocery shopping app design',
        title: 'Competitive Analysis',
        group: 'Office Project',
        dueAt: deadlineAfter(const Duration(hours: 4)),
        status: TaskStatus.inProgress,
      ),
      TaskItem(
        id: 'task-3',
        project: 'Uber Eats redesign challange',
        title: 'Create Low-fidelity Wireframe',
        group: 'Personal Project',
        dueAt: deadlineAfter(const Duration(hours: 6)),
      ),
    ];
  }

  static const groups = <TaskGroup>[
    TaskGroup(title: 'Office Project', count: 0, progress: 0, type: TaskGroupType.office),
    TaskGroup(title: 'Personal Project', count: 0, progress: 0, type: TaskGroupType.personal),
    TaskGroup(title: 'Daily Study', count: 0, progress: 0, type: TaskGroupType.study),
    TaskGroup(title: 'Daily Task', count: 0, progress: 0, type: TaskGroupType.daily),
  ];
}
