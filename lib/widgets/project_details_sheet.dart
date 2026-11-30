import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../core/theme/app_colors.dart';
import '../models/task_item.dart';
import '../providers/task_provider.dart';

/// Scrollable overview of all projects currently represented by tasks.
/// The sheet listens to TaskProvider so its counts and progress stay current.
class ProjectDetailsSheet extends StatelessWidget {
  const ProjectDetailsSheet({super.key, this.dialogMode = false});

  final bool dialogMode;

  @override
  Widget build(BuildContext context) {
    final tasks = context.watch<TaskProvider>().tasks;
    final projectsByName = <String, List<TaskItem>>{};

    for (final task in tasks) {
      projectsByName.putIfAbsent(task.project, () => <TaskItem>[]).add(task);
    }
    final projectNames = projectsByName.keys.toList()..sort();

    if (dialogMode) {
      return Container(
        decoration: BoxDecoration(
          color: const Color(0xFFFCFBFF),
          borderRadius: BorderRadius.circular(28),
        ),
        child: _projectList(projectNames, projectsByName),
      );
    }

    return DraggableScrollableSheet(
      initialChildSize: .78,
      minChildSize: .48,
      maxChildSize: .94,
      expand: false,
      builder: (context, scrollController) => Container(
        decoration: const BoxDecoration(
          color: Color(0xFFFCFBFF),
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: _projectList(
          projectNames,
          projectsByName,
          scrollController: scrollController,
          showDragHandle: true,
        ),
      ),
    );
  }

  Widget _projectList(
    List<String> projectNames,
    Map<String, List<TaskItem>> projectsByName, {
    ScrollController? scrollController,
    bool showDragHandle = false,
  }) {
    return ListView(
      controller: scrollController,
      padding: EdgeInsets.fromLTRB(20, showDragHandle ? 12 : 24, 20, 28),
      children: [
        if (showDragHandle) ...[
          Center(
            child: Container(
              width: 42,
              height: 5,
              decoration: BoxDecoration(
                color: const Color(0xFFD9D3E8),
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
          const SizedBox(height: 21),
        ],
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Project details',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppColors.ink),
                  ),
                  SizedBox(height: 5),
                  Text(
                    'An overview of your projects and their tasks.',
                    style: TextStyle(fontSize: 12, color: AppColors.muted),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.softPurple,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                '${projectNames.length} ${projectNames.length == 1 ? 'project' : 'projects'}',
                style: const TextStyle(color: AppColors.primary, fontSize: 11, fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
        const SizedBox(height: 19),
        if (projectNames.isEmpty)
          const _EmptyProjectsState()
        else
          ...projectNames.map((projectName) => Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: _ProjectDetailsCard(
                  projectName: projectName,
                  tasks: projectsByName[projectName]!,
                ),
              )),
      ],
    );
  }
}

class _ProjectDetailsCard extends StatelessWidget {
  const _ProjectDetailsCard({required this.projectName, required this.tasks});

  final String projectName;
  final List<TaskItem> tasks;

  Color get _groupColor => _colorForGroup(tasks.first.group);

  double get _progress {
    if (tasks.isEmpty) return 0;
    return tasks.where((task) => task.status == TaskStatus.done).length / tasks.length;
  }

  TaskItem? get _nextDeadline {
    final pending = tasks.where((task) => task.status != TaskStatus.done).toList()
      ..sort((first, second) => first.dueAt.compareTo(second.dueAt));
    return pending.isEmpty ? null : pending.first;
  }

  @override
  Widget build(BuildContext context) {
    final completed = tasks.where((task) => task.status == TaskStatus.done).length;
    final inProgress = tasks.where((task) => task.status == TaskStatus.inProgress).length;
    final dueTask = _nextDeadline;
    final sortedTasks = [...tasks]..sort((a, b) => a.dueAt.compareTo(b.dueAt));

    return Container(
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(21),
        border: Border.all(color: const Color(0xFFECE8F5)),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: .025), blurRadius: 14, offset: const Offset(0, 5)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(color: _groupColor.withValues(alpha: .14), borderRadius: BorderRadius.circular(12)),
                child: Icon(Icons.work_outline_rounded, color: _groupColor, size: 21),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(projectName, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.ink)),
                    const SizedBox(height: 4),
                    Text(tasks.first.group, style: const TextStyle(fontSize: 11, color: AppColors.muted)),
                  ],
                ),
              ),
              Text(
                '${(_progress * 100).round()}%',
                style: const TextStyle(color: AppColors.primary, fontSize: 13, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 15),
          TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 0, end: _progress),
            duration: const Duration(milliseconds: 550),
            curve: Curves.easeOutCubic,
            builder: (context, value, child) => ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: LinearProgressIndicator(
                value: value,
                minHeight: 7,
                backgroundColor: _groupColor.withValues(alpha: .13),
                color: _groupColor,
              ),
            ),
          ),
          const SizedBox(height: 11),
          Wrap(
            spacing: 8,
            runSpacing: 7,
            children: [
              _ProjectMetric(label: '${tasks.length} tasks', color: AppColors.primary),
              _ProjectMetric(label: '$completed completed', color: AppColors.taskDone),
              _ProjectMetric(label: '$inProgress in progress', color: AppColors.taskProgress),
            ],
          ),
          if (dueTask != null) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                const Icon(Icons.event_available_rounded, size: 15, color: AppColors.muted),
                const SizedBox(width: 6),
                const Text('Next deadline:', style: TextStyle(fontSize: 11, color: AppColors.muted)),
                const SizedBox(width: 5),
                Expanded(
                  child: Text(
                    _formatDateTime(dueTask.dueAt),
                    style: const TextStyle(fontSize: 11, color: AppColors.ink, fontWeight: FontWeight.w500),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 13),
          const Divider(height: 1, color: Color(0xFFF0EDF5)),
          const SizedBox(height: 11),
          const Text('Project tasks', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.ink)),
          const SizedBox(height: 6),
          ...sortedTasks.map((task) => _ProjectTaskRow(task: task)),
        ],
      ),
    );
  }
}

class _ProjectTaskRow extends StatelessWidget {
  const _ProjectTaskRow({required this.task});
  final TaskItem task;

  @override
  Widget build(BuildContext context) {
    final isDone = task.status == TaskStatus.done;
    final isInProgress = task.status == TaskStatus.inProgress;
    final statusColor = isDone
        ? AppColors.taskDone
        : isInProgress
            ? AppColors.taskProgress
            : AppColors.taskTodo;
    final statusText = isDone
        ? 'Done'
        : isInProgress
            ? 'In Progress'
            : 'To-do';

    return Padding(
      padding: const EdgeInsets.only(top: 9),
      child: Row(
        children: [
          Icon(
            isDone ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
            size: 16,
            color: statusColor,
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  task.title,
                  style: TextStyle(
                    fontSize: 11,
                    color: AppColors.ink,
                    decoration: isDone ? TextDecoration.lineThrough : null,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  _formatDateTime(task.dueAt),
                  style: const TextStyle(fontSize: 10, color: AppColors.muted),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(statusText, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: statusColor)),
        ],
      ),
    );
  }
}

class _ProjectMetric extends StatelessWidget {
  const _ProjectMetric({required this.label, required this.color});
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
        decoration: BoxDecoration(color: color.withValues(alpha: .09), borderRadius: BorderRadius.circular(9)),
        child: Text(label, style: TextStyle(fontSize: 10, color: color, fontWeight: FontWeight.w600)),
      );
}

class _EmptyProjectsState extends StatelessWidget {
  const _EmptyProjectsState();

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 34),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
        child: const Column(
          children: [
            Icon(Icons.folder_open_rounded, size: 38, color: AppColors.primary),
            SizedBox(height: 12),
            Text('No projects yet', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.ink)),
            SizedBox(height: 5),
            Text('Create a task to start tracking a project.', textAlign: TextAlign.center, style: TextStyle(fontSize: 11, color: AppColors.muted)),
          ],
        ),
      );
}

Color _colorForGroup(String group) => switch (group) {
      'Office Project' => AppColors.office,
      'Personal Project' => AppColors.personal,
      'Daily Study' => AppColors.study,
      'Daily Task' => AppColors.daily,
      _ => AppColors.primary,
    };

String _formatDateTime(DateTime value) {
  const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
  final hour = value.hour % 12 == 0 ? 12 : value.hour % 12;
  final minute = value.minute.toString().padLeft(2, '0');
  final period = value.hour < 12 ? 'AM' : 'PM';
  return '${months[value.month - 1]} ${value.day}, ${value.year} • $hour:$minute $period';
}
