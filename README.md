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
Na Web, use a consulta antes do fragmento da rota, por exemplo
`/?scenario=offline#/home`. Carregue a Home sem o parâmetro primeiro
para conferir a faixa de dados salvos. Uma sessão nova sem cache mostra
a opção de tentar novamente.

## Android

```text
flutter run -d ID_DO_DISPOSITIVO --flavor dev --dart-define-from-file=config/dev_android.json
```

O arquivo dev_android.json aponta para o computador pelo endereço 10.0.2.2
no emulador padrão. Para aparelho físico, defina uma configuração local apropriada.
A exceção de HTTP está limitada aos hosts locais da variante dev.

Para uma infraestrutura HTTPS autorizada, copie os modelos homolog.example.json e prod.example.json para nomes .local.json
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
A cédula da abertura foi adaptada para os recursos Android e iOS.
Confira a abertura e os ícones em cada plataforma. A estrutura iOS ainda
precisa de validação no Xcode.

## Observabilidade e notificações

A coleta externa fica desativada. Habilitar ENABLE_TELEMETRY antes de instalar
os módulos do laboratório produz erro explícito de configuração.
Os contratos locais usam eventos enumerados sem parâmetros de transação.
SafeTelemetry impede que a falha do serviço de coleta altere o fluxo principal.

O adaptador usa o navegador na Web e flutter_local_notifications no
Android e no iOS. A central interna mantém o registro mesmo sem permissão.
No Android, res/raw/nobank_keep.xml preserva o recurso ic_notification
no release. Confira a entrega de um Pix com e sem autorização do sistema.

Para observar apenas nomes de eventos e categorias fixas de falha em dev,
acrescente `--dart-define=TRACE_LOCAL=true` ao comando de execução e mantenha
ENABLE_TELEMETRY=false. O projeto não inclui o SDK do Firebase.

## Ensaio local com assinatura de teste

Após configurar android/key.properties com uma chave de ensaio externa,
gere os artefatos dev com o mesmo arquivo de configuração do emulador.

```text
flutter build apk --release --flavor dev --dart-define-from-file=config/dev_android.json
flutter build appbundle --release --flavor dev --dart-define-from-file=config/dev_android.json
```

Use um aparelho de teste separado se a instalação existente tiver outra
assinatura. Os artefatos dev dependem do servidor local.

## Verificações

```text
dart format --output=none --set-exit-if-changed .
flutter analyze
flutter test
flutter build web --release --dart-define-from-file=config/dev_web.json
```

Compilação, testes, execução e revisão visual são evidências diferentes.
Registre separadamente seus resultados e as dependências ainda não validadas.
