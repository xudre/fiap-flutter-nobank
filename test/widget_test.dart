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

  testWidgets('mantém a navegação inferior em uma janela larga', (
    tester,
  ) async {
    await setViewport(tester, size: const Size(1200, 900));
    await tester.pumpWidget(const NoBankApp());

    expect(find.byType(BottomNavigationBar), findsOneWidget);
    expect(find.text('Boa tarde, Marina'), findsOneWidget);
    expect(find.text('Meu cartão'), findsOneWidget);
  });

  testWidgets('permite ocultar e exibir o saldo', (tester) async {
    await setViewport(tester, size: const Size(430, 1000));
    await tester.pumpWidget(const NoBankApp());

    expect(find.byType(BottomNavigationBar), findsOneWidget);
    expect(
      find.bySemanticsLabel('Saldo disponível de R\$ 6.532,17'),
      findsOneWidget,
    );

    await tester.tap(find.byTooltip('Ocultar saldo'));
    await tester.pump();

    expect(find.text('R\$ ••••••'), findsOneWidget);
    expect(find.byTooltip('Exibir saldo'), findsOneWidget);
  });

  testWidgets('protege e revela os dados demonstrativos do cartão', (
    tester,
  ) async {
    await setViewport(tester, size: const Size(430, 1100));
    await tester.pumpWidget(const NoBankApp());

    expect(find.text('•••• •••• •••• 4519'), findsOneWidget);

    await tester.tap(find.byTooltip('Exibir dados do cartão'));
    await tester.pump();

    expect(find.text('5421 8204 7346 4519'), findsOneWidget);
    expect(find.byTooltip('Ocultar dados do cartão'), findsOneWidget);
  });

  testWidgets('abre o extrato pelo card de saldo', (tester) async {
    await setViewport(tester, size: const Size(430, 1000));
    await tester.pumpWidget(const NoBankApp());

    await tester.tap(find.text('Ver extrato →'));
    await tester.pump();

    expect(find.text('Movimentações recentes da conta.'), findsOneWidget);
    expect(find.text('Farmácia Central'), findsOneWidget);
  });

  testWidgets('alterna entre os temas claro e escuro', (tester) async {
    await setViewport(tester, size: const Size(430, 1000));
    await tester.pumpWidget(const NoBankApp());

    final lightMaterial = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(lightMaterial.themeMode, ThemeMode.light);

    await tester.tap(find.byTooltip('Usar tema escuro'));
    await tester.pump();

    final darkMaterial = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(darkMaterial.themeMode, ThemeMode.dark);
  });

  testWidgets('atende às diretrizes automatizadas de acessibilidade', (
    tester,
  ) async {
    await setViewport(tester, size: const Size(430, 1100));
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(const NoBankApp());

    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    await expectLater(tester, meetsGuideline(textContrastGuideline));
    semantics.dispose();
  });

  testWidgets('mantém a Home utilizável com texto ampliado', (tester) async {
    await setViewport(tester, size: const Size(430, 1500));
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await tester.pumpWidget(const NoBankApp());

    expect(find.text('Boa tarde, Marina'), findsOneWidget);
    expect(find.text('Cartões'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
