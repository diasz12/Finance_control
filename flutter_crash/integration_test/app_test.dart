import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:flutter_crash/main.dart' as app;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('Finance Control App Test', () {
    testWidgets('Complete expense flow test', (tester) async {
      app.main();
      await tester.pumpAndSettle();

      // Verify app is loaded
      expect(find.text('Finance Control'), findsOneWidget);
      expect(find.text('Gerencie suas finanças de forma simples'), findsOneWidget);

      // Tap on "Controle Financeiro" button
      await tester.tap(find.text('Controle Financeiro'));
      await tester.pumpAndSettle();

      // Verify we're in the finance control page
      expect(find.text('Controle Financeiro'), findsOneWidget);
      expect(find.text('Nova Despesa'), findsOneWidget);
      expect(find.text('Histórico'), findsOneWidget);

      // Tap on "Nova Despesa" tab
      await tester.tap(find.text('Nova Despesa'));
      await tester.pumpAndSettle();

      // Fill in the expense form
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Valor Gasto'),
        '100.00',
      );
      await tester.pumpAndSettle();

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Descrição do Gasto'),
        'Teste TestLab',
      );
      await tester.pumpAndSettle();

      // Select category
      await tester.tap(find.text('Selecione uma categoria'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Alimentação'));
      await tester.pumpAndSettle();

      // Save the expense
      await tester.tap(find.text('Salvar Despesa'));
      await tester.pumpAndSettle();

      // Verify success dialog appears
      expect(find.text('Despesa Salva'), findsOneWidget);
      expect(find.text('Teste TestLab'), findsOneWidget);
      expect(find.text('R\$ 100.00'), findsOneWidget);

      // Tap OK to close dialog
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();

      // Switch to history tab
      await tester.tap(find.text('Histórico'));
      await tester.pumpAndSettle();

      // Verify expense appears in history
      expect(find.text('Teste TestLab'), findsOneWidget);
      expect(find.text('R\$ 100.00'), findsOneWidget);
    });

    testWidgets('Crash test for Crashlytics', (tester) async {
      app.main();
      await tester.pumpAndSettle();

      // Tap on "Teste Crashlytics" button
      await tester.tap(find.text('Teste Crashlytics'));
      await tester.pumpAndSettle();

      // Verify crash dialog appears
      expect(find.text('Confirmar Crash'), findsOneWidget);
      expect(
        find.text('Isso irá forçar um crash no app para testar o Crashlytics. Deseja continuar?'),
        findsOneWidget,
      );

      // Tap "Forçar Crash" button
      await tester.tap(find.text('Forçar Crash'));
      await tester.pumpAndSettle();

      // The app should crash here, which is expected for this test
    });

    testWidgets('Navigation test', (tester) async {
      app.main();
      await tester.pumpAndSettle();

      // Test navigation to finance control
      await tester.tap(find.text('Controle Financeiro'));
      await tester.pumpAndSettle();
      expect(find.text('Controle Financeiro'), findsOneWidget);

      // Test back navigation
      await tester.tap(find.byIcon(Icons.arrow_back));
      await tester.pumpAndSettle();
      expect(find.text('Finance Control'), findsOneWidget);
    });
  });
} 