class AccountSummary {
  const AccountSummary({required this.holderName, required this.balanceCents});

  final String holderName;
  final int balanceCents;

  double get balance => balanceCents / 100;

  factory AccountSummary.fromJson(Map<String, dynamic> json) {
    return AccountSummary(
      holderName: json['holderName'] as String,
      balanceCents: json['balanceCents'] as int,
    );
  }

  Map<String, dynamic> toJson() => {
    'holderName': holderName,
    'balanceCents': balanceCents,
  };
}
