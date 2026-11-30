import 'package:flutter_test/flutter_test.dart';
import 'package:hifah_task_manager/models/task_filter.dart';
import 'package:hifah_task_manager/models/task_item.dart';
import 'package:hifah_task_manager/providers/task_provider.dart';

DateTime dateOnly(DateTime value) => DateTime(value.year, value.month, value.day);

void main() {
  group('TaskProvider', () {
    test('starts with three sample tasks scheduled for today', () {
      final provider = TaskProvider();

      expect(provider.tasks, hasLength(3));
      expect(provider.groups, hasLength(4));
      expect(provider.groups.firstWhere((group) => group.title == 'Office Project').count, 2);
      expect(provider.groups.firstWhere((group) => group.title == 'Personal Project').count, 1);
      expect(provider.completedCount, 1);
      expect(provider.activeCount, 2);
      expect(provider.filteredTasks, hasLength(3));
      expect(provider.selectedDate, dateOnly(DateTime.now()));
      expect(provider.hasTasksOnDate(DateTime.now()), isTrue);
      expect(provider.hasTasksOnDate(DateTime.now().add(const Duration(days: 1))), isFalse);
      expect(provider.hasTasksOnDate(DateTime.now().add(const Duration(days: 7))), isFalse);
    });

    test('filters selected-day tasks by status', () {
      final provider = TaskProvider();

      provider.setFilter(TaskFilter.inProgress);
      expect(provider.filteredTasks, hasLength(1));
      expect(provider.filteredTasks.single.status, TaskStatus.inProgress);

      provider.setFilter(TaskFilter.completed);
      expect(provider.filteredTasks, hasLength(1));
      expect(provider.filteredTasks.single.status, TaskStatus.done);

      provider.setFilter(TaskFilter.todo);
      expect(provider.filteredTasks, hasLength(1));
      expect(provider.filteredTasks.single.status, TaskStatus.todo);
    });

    test('changing the selected date changes the displayed task collection', () {
      final provider = TaskProvider();
      final tomorrow = dateOnly(DateTime.now()).add(const Duration(days: 1));

      provider.selectDate(tomorrow);

      expect(provider.selectedDate, tomorrow);
      expect(provider.filteredTasks, isEmpty);
    });

    test('calendar month navigation clamps dates to the target month', () {
      final provider = TaskProvider();
      provider.selectDate(DateTime(2026, 1, 31));

      provider.moveSelectedMonth(1);
      expect(provider.selectedDate, DateTime(2026, 2, 28));

      provider.moveSelectedMonth(-1);
      expect(provider.selectedDate, DateTime(2026, 1, 28));
    });

    test('cycles a task through todo, in progress, and done', () {
      final provider = TaskProvider();
      const taskId = 'task-3';

      expect(provider.tasks.firstWhere((task) => task.id == taskId).status, TaskStatus.todo);
      provider.cycleStatus(taskId);
      expect(provider.tasks.firstWhere((task) => task.id == taskId).status, TaskStatus.inProgress);
      provider.cycleStatus(taskId);
      expect(provider.tasks.firstWhere((task) => task.id == taskId).status, TaskStatus.done);
      provider.cycleStatus(taskId);
      expect(provider.tasks.firstWhere((task) => task.id == taskId).status, TaskStatus.todo);
    });

    test('adds a task to the currently selected date and ignores empty titles', () {
      final provider = TaskProvider();
      final tomorrow = dateOnly(DateTime.now()).add(const Duration(days: 1));
      provider.selectDate(tomorrow);

      provider.addTask(title: '  ', project: 'Personal Project', group: 'Personal Project', dueAt: tomorrow.add(const Duration(hours: 17)));
      expect(provider.tasks, hasLength(3));

      provider.addTask(
        title: '  Prepare presentation  ',
        project: '  Client Work  ',
        group: 'Personal Project',
        dueAt: tomorrow.add(const Duration(hours: 17, minutes: 30)),
      );
      expect(provider.tasks, hasLength(4));
      expect(provider.tasks.last.title, 'Prepare presentation');
      expect(provider.tasks.last.project, 'Client Work');
      expect(provider.tasks.last.scheduledDate, tomorrow);
      expect(provider.tasks.last.time, '5:30 PM');
      expect(provider.tasks.last.dueAt, tomorrow.add(const Duration(hours: 17, minutes: 30)));
      expect(provider.homeTasks.first.id, provider.tasks.last.id);
      expect(provider.selectedDate, tomorrow);
      expect(provider.filteredTasks, hasLength(1));
      expect(provider.groups.firstWhere((group) => group.title == 'Personal Project').count, 2);
    });

    test('progress values update when task status changes', () {
      final provider = TaskProvider();
      final before = provider.progressForDate(DateTime.now());

      provider.cycleStatus('task-2');

      expect(provider.progressForDate(DateTime.now()), greaterThan(before));
      expect(provider.progressForGroup('Office Project'), 1.0);
    });


    test('deletes a task and recalculates group counts and progress', () {
      final provider = TaskProvider();
      expect(provider.tasks, hasLength(3));

      final deleted = provider.deleteTask('task-3');

      expect(deleted, isTrue);
      expect(provider.tasks, hasLength(2));
      expect(provider.tasks.any((task) => task.id == 'task-3'), isFalse);
      final personalGroup = provider.groups.firstWhere((group) => group.title == 'Personal Project');
      expect(personalGroup.count, 0);
      expect(personalGroup.progress, 0);
      expect(provider.deleteTask('missing-id'), isFalse);
    });


    test('creates custom task groups and prevents duplicate names', () {
      final provider = TaskProvider();

      expect(provider.addGroup('Freelance Work'), isTrue);
      expect(provider.groups, hasLength(5));
      expect(provider.groups.last.title, 'Freelance Work');
      expect(provider.groups.last.count, 0);
      expect(provider.addGroup(' freelance work '), isFalse);
      expect(provider.groups, hasLength(5));
    });

    test('group creation notifies listeners once after successful addition', () {
      final provider = TaskProvider();
      var notifications = 0;
      provider.addListener(() => notifications++);

      final added = provider.addGroup('University Work');

      expect(added, isTrue);
      expect(notifications, 1);
      expect(provider.groups.any((group) => group.title == 'University Work'), isTrue);
    });

    test('project progress summaries include every project and update live', () {
      final provider = TaskProvider();
      final initial = provider.projectProgressSummaries;

      expect(initial, hasLength(2));
      final grocery = initial.firstWhere((item) => item.project == 'Grocery shopping app design');
      expect(grocery.taskCount, 2);
      expect(grocery.completedCount, 1);
      expect(grocery.progress, 0.5);

      provider.addTask(
        title: 'Prototype checkout',
        project: 'New Mobile App',
        group: 'Personal Project',
        dueAt: DateTime.now().add(const Duration(days: 2)),
      );
      expect(provider.projectProgressSummaries, hasLength(3));

      final added = provider.projectProgressSummaries.firstWhere((item) => item.project == 'New Mobile App');
      expect(added.taskCount, 1);
      expect(added.completedCount, 0);
      expect(added.progress, 0);

      provider.cycleStatus(provider.homeTasks.first.id);
      final updated = provider.projectProgressSummaries.firstWhere((item) => item.project == 'New Mobile App');
      expect(updated.progress, 0.0); // First transition is To-do → In Progress.
      provider.cycleStatus(provider.homeTasks.first.id);
      final completed = provider.projectProgressSummaries.firstWhere((item) => item.project == 'New Mobile App');
      expect(completed.progress, 1.0);
    });

    test('returns all tasks for a selected group', () {
      final provider = TaskProvider();

      expect(provider.tasksForGroup('Office Project'), hasLength(2));
      expect(provider.tasksForGroup('Personal Project'), hasLength(1));
      expect(provider.tasksForGroup('Daily Study'), isEmpty);
    });

    test('notifies listeners when task state changes', () {
      final provider = TaskProvider();
      var notifications = 0;
      provider.addListener(() => notifications++);

      provider.setFilter(TaskFilter.completed);
      provider.selectDate(DateTime.now().add(const Duration(days: 1)));
      provider.cycleStatus('task-1');

      expect(notifications, 3);
    });
  });
}
