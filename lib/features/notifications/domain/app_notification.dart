enum NotificationKind { sent, received, rejected }

class AppNotification {
  const AppNotification({
    required this.id,
    required this.kind,
    required this.body,
    required this.createdAt,
    this.transactionId,
    this.isRead = false,
  });
  final String id;
  final NotificationKind kind;
  final String body;
  final DateTime createdAt;
  final String? transactionId;
  final bool isRead;

  String get title => switch (kind) {
    NotificationKind.sent => 'Pix enviado',
    NotificationKind.received => 'Pix recebido',
    NotificationKind.rejected => 'Pix não enviado',
  };

  AppNotification read() => AppNotification(
    id: id,
    kind: kind,
    body: body,
    createdAt: createdAt,
    transactionId: transactionId,
    isRead: true,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'kind': kind.name,
    'body': body,
    'createdAt': createdAt.toUtc().toIso8601String(),
    'transactionId': transactionId,
    'isRead': isRead,
  };

  factory AppNotification.fromJson(Map<String, dynamic> json) =>
      AppNotification(
        id: json['id'] as String,
        kind: NotificationKind.values.byName(json['kind'] as String),
        body: json['body'] as String,
        createdAt: DateTime.parse(json['createdAt'] as String).toUtc(),
        transactionId: json['transactionId'] as String?,
        isRead: json['isRead'] as bool,
      );
}
