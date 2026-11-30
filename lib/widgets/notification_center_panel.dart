import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_dimensions.dart';
import '../models/app_notification.dart';
import '../providers/notification_provider.dart';

class NotificationCenterPanel extends StatelessWidget {
  const NotificationCenterPanel({super.key, required this.onClose});

  final VoidCallback onClose;

  String _timeLabel(DateTime value) {
    final now = DateTime.now();
    final difference = now.difference(value);
    if (difference.inMinutes < 1) return 'Just now';
    if (difference.inHours < 1) return '${difference.inMinutes}m ago';
    if (difference.inDays < 1) return '${difference.inHours}h ago';
    return '${value.day}/${value.month}/${value.year}';
  }

  IconData _iconFor(AppNotificationType type) => switch (type) {
        AppNotificationType.dueSoon => Icons.alarm_rounded,
        AppNotificationType.overdue => Icons.warning_amber_rounded,
        AppNotificationType.general => Icons.notifications_active_rounded,
      };

  Color _colorFor(AppNotificationType type) => switch (type) {
        AppNotificationType.dueSoon => const Color(0xFFE69A32),
        AppNotificationType.overdue => const Color(0xFFE56D65),
        AppNotificationType.general => AppColors.primary,
      };

  @override
  Widget build(BuildContext context) {
    final notifications = context.select<NotificationProvider, List<AppNotification>>(
      (provider) => provider.notifications,
    );
    final unreadCount = context.select<NotificationProvider, int>(
      (provider) => provider.unreadCount,
    );

    return Material(
      color: Colors.black.withValues(alpha: .38),
      child: SafeArea(
        child: LayoutBuilder(
          builder: (context, viewport) {
            final isTablet = viewport.maxWidth >= AppDimensions.tabletBreakpoint;
            final panelWidth = math.min(
              isTablet ? AppDimensions.popupMaxWidth : viewport.maxWidth - 28,
              viewport.maxWidth - (isTablet ? AppDimensions.tabletPopupInset * 2 : 28.0),
            );
            final panelHeight = math.min(
              viewport.maxHeight * (isTablet ? .82 : .86),
              isTablet ? 760.0 : viewport.maxHeight,
            );

            return Stack(
          children: [
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: onClose,
                child: const SizedBox.expand(),
              ),
            ),
            Align(
              alignment: isTablet ? Alignment.center : Alignment.topCenter,
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  isTablet ? 32 : 14,
                  isTablet ? 24 : 12,
                  isTablet ? 32 : 14,
                  isTablet ? 24 : 18,
                ),
                child: SizedBox(
                  width: panelWidth,
                  height: isTablet ? panelHeight : null,
                  child: ConstrainedBox(
                    constraints: BoxConstraints(maxHeight: panelHeight),
                    child: Material(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(25),
                    clipBehavior: Clip.antiAlias,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(19, 17, 12, 13),
                          child: Row(
                            children: [
                              const Expanded(
                                child: Text(
                                  'Notifications',
                                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.ink),
                                ),
                              ),
                              if (unreadCount > 0)
                                TextButton(
                                  onPressed: context.read<NotificationProvider>().markAllRead,
                                  child: const Text('Mark all read'),
                                ),
                              IconButton(onPressed: onClose, tooltip: 'Close notifications', icon: const Icon(Icons.close_rounded)),
                            ],
                          ),
                        ),
                        const Divider(height: 1),
                        Flexible(
                          child: notifications.isEmpty
                              ? const _EmptyNotifications()
                              : ListView.separated(
                                  shrinkWrap: true,
                                  padding: const EdgeInsets.fromLTRB(15, 12, 15, 18),
                                  itemCount: notifications.length,
                                  separatorBuilder: (_, __) => const SizedBox(height: 9),
                                  itemBuilder: (context, index) {
                                    final item = notifications[index];
                                    final accent = _colorFor(item.type);
                                    return InkWell(
                                      onTap: () => context
                                          .read<NotificationProvider>()
                                          .markRead(item.id),
                                      borderRadius: BorderRadius.circular(17),
                                      child: Container(
                                        decoration: BoxDecoration(
                                          color: item.isRead
                                              ? const Color(0xFFFAF9FC)
                                              : AppColors.softPurple.withValues(alpha: .58),
                                          borderRadius: BorderRadius.circular(17),
                                          border: Border.all(
                                            color: item.isRead
                                                ? const Color(0xFFF0EEF4)
                                                : accent.withValues(alpha: .22),
                                          ),
                                        ),
                                        padding: const EdgeInsets.fromLTRB(12, 11, 6, 11),
                                        child: Row(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Container(
                                              width: 37,
                                              height: 37,
                                              decoration: BoxDecoration(
                                                color: accent.withValues(alpha: .13),
                                                borderRadius: BorderRadius.circular(12),
                                              ),
                                              child: Icon(_iconFor(item.type), size: 19, color: accent),
                                            ),
                                            const SizedBox(width: 11),
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    item.title,
                                                    style: const TextStyle(
                                                      fontSize: 13,
                                                      fontWeight: FontWeight.w700,
                                                      color: AppColors.ink,
                                                    ),
                                                  ),
                                                  const SizedBox(height: 3),
                                                  Text(
                                                    item.message,
                                                    style: const TextStyle(
                                                      fontSize: 12,
                                                      height: 1.35,
                                                      color: AppColors.muted,
                                                    ),
                                                  ),
                                                  const SizedBox(height: 6),
                                                  Text(
                                                    _timeLabel(item.createdAt),
                                                    style: TextStyle(
                                                      fontSize: 10,
                                                      color: accent,
                                                      fontWeight: FontWeight.w600,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                            Column(
                                              children: [
                                                if (!item.isRead)
                                                  Container(
                                                    width: 7,
                                                    height: 7,
                                                    decoration: const BoxDecoration(
                                                      color: AppColors.primary,
                                                      shape: BoxShape.circle,
                                                    ),
                                                  ),
                                                IconButton(
                                                  tooltip: 'Dismiss notification',
                                                  visualDensity: VisualDensity.compact,
                                                  onPressed: () => context
                                                      .read<NotificationProvider>()
                                                      .remove(item.id),
                                                  icon: const Icon(
                                                    Icons.close_rounded,
                                                    size: 17,
                                                    color: AppColors.muted,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                    );
                                  },
                                ),
                        ),
                        if (notifications.isNotEmpty)
                          Align(
                            alignment: Alignment.centerRight,
                            child: Padding(
                              padding: const EdgeInsets.fromLTRB(12, 0, 16, 12),
                              child: TextButton.icon(
                                onPressed: context.read<NotificationProvider>().clearAll,
                                icon: const Icon(Icons.delete_sweep_outlined, size: 17),
                                label: const Text('Clear all'),
                                style: TextButton.styleFrom(foregroundColor: AppColors.muted),
                              ),
                            ),
                          ),
                      ],
                    ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
          },
        ),
      ),
    );
  }
}

class _EmptyNotifications extends StatelessWidget {
  const _EmptyNotifications();

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 45),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 65,
              height: 65,
              decoration: BoxDecoration(color: AppColors.softPurple, borderRadius: BorderRadius.circular(22)),
              child: const Icon(Icons.notifications_none_rounded, color: AppColors.primary, size: 31),
            ),
            const SizedBox(height: 13),
            const Text('You’re all caught up', style: TextStyle(color: AppColors.ink, fontSize: 15, fontWeight: FontWeight.w700)),
            const SizedBox(height: 5),
            const Text('Task reminders and updates will appear here.', textAlign: TextAlign.center, style: TextStyle(color: AppColors.muted, fontSize: 12)),
          ],
        ),
      );
}
