// Cartões do Livro III na seção Encontros: especializações (Apêndice X,
// pp. 202–204) e monstro pelas listas do Apêndice XIV (pp. 220–227).

import 'package:dungeon_forge/presentation/features/encounters/encounters_page.dart';
import 'package:dungeon_forge/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> _abrir(WidgetTester tester, Size tamanho) async {
  tester.view.physicalSize = tamanho;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light,
      home: const Scaffold(body: EncountersPage()),
    ),
  );
  await tester.pump();
}

Future<void> _tocar(WidgetTester tester, Finder f) async {
  await tester.ensureVisible(f.first);
  await tester.tap(f.first);
  await tester.pumpAndSettle();
}

Future<void> _escolher(WidgetTester tester, String campo, String opcao) async {
  await _tocar(tester, find.widgetWithText(InputDecorator, campo));
  await tester.tap(find.text(opcao).last);
  await tester.pumpAndSettle();
}

void main() {
  for (final tamanho in const [Size(1400, 1000), Size(420, 900)]) {
    testWidgets('especialização aplica e sorteia sem erro em $tamanho', (
      tester,
    ) async {
      await _abrir(tester, tamanho);
      expect(find.text('Especialização de monstro'), findsOneWidget);
      for (var i = 0; i < 4; i++) {
        await _tocar(tester, find.byTooltip('Mais DV'));
      }
      expect(find.text('DV do monstro: 5'), findsOneWidget);
      await _tocar(tester, find.text('Aplicar'));
      // Brutal, a que o cartão abre: 5 DV viram 8.
      expect(find.text('5 → 8'), findsOneWidget);
      await _escolher(tester, 'Especialização', 'Gigante, p. 203');
      await _tocar(tester, find.byTooltip('Mais categorias'));
      await _tocar(tester, find.text('Aplicar'));
      expect(find.text('5 → 13'), findsOneWidget);
      for (var i = 0; i < 12; i++) {
        await _tocar(tester, find.text('Sortear especialização'));
      }
      // A fonte do cartão e a linha Ficha do resultado.
      expect(
        find.textContaining('Livro III, Apêndice X, p. 20'),
        findsNWidgets(2),
      );
      expect(tester.takeException(), isNull);
    });
  }

  for (final tamanho in const [Size(1400, 1000), Size(420, 900)]) {
    testWidgets('seletor de monstro sorteia e lista sem erro em $tamanho', (
      tester,
    ) async {
      await _abrir(tester, tamanho);
      for (var i = 0; i < 5; i++) {
        await _tocar(tester, find.text('Sortear monstro'));
      }
      expect(find.textContaining('(Todos)'), findsOneWidget);
      await _escolher(tester, 'Habitat', 'Florestas');
      expect(find.text('Incluir os da lista "Qualquer"'), findsOneWidget);
      await _escolher(tester, 'Conceito', 'Gosma');
      await _tocar(tester, find.text('Listar os que servem'));
      // Nenhuma gosma vive nas florestas nem na lista "Qualquer".
      expect(find.text('Nenhum monstro'), findsOneWidget);
      await _escolher(tester, 'Habitat', 'Subterrâneo');
      await _tocar(tester, find.text('Listar os que servem'));
      expect(find.text('4 monstros'), findsOneWidget);
      expect(find.text('Cubo Gelatinoso (p. 37)'), findsOneWidget);
      await _escolher(tester, 'Dados de Vida', '4 DV');
      await _tocar(tester, find.text('Sortear monstro'));
      expect(find.text('Livro III, p. 37'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
