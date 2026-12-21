import 'package:dungeon_forge/presentation/features/mesa/cartao_contratar_ajudantes.dart';
import 'package:dungeon_forge/utils/dice_roller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'abrir_cartao.dart';

void main() {
  for (final tamanho in tamanhosDeTela) {
    testWidgets('contrata, passa as noites e dispensa em $tamanho', (
      tester,
    ) async {
      await abrirCartao(
        tester,
        tamanho,
        CartaoContratarAjudantes(dados: DiceRoller.withSeed(2)),
      );
      // Carisma 10: contrata só um (LB1 p.78).
      await tocar(tester, 'Contratar ajudante');
      expect(find.text('Contratar ajudante'), findsNothing);
      expect(find.textContaining('2 PP por semana'), findsOneWidget);
      // Carisma 13: até dois.
      for (var i = 0; i < 3; i++) {
        await tester.ensureVisible(find.byTooltip('Mais Carisma'));
        await tester.tap(find.byTooltip('Mais Carisma'));
        await tester.pump();
      }
      await tocar(tester, 'Contratar ajudante');
      for (var i = 0; i < 4; i++) {
        if (find.text('Fim do dia').evaluate().isEmpty) break;
        await tocar(tester, 'Fim do dia');
      }
      expect(find.textContaining(RegExp(r'^Fim do dia \d')), findsOneWidget);
      await tocar(tester, 'Parte do aprendiz');
      expect(find.textContaining('Parte do aprendiz:'), findsOneWidget);
      await tocar(tester, 'Dispensar todos');
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('Carisma 8 ou menos não contrata', (tester) async {
    await abrirCartao(
      tester,
      const Size(1400, 1000),
      const CartaoContratarAjudantes(),
    );
    for (var i = 0; i < 2; i++) {
      await tester.tap(find.byTooltip('Menos Carisma'));
      await tester.pump();
    }
    expect(find.text('Contratar ajudante'), findsNothing);
    expect(find.textContaining('ninguém aceita'), findsOneWidget);
  });
}
