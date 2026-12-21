import 'package:dungeon_forge/presentation/features/mesa/cartao_seguidores.dart';
import 'package:dungeon_forge/services/mesa/seguidores.dart';
import 'package:dungeon_forge/utils/dice_roller.dart';
import 'package:flutter_test/flutter_test.dart';

import 'abrir_cartao.dart';

void main() {
  for (final tamanho in tamanhosDeTela) {
    testWidgets('toda classe rola seguidores sem erro em $tamanho', (
      tester,
    ) async {
      await abrirCartao(
        tester,
        tamanho,
        CartaoSeguidores(dados: DiceRoller.withSeed(5)),
      );
      for (final c in ClasseDoPatrono.values) {
        await escolher<ClasseDoPatrono>(
          tester,
          '${c.rotulo} (Tabela ${c.tabela}, p. ${c.pagina})',
        );
        await tocar(tester, 'Rolar seguidores');
        expect(
          find.text('Seguidores de ${c.rotulo.toLowerCase()}'),
          findsOneWidget,
        );
      }
      expect(tester.takeException(), isNull);
    });
  }
}
