import 'package:dungeon_forge/services/solo_dragon/solo_dragon_service.dart';
import 'package:flutter_test/flutter_test.dart';

import '../utils/scripted_dice.dart';

void main() {
  group('Dados do Solo Dragon', () {
    test('um dado só rola os d6 e a gema do LB1', () {
      // Linha 4 (Gemas): 1 em 1d6 acha; 2d6 12 é Joia; 3 não é bruta; 2 não
      // está danificada.
      final dados = ScriptedDice([1, 12, 3, 2]);
      final r = SoloDragonService(dados: dados).resolveTreasure(4);
      expect(r.checks.single.reward, 'Gema joia (1.000 PO)');
      expect(dados.calls, ['1d6', '2d6', '1d6', '1d6']);
      expect(dados.remaining, 0);
    });

    test('o dado do LB1 pode vir à parte', () {
      final lb1 = ScriptedDice([2, 1, 1]);
      final r = SoloDragonService.scripted([
        1,
      ], lb1Dice: lb1).resolveTreasure(4);
      expect(
        r.checks.single.reward,
        'Gema preciosa bruta e danificada (187,5 PO)',
      );
      expect(lb1.remaining, 0);
    });

    test('d3 sai de um d6, com ajuste depois', () {
      expect(SoloDragonService.scripted([4]).rollDice('1d3+1'), 3);
      expect(SoloDragonService.scripted([6, 1, 2]).rollDice('3d6'), 9);
      expect(
        () => SoloDragonService.scripted([1]).rollDice('1d4'),
        throwsArgumentError,
      );
    });

    test('o dado do texto vira o número e a rolagem', () {
      final (texto, rolagem) = SoloDragonService.scripted([
        5,
      ]).resolveDiceInText('1d3 caixões abertos');
      expect(texto, '3 caixões abertos');
      expect(rolagem, '1d3: 3');
      expect(SoloDragonService.scripted([]).resolveDiceInText('Nada a rolar'), (
        'Nada a rolar',
        null,
      ));
    });
  });
}
