import 'package:dungeon_forge/presentation/features/mesa/cartao_dominio.dart';
import 'package:dungeon_forge/presentation/features/mesa/cartao_modo_legado.dart';
import 'package:dungeon_forge/services/mesa/modo_legado.dart';
import 'package:dungeon_forge/utils/dice_roller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'abrir_cartao.dart';

void main() {
  for (final tamanho in tamanhosDeTela) {
    testWidgets('domínio: fundar, retirar, distribuir e trinta anos em '
        '$tamanho', (tester) async {
      await abrirCartao(
        tester,
        tamanho,
        CartaoDominio(dados: DiceRoller.withSeed(3)),
      );
      await tocar(tester, 'Fundar domínio');
      expect(find.textContaining('Domínio fundado'), findsOneWidget);
      await tocar(tester, 'Distribuir bens (1.000 PO, +1)');
      await tocar(tester, 'Fechar o ano');
      expect(find.textContaining('Fim do ano 1'), findsOneWidget);
      expect(find.textContaining('distribuição +1'), findsOneWidget);
      // Uma vez a cada três anos (p.131).
      expect(find.text('Distribuir bens (1.000 PO, +1)'), findsNothing);
      await tester.enterText(find.byType(TextField), '200');
      await tester.pump();
      await tocar(tester, 'Retirar');
      await tocar(tester, 'Fechar o ano');
      expect(find.textContaining('retirada −2'), findsOneWidget);
      for (var i = 0; i < 30; i++) {
        if (find.text('Vencer a revolta').evaluate().isNotEmpty) {
          await tocar(tester, 'Vencer a revolta');
          expect(find.textContaining('Reconstrução'), findsOneWidget);
        } else {
          await tocar(tester, 'Fechar o ano');
        }
      }
      await tocar(tester, 'Abandonar');
      expect(find.text('Fundar domínio'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('aventura e turnos de legado em $tamanho', (tester) async {
      await abrirCartao(
        tester,
        tamanho,
        Column(
          children: [
            CartaoAventuraDeLegado(dados: DiceRoller.withSeed(6)),
            CartaoTurnoDeLegado(dados: DiceRoller.withSeed(6)),
          ],
        ),
      );
      await tocar(tester, 'Rolar aventura');
      expect(
        find.textContaining('Falha: vence com 3 cumpridos. 0 XP'),
        findsOneWidget,
      );
      for (var i = 0; i < 3; i++) {
        await tester.ensureVisible(find.byTooltip('Mais cumpridos'));
        await tester.tap(find.byTooltip('Mais cumpridos'));
        await tester.pump();
      }
      expect(
        find.textContaining('Vitória: vence com 3 cumpridos.'),
        findsOneWidget,
      );
      expect(find.textContaining('75000 XP'), findsOneWidget);
      for (final t in TemaDoTurno.values) {
        await escolher<TemaDoTurno>(tester, '${t.rotulo} (Tabela ${t.tabela})');
        for (var i = 0; i < 3; i++) {
          await tocar(tester, 'Rolar turno');
        }
      }
      for (final s in SituacaoPessoal.values) {
        await escolher<SituacaoPessoal>(tester, s.rotulo);
        await tocar(tester, 'Rolar turno');
      }
      expect(find.textContaining('Pessoal: '), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
