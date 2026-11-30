/// A notification displayed in the in-app notification centre.
enum AppNotificationType { dueSoon, overdue, general }

class AppNotification {
  const AppNotification({
    required this.id,
    required this.title,
    required this.message,
    required this.createdAt,
    required this.type,
    this.taskId,
    this.isRead = false,
  });

  final String id;
  final String title;
  final String message;
  final DateTime createdAt;
  final AppNotificationType type;
  final String? taskId;
  final bool isRead;

  AppNotification copyWith({bool? isRead}) => AppNotification(
        id: id,
        title: title,
        message: message,
        createdAt: createdAt,
        type: type,
        taskId: taskId,
        isRead: isRead ?? this.isRead,
      );
}
