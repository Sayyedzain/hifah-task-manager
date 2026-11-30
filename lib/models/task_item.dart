enum TaskStatus { todo, inProgress, done }

/// Immutable task entity. The deadline is the single source of truth for both
/// calendar placement and the displayed due time.
class TaskItem {
  const TaskItem({
    required this.id,
    required this.project,
    required this.title,
    required this.group,
    required this.dueAt,
    this.status = TaskStatus.todo,
  });

  final String id;
  final String project;
  final String title;
  final String group;
  final DateTime dueAt;
  final TaskStatus status;

  /// Date-only value used by the calendar and date filters.
  DateTime get scheduledDate => DateTime(dueAt.year, dueAt.month, dueAt.day);

  /// Localized 12-hour due time for the task card.
  String get time {
    final hour = dueAt.hour % 12 == 0 ? 12 : dueAt.hour % 12;
    final minute = dueAt.minute.toString().padLeft(2, '0');
    final period = dueAt.hour < 12 ? 'AM' : 'PM';
    return '$hour:$minute $period';
  }

  TaskItem copyWith({TaskStatus? status, DateTime? dueAt}) => TaskItem(
        id: id,
        project: project,
        title: title,
        group: group,
        dueAt: dueAt ?? this.dueAt,
        status: status ?? this.status,
      );
}
