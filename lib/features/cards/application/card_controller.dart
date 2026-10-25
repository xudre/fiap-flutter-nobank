import 'package:flutter/foundation.dart';
import '../data/card_repository.dart';
import '../domain/virtual_card_data.dart';

class CardController extends ChangeNotifier {
  CardController(this._repository, {bool initiallyFrozen = false})
    : _frozen = initiallyFrozen;
  final CardRepository _repository;
  final data = const VirtualCardData();
  bool _frozen;
  bool _visible = false;
  bool _saving = false;
  bool _disposed = false;
  String? errorMessage;

  bool get frozen => _frozen;
  bool get visible => _visible;
  bool get saving => _saving;
  String get displayNumber =>
      _visible ? 'Número fictício revelado' : data.maskedNumber;

  void toggleVisibility() {
    _visible = !_visible;
    if (!_disposed) notifyListeners();
  }

  Future<bool> setFrozen(bool value) async {
    if (_saving) return false;
    if (_frozen == value) return true;
    _saving = true;
    errorMessage = null;
    _publish();
    try {
      await _repository.saveFrozen(value);
      _frozen = value;
      _visible = false;
      return true;
    } catch (_) {
      errorMessage = 'Não foi possível salvar o bloqueio temporário.';
      return false;
    } finally {
      _saving = false;
      _publish();
    }
  }

  void _publish() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
