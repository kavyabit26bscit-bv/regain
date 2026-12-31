enum NotificationSeverity {
  critical,
  warning,
  info,
}

enum NotificationTarget {
  caseDetail,
  wizard,
  securityTips,
}

class AppNotification {
  const AppNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.severity,
    required this.target,
    required this.timestamp,
    this.caseId,
    this.isRead = false,
  });

  final String id;
  final String title;
  final String body;
  final NotificationSeverity severity;
  final NotificationTarget target;
  final DateTime timestamp;
  final String? caseId;
  final bool isRead;
}
