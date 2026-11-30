/// Aggregated progress for every distinct project represented by tasks.
class ProjectProgressSummary {
  const ProjectProgressSummary({
    required this.project,
    required this.group,
    required this.taskCount,
    required this.completedCount,
    required this.inProgressCount,
  });

  final String project;
  final String group;
  final int taskCount;
  final int completedCount;
  final int inProgressCount;

  int get todoCount => taskCount - completedCount - inProgressCount;

  double get progress => taskCount == 0 ? 0 : completedCount / taskCount;
}
