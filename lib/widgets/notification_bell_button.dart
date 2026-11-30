import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../core/theme/app_colors.dart';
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
        width: 30,
        height: 30,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            const Positioned(
              left: 0,
              bottom: 0,
              child: Icon(Icons.notifications_rounded, color: AppColors.ink, size: 25),
            ),
            if (unreadCount > 0)
              Positioned(
                right: 0,
                top: -2,
                child: Container(
                  constraints: const BoxConstraints(minWidth: 10, minHeight: 10),
                  padding: EdgeInsets.all(unreadCount > 9 ? 3 : 0),
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.white, width: 1.2),
                  ),
                  child: unreadCount > 9
                      ? Text(
                          unreadCount > 99 ? '99+' : '$unreadCount',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 8,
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
