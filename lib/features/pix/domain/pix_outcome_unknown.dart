class PixOutcomeUnknown implements Exception {
  const PixOutcomeUnknown(this.cause);
  final Object cause;
  @override
  String toString() => 'O resultado da operação ainda não foi confirmado.';
}
