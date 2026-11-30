import '../data/sample_data.dart';
import '../models/task_group.dart';
import '../models/task_item.dart';
import 'task_repository.dart';

class InMemoryTaskRepository implements TaskRepository {
  @override
  List<TaskItem> loadTasks() => List.unmodifiable(SampleData.tasks);

  @override
  List<TaskGroup> loadGroups() => List.unmodifiable(SampleData.groups);
}
