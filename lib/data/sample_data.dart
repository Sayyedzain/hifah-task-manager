import '../models/task_group.dart';
import '../models/task_item.dart';

abstract final class SampleData {
  /// Three initial tasks are anchored to today's date so the dashboard and
  /// calendar have useful sample content immediately after installation.
  static List<TaskItem> get tasks {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    return [
      TaskItem(
        id: 'task-1',
        project: 'Grocery shopping app design',
        title: 'Market Research',
        group: 'Office Project',
        dueAt: today.add(const Duration(hours: 10)),
        status: TaskStatus.done,
      ),
      TaskItem(
        id: 'task-2',
        project: 'Grocery shopping app design',
        title: 'Competitive Analysis',
        group: 'Office Project',
        dueAt: today.add(const Duration(hours: 12)),
        status: TaskStatus.inProgress,
      ),
      TaskItem(
        id: 'task-3',
        project: 'Uber Eats redesign challange',
        title: 'Create Low-fidelity Wireframe',
        group: 'Personal Project',
        dueAt: today.add(const Duration(hours: 19)),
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
