class HistoryEntry {
  final int? id;
  final String entityType; // 'rack', 'equipment', 'port'
  final int entityId;
  final String action; // 'create', 'update', 'delete'
  final String? fieldChanged; // qual campo foi alterado
  final String? oldValue;
  final String? newValue;
  final String? userName; // nome do usuário (futuro)
  final String timestamp;

  HistoryEntry({
    this.id,
    required this.entityType,
    required this.entityId,
    required this.action,
    this.fieldChanged,
    this.oldValue,
    this.newValue,
    this.userName,
    required this.timestamp,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'entity_type': entityType,
      'entity_id': entityId,
      'action': action,
      'field_changed': fieldChanged,
      'old_value': oldValue,
      'new_value': newValue,
      'user_name': userName,
      'timestamp': timestamp,
    };
  }

  factory HistoryEntry.fromMap(Map<String, dynamic> map) {
    return HistoryEntry(
      id: map['id'] as int?,
      entityType: map['entity_type'] as String,
      entityId: map['entity_id'] as int,
      action: map['action'] as String,
      fieldChanged: map['field_changed'] as String?,
      oldValue: map['old_value'] as String?,
      newValue: map['new_value'] as String?,
      userName: map['user_name'] as String?,
      timestamp: map['timestamp'] as String,
    );
  }
}
