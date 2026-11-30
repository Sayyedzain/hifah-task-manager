import '../models/task_group.dart';
import '../models/task_item.dart';

/// Data boundary for task storage. A Firebase/API implementation can replace
/// the in-memory implementation without coupling screens to a backend.
abstract interface class TaskRepository {
  List<TaskItem> loadTasks();
  List<TaskGroup> loadGroups();
}
