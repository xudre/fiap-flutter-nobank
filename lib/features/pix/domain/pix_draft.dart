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

  bool get shouldFail => key.toLowerCase() == 'falha@pix.com';
}
