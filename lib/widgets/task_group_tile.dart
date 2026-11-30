import 'package:material_ui/material_ui.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_dimensions.dart';
import '../models/task_group.dart';
import 'progress_ring.dart';
import 'project_type_icon.dart';

class TaskGroupTile extends StatelessWidget {
  const TaskGroupTile({
    super.key,
    required this.group,
    required this.onTap,
  });

  final TaskGroup group;
  final VoidCallback onTap;

  Color get _color => switch (group.type) {
        TaskGroupType.office => AppColors.office,
        TaskGroupType.personal => AppColors.personal,
        TaskGroupType.study => AppColors.study,
        TaskGroupType.daily => AppColors.daily,
        TaskGroupType.custom => AppColors.primary,
      };

  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.only(bottom: 13),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(color: Colors.black.withValues(alpha: .025), blurRadius: 14, offset: const Offset(0, 5)),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(20),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 17, vertical: 15),
              child: Row(children: [
                Container(
                  width: AppDimensions.taskGroupIconTile,
                  height: AppDimensions.taskGroupIconTile,
                  decoration: BoxDecoration(
                    color: _color.withValues(alpha: .16),
                    borderRadius: BorderRadius.circular(AppDimensions.taskGroupIconRadius),
                  ),
                  child: ProjectTypeIcon(
                    groupName: group.title,
                    fallbackIcon: switch (group.type) {
                      TaskGroupType.office => Icons.work_rounded,
                      TaskGroupType.personal => Icons.person_pin_circle_rounded,
                      TaskGroupType.study => Icons.menu_book_rounded,
                      TaskGroupType.daily => Icons.checklist_rounded,
                      TaskGroupType.custom => Icons.folder_rounded,
                    },
                    fallbackColor: _color,
                    size: AppDimensions.icon,
                  ),
                ),
                const SizedBox(width: 13),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(
                      group.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500, color: AppColors.ink),
                    ),
                    const SizedBox(height: 3),
                    Text('${group.count} Tasks', style: const TextStyle(fontSize: 11, color: Color(0xFF888592))),
                  ]),
                ),
                ProgressRing(progress: group.progress, color: _color, size: 48, stroke: 3),
                const SizedBox(width: 5),
                const Icon(Icons.chevron_right_rounded, color: Color(0xFFB7AFC8), size: 20),
              ]),
            ),
          ),
        ),
      );
}
