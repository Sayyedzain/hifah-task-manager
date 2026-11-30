enum TaskGroupType { office, personal, study, daily, custom }

/// Domain data for a task group; presentation colors/icons live in widgets.
class TaskGroup {
  const TaskGroup({
    required this.title,
    required this.count,
    required this.progress,
    required this.type,
  });

  final String title;
  final int count;
  final double progress;
  final TaskGroupType type;

  TaskGroup copyWith({int? count, double? progress}) => TaskGroup(
        title: title,
        count: count ?? this.count,
        progress: progress ?? this.progress,
        type: type,
      );
}
