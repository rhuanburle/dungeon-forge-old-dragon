import 'package:dungeon_forge/presentation/features/mesa/cartao_doencas_e_venenos.dart';
import 'package:dungeon_forge/services/mesa/doencas_e_venenos.dart';
import 'package:dungeon_forge/utils/dice_roller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'abrir_cartao.dart';

Future<void> _superdose(WidgetTester tester) async {
  await tester.ensureVisible(find.byType(Switch));
  await tester.tap(find.byType(Switch));
  await tester.pumpAndSettle();
}

void main() {
  for (final tamanho in tamanhosDeTela) {
    testWidgets('cada doença rola sem erro em $tamanho', (tester) async {
      await abrirCartao(
        tester,
        tamanho,
        CartaoDoencas(dados: DiceRoller.withSeed(4)),
      );
      for (final d in Doenca.values) {
        await escolher<Doenca>(tester, d.rotulo);
        await tocar(tester, 'Rolar contágio');
        expect(find.textContaining('${d.rotulo}: '), findsOneWidget);
      }
      expect(tester.takeException(), isNull);
    });

    testWidgets('cada veneno rola sem erro em $tamanho', (tester) async {
      await abrirCartao(
        tester,
        tamanho,
        CartaoVenenos(dados: DiceRoller.withSeed(4)),
      );
      for (final v in Veneno.values) {
        await escolher<Veneno>(tester, v.rotulo);
        await tocar(tester, 'Envenenar');
        if (v.preparado) {
          await _superdose(tester);
          await tocar(tester, 'Envenenar');
          await tocar(tester, 'Preparar uma dose');
          expect(find.textContaining('Superdose: '), findsOneWidget);
          await _superdose(tester);
        }
      }
      expect(tester.takeException(), isNull);
    });
  }
}
