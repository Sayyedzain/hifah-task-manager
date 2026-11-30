import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_dimensions.dart';
import '../providers/notification_provider.dart';

class NotificationBellButton extends StatelessWidget {
  const NotificationBellButton({super.key, required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final unreadCount = context.select<NotificationProvider, int>(
      (provider) => provider.unreadCount,
    );

    return IconButton(
      onPressed: onPressed,
      tooltip: unreadCount == 0 ? 'Notifications' : '$unreadCount unread notifications',
      icon: SizedBox(
        // Keep the badge inside the bell's own 24px canvas so it cannot
        // paint beyond the icon or into neighbouring header controls.
        width: 24,
        height: 24,
        child: Stack(
          clipBehavior: Clip.hardEdge,
          children: [
            const Center(
              child: Image(
                image: AssetImage('assets/icons/task_bar/notification.png'),
                width: AppDimensions.icon,
                height: AppDimensions.icon,
                fit: BoxFit.contain,
              ),
            ),
            if (unreadCount > 0)
              Positioned(
                // The dot is inset over the upper-right part of the bell,
                // rather than hanging outside its icon bounds.
                right: unreadCount > 9 ? 2 : 6,
                top: unreadCount > 9 ? 2 : 3,
                child: Container(
                  constraints: BoxConstraints(
                    minWidth: unreadCount > 9 ? 13 : 7,
                    minHeight: unreadCount > 9 ? 10 : 7,
                    maxWidth: unreadCount > 9 ? 18 : 7,
                    maxHeight: unreadCount > 9 ? 13 : 7,
                  ),
                  padding: unreadCount > 9
                      ? const EdgeInsets.symmetric(horizontal: 2, vertical: 1)
                      : EdgeInsets.zero,
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.white, width: 1.2),
                  ),
                  child: unreadCount > 9
                      ? Text(
                          unreadCount > 99 ? '99+' : '$unreadCount',
                          maxLines: 1,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 7,
                            height: 1,
                            fontWeight: FontWeight.w700,
                          ),
                        )
                      : const SizedBox(width: 7, height: 7),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
