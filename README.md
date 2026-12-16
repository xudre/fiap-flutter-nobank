# NoBank · Desenvolvimento Mobile com Flutter

Aplicativo de apoio à disciplina da FIAP. O NoBank simula um banco digital.
Use apenas dados fictícios. A sessão é local e as operações de Pix são simuladas.

## Qual branch abrir?

Cada branch `capitulo-NN` contém o **resultado final** daquele capítulo.
A `main` reúne o aplicativo completo do capítulo 8 e este guia.

| Capítulo | Branch | O que você encontra | Como executar |
| --- | --- | --- | --- |
| 4 · Widgets, layout e responsividade | `capitulo-04` | Home, Extrato, temas e componentes responsivos | [Web](#web-4-e-5) |
| 5 · Navegação, formulários e gerenciamento de estado | `capitulo-05` | Cadastro, login, rotas protegidas, validações e fluxo do Pix | [Web](#web-4-e-5) |
| 6 · Integração com dados | `capitulo-06` | API REST local, persistência, cache e comprovantes por identificador | [Web com API local](#web-6-e-7) |
| 7 · Arquitetura, testes e otimizações | `capitulo-07` | Regras de negócio, testes de integração, busca no Extrato, notificações e cartão persistente | [Web com API local](#web-6-e-7) |
| 8 · Build, release e publicação nas lojas | `capitulo-08` | Ambientes, notificações nativas, assinatura, builds e observabilidade | [Web](#web-8) ou [Android](#android) |

**Para construir o projeto**, comece o capítulo 4 com a criação do aplicativo
descrita no material. Do capítulo 5 em diante, parta do resultado do capítulo
anterior. Por exemplo, para acompanhar a construção do capítulo 7, comece em
`capitulo-06`. Para comparar sua solução com o resultado esperado, abra `capitulo-07`.

## Como obter o código

### Pelo GitHub

1. Abra o seletor de branches acima da lista de arquivos e escolha a branch na tabela.
2. Para baixar só essa versão, selecione **Code → Download ZIP** e extraia o arquivo.
3. Abra no VS Code a pasta que contém `pubspec.yaml`. Para consultar outra versão sem substituir seu trabalho, extraia o novo ZIP em outra pasta.

### Pelo Git

No GitHub, abra **Code → HTTPS** e copie a URL. No primeiro comando, substitua
`URL_DO_REPOSITORIO` pelo endereço copiado. O exemplo abre o resultado do capítulo 7.

```bash
git clone URL_DO_REPOSITORIO nobank_app
cd nobank_app
git branch -a
git switch capitulo-07
```

Se já tiver clonado o repositório, execute `git fetch origin` na pasta do projeto
e use `git switch capitulo-07` com o nome desejado. Confira a branch atual com
`git branch --show-current`. Para voltar à versão completa, use `git switch main`.

Para desenvolver sua própria solução do capítulo 7 em uma branch separada,
use o comando abaixo após clonar o repositório.

```bash
git switch -c meu-capitulo-07 origin/capitulo-06
```

Antes de trocar de branch, encerre o app e a API, confira `git status` e salve
as alterações que quiser manter. Execute `flutter pub get` após cada troca.

## Preparação

O ambiente de referência usa Flutter 3.44.9, Dart 3.12.2 e Google Chrome.
Na raiz do projeto, confira a instalação e obtenha as dependências.
Preserve o arquivo `pubspec.lock` da branch selecionada.

```bash
flutter --version
flutter doctor
flutter pub get
```

### Web 4 e 5

Use um terminal. O capítulo 4 abre a Home e o capítulo 5 começa pelo login simulado.

```bash
flutter run -d chrome
```

### API local para os capítulos 6, 7 e 8

No primeiro terminal, inicie o servidor e mantenha-o aberto durante o exercício.

```bash
dart run tool/mock_api_server.dart
```

Aguarde a mensagem `NoBank mock API em http://127.0.0.1:8080`. Abra um segundo
terminal na mesma pasta e escolha o comando correspondente à sua branch.

### Web 6 e 7

```bash
flutter run -d chrome
```

### Web 8

Na `capitulo-08` e na `main`, use o arquivo de desenvolvimento Web.

```bash
flutter run -d chrome --dart-define-from-file=config/dev_web.json
```

### Como testar a consulta sem conexão

Nos capítulos 6 a 8, carregue a Home com a API ativa. Mantenha a mesma janela,
o endereço e a porta. Troque o final `/#/home` por `/?scenario=offline#/home`
e recarregue a página. O parâmetro vem **antes de `#`**. Com dados em cache,
a Home exibe o aviso de que está usando a última consulta salva.

Remova o parâmetro e recarregue a página para voltar ao fluxo normal. Você
também pode testar `error`, `slow` e `empty`. Para observar a lista vazia,
abra `/?scenario=empty#/extrato`. No capítulo 8, esses cenários dependem de
`ENABLE_TEST_SCENARIOS=true`, já definido em `config/dev_web.json`.

## Android

Use a `capitulo-08` ou a `main`. Com o SDK Android configurado, inicie o emulador
e mantenha a [API local](#api-local-para-os-capítulos-6-7-e-8) em execução.
Execute `flutter devices` e substitua `ID_DO_DISPOSITIVO` pelo ID do emulador.

```bash
flutter run -d ID_DO_DISPOSITIVO --flavor dev --dart-define-from-file=config/dev_android.json
```

O endereço `10.0.2.2` em `config/dev_android.json` permite ao emulador Android
acessar o computador. Para um aparelho físico, configure um endereço acessível
pelo dispositivo. A exceção de HTTP da variante `dev` é restrita aos hosts locais.

Confira a abertura, o ícone e a entrega do alerta após um Pix simulado.
Repita o teste com a permissão revogada e consulte a central interna.

## iOS

O capítulo 8 inclui a estrutura inicial e os recursos de abertura e instalação.
Para compilar, use macOS e Xcode. Abra `ios/Runner.xcworkspace`, configure os
schemes, identificadores e assinatura conforme o capítulo e valide no destino
escolhido. A execução no iOS ainda precisa ser verificada em um Mac.

## Testes e análise

Em qualquer branch, execute na raiz do projeto após obter as dependências.

```bash
dart format --output=none --set-exit-if-changed .
flutter analyze
flutter test
```

A partir do capítulo 7, o teste de integração em
`integration_test/pix_flow_test.dart` percorre login, Pix e comprovante.
Consulte o roteiro do capítulo 7 para configurar o ChromeDriver e executar
`flutter drive` com a fonte em memória ou a API local.

## Observabilidade e notificações no capítulo 8

A coleta externa fica desativada. Para observar nomes de eventos e categorias
fixas de falha em `dev`, acrescente `--dart-define=TRACE_LOCAL=true` ao comando
de execução e mantenha `ENABLE_TELEMETRY=false`. Os eventos não incluem parâmetros
da transação. O projeto não inclui o SDK do Firebase. Habilitar a coleta externa
antes da integração gera um erro de configuração.

O aplicativo usa a API do navegador na Web e `flutter_local_notifications`
no Android e no iOS. O arquivo `android/app/src/main/res/raw/nobank_keep.xml`
preserva o recurso `ic_notification` na otimização do release Android.

## Builds do capítulo 8

Para gerar a versão Web de desenvolvimento em modo release, execute na raiz.

```bash
flutter build web --release --dart-define-from-file=config/dev_web.json
```

### Assinatura Android para o laboratório

Para gerar os artefatos Android de release, crie uma chave de ensaio fora do
repositório. Copie `android/key.properties.example` para `android/key.properties`
e preencha a cópia local conforme o capítulo. Nunca versione chaves ou senhas.

```bash
flutter build apk --release --flavor dev --dart-define-from-file=config/dev_android.json
flutter build appbundle --release --flavor dev --dart-define-from-file=config/dev_android.json
```

Os artefatos `dev` dependem da API local. Se a instalação existente tiver outra
assinatura, use um dispositivo de teste separado para preservar os dados.

### Homologação e distribuição

Use estes comandos somente com uma infraestrutura HTTPS autorizada e assinatura
configurada. Na pasta `config/`, copie `homolog.example.json` para
`homolog.local.json` e `prod.example.json` para `prod.local.json`. Troque os
endereços `.invalid` das cópias pelos endpoints da API simulada. Cada ambiente
mantém preferências e cache próprios. A primeira execução não migra os dados
do formato anterior.

Para o release `prod`, defina `nobankApplicationId` em `android/gradle.properties`
com um identificador sob seu controle. O projeto recusa o valor de exemplo
`com.example.nobank_app` nessa variante.

```bash
flutter build apk --release --flavor homolog --dart-define-from-file=config/homolog.local.json
flutter build appbundle --release --flavor prod --dart-define-from-file=config/prod.local.json
```

Antes de distribuir, verifique a assinatura, a instalação, a atualização, a
acessibilidade e os fluxos no aparelho. Registre separadamente o que foi
compilado, executado e conferido.
