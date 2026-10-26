# NoBank

Aplicativo Flutter de apoio à disciplina Desenvolvimento Mobile com Flutter.
O NoBank simula um banco digital e não realiza transações financeiras reais.
A sessão local é didática e não representa autenticação bancária.

## Ambiente

Referência: Flutter 3.44.9 e Dart 3.12.2. Preserve o lockfile.
A base inclui Web, Android e a estrutura inicial de iOS.
O build iOS requer macOS e Xcode; schemes e assinatura são configurados no Mac.

## Execução Web

Inicie a API em um terminal:

```text
dart run tool/mock_api_server.dart
```

Em outro terminal:

```text
flutter pub get
flutter run -d chrome --dart-define-from-file=config/dev_web.json
```

Os parâmetros `?scenario=offline`, `?scenario=error`, `?scenario=slow` e
`?scenario=empty` só são considerados com ENABLE_TEST_SCENARIOS=true.

## Android

```text
flutter run -d ID_DO_DISPOSITIVO --flavor dev --dart-define-from-file=config/dev_android.json
```

O arquivo dev_android.json aponta para o computador pelo endereço 10.0.2.2
no emulador padrão. Para aparelho físico, defina uma configuração local apropriada.
A exceção de HTTP está limitada aos hosts locais da variante dev.

Copie os modelos homolog.example.json e prod.example.json para nomes .local.json
e substitua os endereços .invalid por endpoints HTTPS da API simulada.
Os ambientes usam namespaces diferentes de preferências e boxes de cache.
A primeira execução não migra os dados do formato anterior.

Antes de release, preencha android/key.properties a partir do modelo declarado,
proteja o keystore fora do repositório e defina nobankApplicationId em
android/gradle.properties com um identificador sob seu controle.
O valor com.example.nobank_app é inicial e o release prod o recusa.

```text
flutter build apk --release --flavor homolog --dart-define-from-file=config/homolog.local.json
flutter build appbundle --release --flavor prod --dart-define-from-file=config/prod.local.json
```

Confira instalação, atualização, fluxos e acessibilidade no aparelho.
O ícone padrão gerado é temporário e aguarda definição visual para distribuição.

## Observabilidade e notificações

A coleta externa fica desativada. Habilitar ENABLE_TELEMETRY antes de instalar
os módulos do laboratório produz erro explícito de configuração.
Os contratos locais usam eventos enumerados sem parâmetros de transação.
SafeTelemetry impede que a falha do serviço de coleta altere o fluxo principal.

A central interna continua disponível. O adaptador do sistema é Web; a base
nativa mantém o serviço silencioso até a instalação e a validação do laboratório
de flutter_local_notifications. Firebase e notificações nativas são integrações
condicionadas descritas no conteúdo e não estão instaladas nesta base.
Nenhuma tela de privacidade ou composição nova de ícone foi aplicada.

## Verificações

```text
dart format --output=none --set-exit-if-changed .
flutter analyze
flutter test
flutter build web --release --dart-define-from-file=config/dev_web.json
```

Compilação, testes, execução e revisão visual são evidências diferentes.
Registre separadamente seus resultados e as dependências ainda não validadas.
