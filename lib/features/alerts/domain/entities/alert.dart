class Alert {
  final String id;
  final String type; // 'warning', 'error', 'info', 'success'
  final String title;
  final String message;
  final String entityType; // 'rack', 'equipment', 'port'
  final int? entityId;
  final String severity; // 'low', 'medium', 'high', 'critical'
  final DateTime timestamp;
  final bool isRead;

  Alert({
    required this.id,
    required this.type,
    required this.title,
    required this.message,
    required this.entityType,
    this.entityId,
    required this.severity,
    required this.timestamp,
    this.isRead = false,
  });

  Alert copyWith({
    String? id,
    String? type,
    String? title,
    String? message,
    String? entityType,
    int? entityId,
    String? severity,
    DateTime? timestamp,
    bool? isRead,
  }) {
    return Alert(
      id: id ?? this.id,
      type: type ?? this.type,
      title: title ?? this.title,
      message: message ?? this.message,
      entityType: entityType ?? this.entityType,
      entityId: entityId ?? this.entityId,
      severity: severity ?? this.severity,
      timestamp: timestamp ?? this.timestamp,
      isRead: isRead ?? this.isRead,
    );
  }
}
