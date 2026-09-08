enum TransactionKind { income, expense }

class BankTransaction {
  const BankTransaction({
    required this.title,
    required this.category,
    required this.dateLabel,
    required this.amount,
    required this.kind,
  });

  final String title;
  final String category;
  final String dateLabel;
  final double amount;
  final TransactionKind kind;
}

const sampleTransactions = <BankTransaction>[
  BankTransaction(
    title: 'Salário',
    category: 'Recebimento',
    dateLabel: 'Hoje, 08:30',
    amount: 4800,
    kind: TransactionKind.income,
  ),
  BankTransaction(
    title: 'Mercado Bairro',
    category: 'Alimentação',
    dateLabel: 'Ontem, 18:42',
    amount: 186.45,
    kind: TransactionKind.expense,
  ),
  BankTransaction(
    title: 'Conta de internet',
    category: 'Serviços',
    dateLabel: '5 set., 10:15',
    amount: 119.9,
    kind: TransactionKind.expense,
  ),
  BankTransaction(
    title: 'Transferência recebida',
    category: 'Pix',
    dateLabel: '4 set., 16:08',
    amount: 250,
    kind: TransactionKind.income,
  ),
  BankTransaction(
    title: 'Farmácia Central',
    category: 'Saúde',
    dateLabel: '3 set., 12:26',
    amount: 73.2,
    kind: TransactionKind.expense,
  ),
];
