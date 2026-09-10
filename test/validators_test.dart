import 'package:flutter_test/flutter_test.dart';
import 'package:nobank_app/utils/validators.dart';

void main() {
  group('Validators', () {
    test('valida CPF pelos dígitos verificadores', () {
      expect(Validators.cpf('529.982.247-25'), isNull);
      expect(Validators.cpf('111.111.111-11'), isNotNull);
      expect(Validators.cpf('123.456.789-00'), isNotNull);
    });

    test('valida e-mail e tipos de chave Pix', () {
      expect(Validators.email('marina@exemplo.com'), isNull);
      expect(Validators.email('marina@'), isNotNull);
      expect(Validators.pixKey('marina@exemplo.com'), isNull);
      expect(Validators.pixKey('+5511999999999'), isNull);
      expect(Validators.pixKey('chave inválida'), isNotNull);
    });

    test('exige senha forte na criação de conta', () {
      expect(Validators.password('NoBank2026'), isNull);
      expect(Validators.password('senhafraca'), isNotNull);
    });
  });
}
