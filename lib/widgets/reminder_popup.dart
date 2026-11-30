import 'package:material_ui/material_ui.dart';

import '../core/theme/app_colors.dart';
import '../models/app_notification.dart';

class ReminderPopup extends StatelessWidget {
  const ReminderPopup({
    super.key,
    required this.notification,
    required this.onOpenNotifications,
    required this.onDismiss,
  });

  final AppNotification notification;
  final VoidCallback onOpenNotifications;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final isOverdue = notification.type == AppNotificationType.overdue;
    final accent = isOverdue ? const Color(0xFFE56D65) : const Color(0xFFE69A32);

    return Material(
      color: Colors.white,
      elevation: 12,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.fromLTRB(14, 12, 8, 12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: accent.withValues(alpha: .28)),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(color: accent.withValues(alpha: .13), borderRadius: BorderRadius.circular(13)),
              child: Icon(isOverdue ? Icons.warning_amber_rounded : Icons.alarm_rounded, color: accent),
            ),
            const SizedBox(width: 11),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(notification.title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.ink)),
                  const SizedBox(height: 2),
                  Text(notification.message, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11, color: AppColors.muted, height: 1.3)),
                ],
              ),
            ),
            TextButton(onPressed: onOpenNotifications, child: const Text('View')),
            IconButton(onPressed: onDismiss, tooltip: 'Dismiss reminder', visualDensity: VisualDensity.compact, icon: const Icon(Icons.close_rounded, size: 18)),
          ],
        ),
      ),
    );
  }
}
