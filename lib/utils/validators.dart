abstract final class Validators {
  static String digitsOnly(String value) => value.replaceAll(RegExp(r'\D'), '');

  static String? required(String? value, String label) {
    if (value == null || value.trim().isEmpty) return 'Informe $label.';
    return null;
  }

  static String? email(String? value) {
    final requiredError = required(value, 'o e-mail');
    if (requiredError != null) return requiredError;
    final isValid = RegExp(
      r'^[^\s@]+@[^\s@]+\.[^\s@]+$',
    ).hasMatch(value!.trim());
    return isValid ? null : 'Digite um e-mail válido.';
  }

  static String? cpf(String? value) {
    final requiredError = required(value, 'o CPF');
    if (requiredError != null) return requiredError;
    final digits = digitsOnly(value!);
    if (digits.length != 11 || RegExp(r'^(\d)\1{10}$').hasMatch(digits)) {
      return 'Digite um CPF válido.';
    }

    int checkDigit(int length) {
      var sum = 0;
      for (var index = 0; index < length; index++) {
        sum += int.parse(digits[index]) * (length + 1 - index);
      }
      final remainder = (sum * 10) % 11;
      return remainder == 10 ? 0 : remainder;
    }

    if (checkDigit(9) != int.parse(digits[9]) ||
        checkDigit(10) != int.parse(digits[10])) {
      return 'Digite um CPF válido.';
    }
    return null;
  }

  static String? phone(String? value) {
    final requiredError = required(value, 'o celular');
    if (requiredError != null) return requiredError;
    final length = digitsOnly(value!).length;
    return length == 10 || length == 11 ? null : 'Digite um celular válido.';
  }

  static String? password(String? value) {
    final requiredError = required(value, 'a senha');
    if (requiredError != null) return requiredError;
    final password = value!;
    if (password.length < 8 ||
        !RegExp('[A-Z]').hasMatch(password) ||
        !RegExp('[0-9]').hasMatch(password)) {
      return 'Use 8 caracteres, uma maiúscula e um número.';
    }
    return null;
  }

  static String? pixKey(String? value) {
    final requiredError = required(value, 'a chave Pix');
    if (requiredError != null) return requiredError;
    final key = value!.trim();
    final digits = digitsOnly(key);
    final isEmail = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(key);
    final isCpf = digits.length == 11 && cpf(key) == null;
    final isPhone = key.startsWith('+') && digits.length >= 12;
    final isRandom = RegExp(
      r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[1-5][0-9a-fA-F]{3}-[89abAB][0-9a-fA-F]{3}-[0-9a-fA-F]{12}$',
    ).hasMatch(key);
    return isEmail || isCpf || isPhone || isRandom
        ? null
        : 'Digite uma chave Pix válida.';
  }
}
