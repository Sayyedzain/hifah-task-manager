import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_dimensions.dart';
import '../models/task_group.dart';
import '../models/task_item.dart';
import '../providers/task_provider.dart';
import 'responsive_details_dialog.dart';
import 'progress_ring.dart';
import 'task_card.dart';
import 'task_delete_dialog.dart';

Future<void> showTaskGroupTasksSheet(BuildContext context, TaskGroup group) {
  if (MediaQuery.sizeOf(context).width >= AppDimensions.tabletBreakpoint) {
    return showResponsiveDetailsDialog<void>(
      context: context,
      maxWidth: AppDimensions.taskGroupPopupMaxWidth,
      maxHeight: 780,
      builder: (_) => TaskGroupTasksSheet(group: group, dialogMode: true),
    );
  }

  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (_) => TaskGroupTasksSheet(group: group),
  );
}

class TaskGroupTasksSheet extends StatelessWidget {
  const TaskGroupTasksSheet({super.key, required this.group, this.dialogMode = false});

  final TaskGroup group;
  final bool dialogMode;

  @override
  Widget build(BuildContext context) {
    final tasks = context.select<TaskProvider, List<TaskItem>>(
      (provider) => provider.tasksForGroup(group.title),
    );
    final currentGroup = context.select<TaskProvider, TaskGroup>(
      (provider) => provider.groups.firstWhere(
        (item) => item.title == group.title,
        orElse: () => group,
      ),
    );
    final completed = tasks.where((task) => task.status == TaskStatus.done).length;

    if (dialogMode) {
      return _panel(
        context,
        tasks: tasks,
        currentGroup: currentGroup,
        completed: completed,
        isDialog: true,
      );
    }

    return DraggableScrollableSheet(
      initialChildSize: .76,
      minChildSize: .45,
      maxChildSize: .94,
      expand: false,
      builder: (context, scrollController) => _panel(
        context,
        tasks: tasks,
        currentGroup: currentGroup,
        completed: completed,
        scrollController: scrollController,
        isDialog: false,
      ),
    );
  }

  Widget _panel(
    BuildContext context, {
    required List<TaskItem> tasks,
    required TaskGroup currentGroup,
    required int completed,
    required bool isDialog,
    ScrollController? scrollController,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFFCFBFF),
        borderRadius: isDialog
            ? BorderRadius.circular(28)
            : const BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Column(children: [
        if (!isDialog) ...[
          const SizedBox(height: 11),
          Container(
            width: 42,
            height: 5,
            decoration: BoxDecoration(color: const Color(0xFFD9D3E8), borderRadius: BorderRadius.circular(10)),
          ),
        ] else
          const SizedBox(height: 12),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 13),
          child: Row(children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(group.title, style: const TextStyle(fontSize: 21, fontWeight: FontWeight.bold, color: AppColors.ink)),
                const SizedBox(height: 4),
                Text('${tasks.length} tasks · $completed completed', style: const TextStyle(fontSize: 12, color: AppColors.muted)),
              ]),
            ),
            ProgressRing(progress: currentGroup.progress, size: 54, stroke: 4),
          ]),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: currentGroup.progress,
              minHeight: 6,
              backgroundColor: AppColors.softPurple,
              color: AppColors.primary,
            ),
          ),
        ),
        const SizedBox(height: 15),
        Expanded(
          child: tasks.isEmpty
              ? const Center(
                  child: Padding(
                    padding: EdgeInsets.all(28),
                    child: Column(mainAxisSize: MainAxisSize.min, children: [
                      Icon(Icons.inbox_outlined, size: 42, color: Color(0xFFB7AFC8)),
                      SizedBox(height: 10),
                      Text('No tasks in this group yet.', style: TextStyle(color: AppColors.muted)),
                      SizedBox(height: 4),
                      Text('Use the + button to add the first task.', style: TextStyle(fontSize: 11, color: AppColors.muted)),
                    ]),
                  ),
                )
              : ListView.builder(
                  controller: scrollController,
                  primary: scrollController == null ? false : null,
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
                  itemCount: tasks.length,
                  itemBuilder: (context, index) {
                    final task = tasks[index];
                    return TaskCard(
                      key: ValueKey('group-${task.id}'),
                      task: task,
                      onStatusTap: () => context.read<TaskProvider>().cycleStatus(task.id),
                      onDelete: () => confirmDeleteTask(context, task),
                    );
                  },
                ),
        ),
      ]),
    );
  }
}
