enum SyncOpType {
  create,
  update,
  delete,
  favorite;

  static SyncOpType fromString(String value) {
    return SyncOpType.values.firstWhere(
      (t) => t.name == value,
      orElse: () => SyncOpType.create,
    );
  }
}

class SyncOperation {
  final String localId;
  final String? serverId;
  final SyncOpType type;
  final Map<String, dynamic> payload;
  final DateTime queuedAt;

  SyncOperation({
    required this.localId,
    this.serverId,
    required this.type,
    required this.payload,
    required this.queuedAt,
  });

  factory SyncOperation.fromJson(Map<String, dynamic> json) {
    return SyncOperation(
      localId: json['localId'] as String,
      serverId: json['serverId'] as String?,
      type: SyncOpType.fromString(json['type'] as String),
      payload: Map<String, dynamic>.from(json['payload'] as Map),
      queuedAt: DateTime.parse(json['queuedAt'] as String),
    );
  }

  Map<String, dynamic> toJson() => {
        'localId': localId,
        'serverId': serverId,
        'type': type.name,
        'payload': payload,
        'queuedAt': queuedAt.toIso8601String(),
      };
}
