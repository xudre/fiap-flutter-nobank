# NoBank

Aplicativo Flutter de apoio à disciplina Desenvolvimento Mobile com Flutter.
O NoBank simula a interface de um banco digital e não realiza transações
financeiras reais.

## Pré-requisitos

- Flutter 3.44.9 ou versão compatível
- Google Chrome ou Microsoft Edge

## Execução no navegador

```text
flutter pub get
flutter run -d chrome
```

Nesta etapa do curso, o projeto contém apenas a plataforma web. A geração das
estruturas para Android e iOS será tratada no capítulo 8.

## Verificações

```text
dart format --output=none --set-exit-if-changed .
flutter analyze
flutter test
```
