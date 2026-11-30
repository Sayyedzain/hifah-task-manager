import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../core/theme/app_colors.dart';
import '../models/task_item.dart';
import '../providers/task_provider.dart';

Future<void> confirmDeleteTask(BuildContext context, TaskItem task) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: const Text('Delete task?'),
      content: Text('“${task.title}” will be removed from your task list.'),
      actions: [
        TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: const Text('Cancel')),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: AppColors.primary),
          onPressed: () => Navigator.pop(dialogContext, true),
          child: const Text('Delete'),
        ),
      ],
    ),
  );

  if (confirmed == true && context.mounted) {
    final deleted = context.read<TaskProvider>().deleteTask(task.id);
    if (deleted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Task deleted.')));
    }
  }
}
