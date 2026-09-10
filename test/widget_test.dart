import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nobank_app/app.dart';

void main() {
  Future<void> setViewport(WidgetTester tester, {required Size size}) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
  }

  Future<void> login(WidgetTester tester) async {
    await tester.tap(find.byKey(const Key('login-submit')));
    await tester.pump(const Duration(milliseconds: 750));
    await tester.pumpAndSettle();
  }

  testWidgets('protege a área autenticada com a tela de login', (tester) async {
    await setViewport(tester, size: const Size(430, 1000));
    await tester.pumpWidget(const NoBankApp());

    expect(find.text('Bem-vinda de\nvolta ao NoBank'), findsOneWidget);
    expect(find.text('Boa tarde, Marina'), findsNothing);
  });

  testWidgets('entra e mantém a navegação inferior em janela larga', (
    tester,
  ) async {
    await setViewport(tester, size: const Size(1200, 1000));
    await tester.pumpWidget(const NoBankApp());
    await login(tester);

    expect(find.byType(BottomNavigationBar), findsOneWidget);
    expect(find.text('Boa tarde, Marina'), findsOneWidget);
    expect(find.text('Meu cartão'), findsOneWidget);
  });

  testWidgets('compartilha a preferência de ocultar saldo com o Perfil', (
    tester,
  ) async {
    await setViewport(tester, size: const Size(430, 1100));
    await tester.pumpWidget(const NoBankApp());
    await login(tester);

    expect(
      find.bySemanticsLabel('Saldo disponível de R\$ 6.532,17'),
      findsOneWidget,
    );

    await tester.tap(find.text('Perfil'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(Switch));
    await tester.pump();
    await tester.tap(find.text('Início'));
    await tester.pumpAndSettle();

    expect(find.text('R\$ ••••••'), findsOneWidget);
    expect(find.byTooltip('Exibir saldo'), findsOneWidget);
  });

  testWidgets('abre o extrato e apresenta o estado vazio na busca', (
    tester,
  ) async {
    await setViewport(tester, size: const Size(430, 1000));
    await tester.pumpWidget(const NoBankApp());
    await login(tester);

    await tester.tap(find.text('Ver extrato →'));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.enterText(
      find.byKey(const Key('transaction-search')),
      'inexistente',
    );
    await tester.pumpAndSettle();

    expect(find.text('Nenhuma transação encontrada'), findsOneWidget);
  });

  testWidgets('conclui o Pix simulado e abre o comprovante', (tester) async {
    await setViewport(tester, size: const Size(430, 1100));
    await tester.pumpWidget(const NoBankApp());
    await login(tester);

    await tester.tap(find.byTooltip('Pix'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.enterText(find.byKey(const Key('pix-amount')), '15000');
    await tester.enterText(find.byKey(const Key('pix-key')), 'joao@pix.com');
    await tester.pump();
    expect(tester.takeException(), isNull);
    await tester.tap(find.byKey(const Key('pix-continue')));
    await tester.pump();
    expect(tester.takeException(), isNull);
    await tester.pumpAndSettle();

    expect(find.text('Revisão de Pix'), findsOneWidget);
    await tester.tap(find.byKey(const Key('pix-confirm')));
    await tester.pump();
    expect(find.text('Enviando seu Pix'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 1300));
    await tester.pumpAndSettle();
    expect(find.text('Pix enviado!'), findsOneWidget);

    await tester.tap(find.text('Ver comprovante'));
    await tester.pumpAndSettle();
    expect(find.text('Comprovante Pix'), findsOneWidget);
    expect(find.text('PIX-20261024-1432-0150'), findsOneWidget);
  });

  testWidgets('apresenta falha sem débito e permite tentar novamente', (
    tester,
  ) async {
    await setViewport(tester, size: const Size(430, 1100));
    await tester.pumpWidget(const NoBankApp());
    await login(tester);

    await tester.tap(find.byTooltip('Pix'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('pix-amount')), '15000');
    await tester.enterText(find.byKey(const Key('pix-key')), 'falha@pix.com');
    await tester.tap(find.byKey(const Key('pix-continue')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('pix-confirm')));
    await tester.pump(const Duration(milliseconds: 1300));
    await tester.pumpAndSettle();

    expect(find.text('Pix não enviado'), findsOneWidget);
    expect(
      find.text('Nenhum valor foi debitado da sua conta.'),
      findsOneWidget,
    );
  });

  testWidgets('logout impede retorno à área protegida', (tester) async {
    await setViewport(tester, size: const Size(430, 1000));
    await tester.pumpWidget(const NoBankApp());
    await login(tester);

    await tester.tap(find.text('Perfil'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('logout-button')));
    await tester.pumpAndSettle();

    expect(find.text('Bem-vinda de\nvolta ao NoBank'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Boa tarde, Marina'), findsNothing);
  });

  testWidgets('mantém a Home utilizável com texto ampliado', (tester) async {
    await setViewport(tester, size: const Size(430, 1700));
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpWidget(const NoBankApp());
    await login(tester);

    expect(find.text('Boa tarde, Marina'), findsOneWidget);
    expect(find.text('Cartões'), findsWidgets);
    expect(tester.takeException(), isNull);
  });
}
