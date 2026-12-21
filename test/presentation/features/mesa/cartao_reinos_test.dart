import 'package:dungeon_forge/presentation/features/mesa/cartao_reinos.dart';
import 'package:dungeon_forge/services/mesa/reinos.dart';
import 'package:dungeon_forge/utils/dice_roller.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../utils/scripted_dice.dart';
import 'abrir_cartao.dart';

void main() {
  for (final tamanho in tamanhosDeTela) {
    testWidgets('reino e assentamento rolam sem erro em $tamanho', (
      tester,
    ) async {
      await abrirCartao(
        tester,
        tamanho,
        CartaoReino(dados: DiceRoller.withSeed(8)),
      );
      for (var i = 0; i < 5; i++) {
        await tocar(tester, 'Rolar reino');
        await tocar(tester, 'Só um assentamento');
      }
      await tocar(tester, 'Rolar reino');
      expect(find.text('Assentamento 1'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('mercados e feira sem erro em $tamanho', (tester) async {
      await abrirCartao(
        tester,
        tamanho,
        // Três mercados com 1d10 = 1 (resultado 11) e a feira com 2.
        CartaoDistritoComercial(dados: ScriptedDice([1, 1, 1, 2])),
      );
      expect(find.text('Procurar na feira'), findsNothing);
      for (final m in TamanhoDoMercado.values) {
        await escolher<TamanhoDoMercado>(tester, m.rotulo);
        await tocar(tester, 'Rolar mercado');
      }
      // O mercado grande com 11 vai até o Perfumista; o Luthier falta.
      await escolher<String?>(tester, 'Luthier');
      await tocar(tester, 'Procurar na feira');
      expect(find.text('Luthier: achou'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
