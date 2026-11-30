import 'package:material_ui/material_ui.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_dimensions.dart';
import '../models/project_progress_summary.dart';
import 'project_type_icon.dart';

/// Responsive progress card for one distinct project. Every card uses live
/// task counts from TaskProvider, so additions and status changes are reflected
/// without maintaining separate progress values in the UI.
class ProjectProgressCard extends StatelessWidget {
  const ProjectProgressCard({
    super.key,
    required this.summary,
    required this.width,
  });

  final ProjectProgressSummary summary;
  final double width;

  Color get _barColor => switch (summary.group) {
        'Office Project' => const Color(0xFF1599E8),
        'Personal Project' => const Color(0xFFFF805F),
        'Daily Study' => AppColors.study,
        'Daily Task' => AppColors.daily,
        _ => AppColors.primary,
      };

  Color get _background => switch (summary.group) {
        'Office Project' => const Color(0xFFE4F3FF),
        'Personal Project' => const Color(0xFFFFE9E1),
        'Daily Study' => const Color(0xFFFFF0E2),
        'Daily Task' => const Color(0xFFFFF9DF),
        _ => AppColors.softPurple,
      };

  @override
  Widget build(BuildContext context) => Container(
        width: width,
        margin: const EdgeInsets.only(right: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: _background,
          borderRadius: BorderRadius.circular(22),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              Expanded(
                child: Text(
                  summary.group,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: AppColors.muted, fontSize: 11),
                ),
              ),
              ProjectTypeIcon(
                groupName: summary.group,
                fallbackIcon: Icons.work_rounded,
                fallbackColor: _barColor,
                size: AppDimensions.icon,
              ),
            ]),
            const SizedBox(height: 8),
            Text(
              summary.project,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.ink),
            ),
            const Spacer(),
            Row(children: [
              Expanded(
                child: Text(
                  '${summary.completedCount}/${summary.taskCount} tasks completed',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 10, color: AppColors.muted),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '${(summary.progress * 100).round()}%',
                style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: _barColor),
              ),
            ]),
            const SizedBox(height: 7),
            RepaintBoundary(
              child: TweenAnimationBuilder<double>(
                tween: Tween<double>(begin: 0, end: summary.progress.clamp(0.0, 1.0).toDouble()),
                duration: const Duration(milliseconds: 650),
                curve: Curves.easeOutCubic,
                builder: (context, value, child) => ClipRRect(
                  borderRadius: BorderRadius.circular(9),
                  child: LinearProgressIndicator(
                    value: value,
                    minHeight: 6,
                    backgroundColor: Colors.white,
                    color: _barColor,
                  ),
                ),
              ),
            ),
          ],
        ),
      );
}
