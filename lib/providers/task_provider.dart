import 'package:flutter/foundation.dart';
import '../models/task_filter.dart';
import '../models/task_group.dart';
import '../models/task_item.dart';
import '../models/project_progress_summary.dart';
import '../repositories/in_memory_task_repository.dart';
import '../repositories/task_repository.dart';

/// Owns task data, calendar selection and task interactions.
/// Views observe only the state they need through Provider selectors.
class TaskProvider extends ChangeNotifier {
  TaskProvider({TaskRepository? repository})
      : _repository = repository ?? InMemoryTaskRepository() {
    _tasks.addAll(_repository.loadTasks());
    _groups.addAll(_repository.loadGroups());
    _rebuildGroupSnapshot();
  }

  final TaskRepository _repository;
  final List<TaskItem> _tasks = [];
  final List<TaskGroup> _groups = [];
  late List<TaskGroup> _groupSnapshot;
  TaskFilter _filter = TaskFilter.all;
  DateTime _selectedDate = _dateOnly(DateTime.now());
  int _nextId = 4;

  static DateTime _dateOnly(DateTime value) => DateTime(value.year, value.month, value.day);

  List<TaskItem> get tasks => List.unmodifiable(_tasks);
  List<TaskGroup> get groups => _groupSnapshot;
  TaskFilter get filter => _filter;
  DateTime get selectedDate => _selectedDate;
  int get totalCount => _tasks.length;
  int get completedCount => _tasks.where((task) => task.status == TaskStatus.done).length;
  int get activeCount => _tasks.length - completedCount;

  /// Tasks matching both the selected calendar date and active status filter.
  List<TaskItem> get filteredTasks {
    return List.unmodifiable(_tasks.where((task) {
      if (!_isSameDate(task.scheduledDate, _selectedDate)) return false;
      switch (_filter) {
        case TaskFilter.todo:
          return task.status == TaskStatus.todo;
        case TaskFilter.inProgress:
          return task.status == TaskStatus.inProgress;
        case TaskFilter.completed:
          return task.status == TaskStatus.done;
        case TaskFilter.all:
          return true;
      }
    }));
  }

  int get selectedDateTaskCount => taskCountForDate(_selectedDate);

  /// Newest tasks appear first on the Home dashboard.
  List<TaskItem> get homeTasks => List.unmodifiable(_tasks.reversed);

  /// All tasks belonging to the requested group, newest first.
  List<TaskItem> tasksForGroup(String groupName) => List.unmodifiable(
        _tasks.where((task) => task.group == groupName).toList().reversed,
      );

  /// A live summary for each distinct project. The Home dashboard renders
  /// one progress card per project instead of relying on a fixed pair.
  List<ProjectProgressSummary> get projectProgressSummaries {
    final grouped = <String, List<TaskItem>>{};
    for (final task in _tasks) {
      grouped.putIfAbsent(task.project, () => <TaskItem>[]).add(task);
    }

    final summaries = grouped.entries.map((entry) {
      final projectTasks = entry.value;
      final completed = projectTasks.where((task) => task.status == TaskStatus.done).length;
      final inProgress = projectTasks.where((task) => task.status == TaskStatus.inProgress).length;
      return ProjectProgressSummary(
        project: entry.key,
        group: projectTasks.first.group,
        taskCount: projectTasks.length,
        completedCount: completed,
        inProgressCount: inProgress,
      );
    }).toList(growable: false);

    return List.unmodifiable(summaries);
  }

  int taskCountForDate(DateTime date) =>
      _tasks.where((task) => _isSameDate(task.scheduledDate, date)).length;

  bool hasTasksOnDate(DateTime date) => taskCountForDate(date) > 0;

  double progressForDate(DateTime date) {
    final matching = _tasks.where((task) => _isSameDate(task.scheduledDate, date)).toList(growable: false);
    if (matching.isEmpty) return 0;
    final done = matching.where((task) => task.status == TaskStatus.done).length;
    return done / matching.length;
  }

  double progressForGroup(String groupName) {
    final matching = _tasks.where((task) => task.group == groupName).toList(growable: false);
    if (matching.isEmpty) return 0;
    final done = matching.where((task) => task.status == TaskStatus.done).length;
    return done / matching.length;
  }

  /// Most recently created project label belonging to a group, used by the
  /// Home progress cards so newly added projects are reflected immediately.
  String projectLabelForGroup(String groupName) {
    for (final task in _tasks.reversed) {
      if (task.group == groupName) return task.project;
    }
    return 'No tasks yet';
  }

  void selectDate(DateTime value) {
    final next = _dateOnly(value);
    if (_isSameDate(_selectedDate, next)) return;
    _selectedDate = next;
    notifyListeners();
  }

  /// Moves the calendar by whole months while keeping the selected day where
  /// possible (e.g. Jan 31 → Feb 28/29 rather than overflowing into March).
  void moveSelectedMonth(int offset) {
    if (offset == 0) return;
    final targetMonth = DateTime(_selectedDate.year, _selectedDate.month + offset, 1);
    final lastDay = DateTime(targetMonth.year, targetMonth.month + 1, 0).day;
    final day = _selectedDate.day < lastDay ? _selectedDate.day : lastDay;
    selectDate(DateTime(targetMonth.year, targetMonth.month, day));
  }

  void setFilter(TaskFilter value) {
    if (_filter == value) return;
    _filter = value;
    notifyListeners();
  }

  /// Adds a user-created task group. Names are unique ignoring case.
  bool addGroup(String title) {
    final cleanTitle = title.trim();
    if (cleanTitle.isEmpty ||
        _groups.any((group) => group.title.toLowerCase() == cleanTitle.toLowerCase())) {
      return false;
    }

    _groups.add(TaskGroup(
      title: cleanTitle,
      count: 0,
      progress: 0,
      type: TaskGroupType.custom,
    ));
    _rebuildGroupSnapshot();
    notifyListeners();
    return true;
  }

  void addTask({
    required String title,
    required String project,
    required String group,
    required DateTime dueAt,
  }) {
    final cleanTitle = title.trim();
    if (cleanTitle.isEmpty) return;
    _tasks.add(TaskItem(
      id: 'task-${_nextId++}',
      project: project.trim().isEmpty ? group : project.trim(),
      title: cleanTitle,
      group: group,
      dueAt: dueAt,
    ));
    _rebuildGroupSnapshot();
    _selectedDate = _dateOnly(dueAt);
    _filter = TaskFilter.all;
    notifyListeners();
  }

  bool deleteTask(String taskId) {
    final existingCount = _tasks.length;
    _tasks.removeWhere((task) => task.id == taskId);
    if (_tasks.length == existingCount) return false;
    _rebuildGroupSnapshot();
    notifyListeners();
    return true;
  }

  void cycleStatus(String taskId) {
    final index = _tasks.indexWhere((task) => task.id == taskId);
    if (index == -1) return;
    final current = _tasks[index].status;
    final next = switch (current) {
      TaskStatus.todo => TaskStatus.inProgress,
      TaskStatus.inProgress => TaskStatus.done,
      TaskStatus.done => TaskStatus.todo,
    };
    _tasks[index] = _tasks[index].copyWith(status: next);
    _rebuildGroupSnapshot();
    notifyListeners();
  }

  void _rebuildGroupSnapshot() {
    _groupSnapshot = List.unmodifiable(_groups.map((group) {
      final matching = _tasks.where((task) => task.group == group.title).toList(growable: false);
      if (matching.isEmpty) return group.copyWith(count: 0, progress: 0);
      final done = matching.where((task) => task.status == TaskStatus.done).length;
      return group.copyWith(count: matching.length, progress: done / matching.length);
    }));
  }

  bool _isSameDate(DateTime first, DateTime second) =>
      first.year == second.year && first.month == second.month && first.day == second.day;
}
