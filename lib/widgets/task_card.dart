import 'package:material_ui/material_ui.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_dimensions.dart';
import '../models/task_item.dart';
import 'project_type_icon.dart';

const _monthLabels = <String>[
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];

class TaskCard extends StatelessWidget {
  const TaskCard({
    super.key,
    required this.task,
    required this.onStatusTap,
    required this.onDelete,
  });

  final TaskItem task;
  final VoidCallback onStatusTap;
  final VoidCallback onDelete;

  Color get _groupColor => switch (task.group) {
        'Office Project' => const Color(0xFFF5A1D0),
        'Personal Project' => const Color(0xFF9A78EF),
        'Daily Study' => const Color(0xFFFFA34E),
        _ => AppColors.primary,
      };

  IconData get _groupFallbackIcon => switch (task.group) {
        'Daily Study' => Icons.menu_book_rounded,
        'Daily Task' => Icons.checklist_rounded,
        'Personal Project' => Icons.person_pin_circle_rounded,
        _ => Icons.work_rounded,
      };

  String get _statusLabel => switch (task.status) {
        TaskStatus.done => 'Done',
        TaskStatus.inProgress => 'In Progress',
        TaskStatus.todo => 'To-do',
      };

  Color get _statusColor => switch (task.status) {
        TaskStatus.done => AppColors.taskDone,
        TaskStatus.inProgress => AppColors.taskProgress,
        TaskStatus.todo => AppColors.taskTodo,
      };

  String get _dueDateLabel => '${_monthLabels[task.dueAt.month - 1]} ${task.dueAt.day}';

  @override
  Widget build(BuildContext context) {
    final completed = task.status == TaskStatus.done;
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.fromLTRB(18, 15, 10, 13),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(21),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF3B2B66).withValues(alpha: .035),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Expanded(child: Text(task.project, style: const TextStyle(color: AppColors.muted, fontSize: 12))),
            Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(color: _groupColor.withValues(alpha: .18), borderRadius: BorderRadius.circular(9)),
              child: ProjectTypeIcon(
                groupName: task.group,
                fallbackIcon: _groupFallbackIcon,
                fallbackColor: _groupColor,
                size: AppDimensions.icon,
              ),
            ),
          ]),
          const SizedBox(height: 3),
          Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
            Expanded(
              child: AnimatedDefaultTextStyle(
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOutCubic,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                  decoration: completed ? TextDecoration.lineThrough : null,
                  color: AppColors.ink,
                ),
                child: Text(task.title),
              ),
            ),
            InkWell(
              onTap: onStatusTap,
              borderRadius: BorderRadius.circular(20),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOutCubic,
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                decoration: BoxDecoration(color: _statusColor.withValues(alpha: .12), borderRadius: BorderRadius.circular(20)),
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 180),
                  transitionBuilder: (child, animation) => FadeTransition(
                    opacity: animation,
                    child: ScaleTransition(scale: animation, child: child),
                  ),
                  child: Text(
                    _statusLabel,
                    key: ValueKey(task.status),
                    style: TextStyle(color: _statusColor, fontSize: 10, fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            ),
            IconButton(
              onPressed: onDelete,
              tooltip: 'Delete task',
              visualDensity: VisualDensity.compact,
              constraints: const BoxConstraints.tightFor(width: 34, height: 34),
              padding: EdgeInsets.zero,
              icon: const Icon(Icons.delete_outline_rounded, color: Color(0xFFB7AFC8), size: 19),
            ),
          ]),
          const SizedBox(height: 8),
          Wrap(
            spacing: 13,
            runSpacing: 5,
            children: [
              Row(mainAxisSize: MainAxisSize.min, children: [
                const Icon(Icons.event_rounded, color: Color(0xFF9A82E9), size: 14),
                const SizedBox(width: 6),
                Text(_dueDateLabel, style: const TextStyle(color: Color(0xFF9A82E9), fontSize: 12)),
              ]),
              Row(mainAxisSize: MainAxisSize.min, children: [
                const Icon(Icons.access_time_rounded, color: Color(0xFF9A82E9), size: 14),
                const SizedBox(width: 6),
                Text(task.time, style: const TextStyle(color: Color(0xFF9A82E9), fontSize: 12)),
              ]),
            ],
          ),
        ],
      ),
    );
  }
}
