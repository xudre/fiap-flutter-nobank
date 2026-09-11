class PixReceipt {
  const PixReceipt({
    required this.transactionId,
    required this.amountCents,
    required this.recipientName,
    required this.institution,
    required this.account,
    required this.originName,
    required this.originAccount,
    required this.createdAt,
    required this.status,
  });

  final String transactionId;
  final int amountCents;
  final String recipientName;
  final String institution;
  final String account;
  final String originName;
  final String originAccount;
  final DateTime createdAt;
  final String status;

  double get amount => amountCents / 100;

  factory PixReceipt.fromJson(Map<String, dynamic> json) {
    return PixReceipt(
      transactionId: json['transactionId'] as String,
      amountCents: json['amountCents'] as int,
      recipientName: json['recipientName'] as String,
      institution: json['institution'] as String,
      account: json['account'] as String,
      originName: json['originName'] as String,
      originAccount: json['originAccount'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String).toUtc(),
      status: json['status'] as String,
    );
  }

  Map<String, dynamic> toJson() => {
    'transactionId': transactionId,
    'amountCents': amountCents,
    'recipientName': recipientName,
    'institution': institution,
    'account': account,
    'originName': originName,
    'originAccount': originAccount,
    'createdAt': createdAt.toUtc().toIso8601String(),
    'status': status,
  };
}
