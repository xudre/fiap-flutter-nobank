import '../../../models/bank_transaction.dart';

class TransactionSearch {
  List<BankTransaction>? _source;
  String? _query;
  List<BankTransaction> _result = const [];

  List<BankTransaction> find(List<BankTransaction> source, String text) {
    final query = text.trim().toLowerCase();
    if (identical(source, _source) && query == _query) return _result;
    _source = source;
    _query = query;
    _result = query.isEmpty
        ? source
        : List.unmodifiable(
            source.where(
              (item) =>
                  item.title.toLowerCase().contains(query) ||
                  item.category.toLowerCase().contains(query),
            ),
          );
    return _result;
  }
}
