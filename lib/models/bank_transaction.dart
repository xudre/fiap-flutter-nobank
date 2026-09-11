enum TransactionKind { income, expense }

class BankTransaction {
  const BankTransaction({
    required this.id,
    required this.title,
    required this.category,
    required this.occurredAt,
    required this.amountCents,
    required this.kind,
    this.receiptId,
  });

  final String id;
  final String title;
  final String category;
  final DateTime occurredAt;
  final int amountCents;
  final TransactionKind kind;
  final String? receiptId;

  double get amount => amountCents / 100;

  String get dateLabel {
    final local = occurredAt.toLocal();
    final day = local.day.toString().padLeft(2, '0');
    final month = local.month.toString().padLeft(2, '0');
    final hour = local.hour.toString().padLeft(2, '0');
    final minute = local.minute.toString().padLeft(2, '0');
    return '$day/$month, $hour:$minute';
  }

  factory BankTransaction.fromJson(Map<String, dynamic> json) {
    return BankTransaction(
      id: json['id'] as String,
      title: json['title'] as String,
      category: json['category'] as String,
      occurredAt: DateTime.parse(json['occurredAt'] as String).toUtc(),
      amountCents: json['amountCents'] as int,
      kind: TransactionKind.values.byName(json['kind'] as String),
      receiptId: json['receiptId'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'category': category,
    'occurredAt': occurredAt.toUtc().toIso8601String(),
    'amountCents': amountCents,
    'kind': kind.name,
    'receiptId': receiptId,
  };
}
