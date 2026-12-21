import 'package:dungeon_forge/presentation/features/mesa/cartao_viagem_por_agua.dart';
import 'package:dungeon_forge/services/mesa/viagem.dart';
import 'package:dungeon_forge/utils/dice_roller.dart';
import 'package:flutter_test/flutter_test.dart';

import 'abrir_cartao.dart';

void main() {
  for (final tamanho in tamanhosDeTela) {
    testWidgets('cada embarcação e cada água rolam sem erro em $tamanho', (
      tester,
    ) async {
      await abrirCartao(
        tester,
        tamanho,
        CartaoViagemPorAgua(dados: DiceRoller.withSeed(7)),
      );
      for (final a in Aguas.values) {
        await escolher<Aguas>(tester, a.rotulo);
        for (final e in Embarcacao.values) {
          await escolher<Embarcacao>(tester, e.rotulo);
          for (var i = 0; i < 3; i++) {
            await tocar(tester, 'Rolar o dia');
          }
        }
      }
      // A trirreme tem dois movimentos.
      expect(find.text('MV 27'), findsOneWidget);
      await escolher<int>(tester, 'MV 54');
      await tocar(tester, 'Rolar o dia');
      expect(find.textContaining(RegExp(r'^Em \d+ dias')), findsOneWidget);
      await tocar(tester, 'Recomeçar');
      expect(find.textContaining('Dia 1'), findsNothing);
      expect(tester.takeException(), isNull);
    });
  }
}
