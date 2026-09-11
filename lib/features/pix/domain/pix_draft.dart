class PixDraft {
  const PixDraft({
    required this.amount,
    required this.key,
    this.recipientName = 'João Silva',
    this.institution = 'Nubank',
    this.account = 'Ag 0001 · Cc 12345-6',
    this.message,
  });

  final double amount;
  final String key;
  final String recipientName;
  final String institution;
  final String account;
  final String? message;

  int get amountCents => (amount * 100).round();

  Map<String, dynamic> toJson() => {
    'amountCents': amountCents,
    'key': key,
    'recipientName': recipientName,
    'institution': institution,
    'account': account,
    'message': message,
  };
}
