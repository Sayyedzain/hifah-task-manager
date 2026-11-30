/// Typed filter options used by the task list.
enum TaskFilter {
  all('All'),
  todo('To do'),
  inProgress('In Progress'),
  completed('Completed');

  const TaskFilter(this.label);
  final String label;
}
