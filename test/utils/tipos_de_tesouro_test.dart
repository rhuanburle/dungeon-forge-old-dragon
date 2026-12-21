// test/utils/tipos_de_tesouro_test.dart
//
// Tabela 9.5 – Tesouros (LB1 pp. 154-155) e Tabela 9.6 – Equipamentos em
// Tesouros (p. 156).

import 'package:test/test.dart';
import 'package:dungeon_forge/utils/dice_roller.dart';
import 'package:dungeon_forge/utils/tipos_de_tesouro.dart';

import 'scripted_dice.dart';

void main() {
  group('TiposDeTesouro.rapido', () {
    test('coluna Tesouro Rápido', () {
      expect(TiposDeTesouro.rapido('A'), '12.000 PO');
      expect(TiposDeTesouro.rapido('K'), '15 PO');
      expect(TiposDeTesouro.rapido('P'), '1 PP');
      expect(TiposDeTesouro.rapido('V'), '175 PO');
    });

    test('N e O não têm tesouro rápido', () {
      expect(TiposDeTesouro.rapido('N'), isNull);
      expect(TiposDeTesouro.rapido('O'), isNull);
    });

    test('letra fora da tabela é erro', () {
      expect(() => TiposDeTesouro.rapido('W'), throwsArgumentError);
    });
  });

  group('TiposDeTesouro.sortear', () {
    test('P: 3d8 PC, sem chance', () {
      final dice = ScriptedDice([13]);
      expect(TiposDeTesouro.sortear('P', dice: dice), '13 PC');
      expect(dice.calls, ['3d8']);
    });

    test('Q: 3d6 PP', () {
      expect(TiposDeTesouro.sortear('Q', dice: ScriptedDice([9])), '9 PP');
    });

    test('K: 1 em 1d6 de 1d2 × 1.000 PP; falhou, nenhum tesouro', () {
      expect(TiposDeTesouro.sortear('K', dice: ScriptedDice([2])), 'Nenhum');
      expect(
        TiposDeTesouro.sortear('K', dice: ScriptedDice([1, 2])),
        '2.000 PP',
      );
    });

    test('vezes: soma o tesouro de cada criatura', () {
      // 3 Kobolds, tipo P: 3d8 PC cada.
      final dice = ScriptedDice([10, 12, 3]);
      expect(TiposDeTesouro.sortear('P', vezes: 3, dice: dice), '25 PC');
    });

    test('"Tx2" rola duas vezes', () {
      // T: 1d6 × 5 PO; equipamento 1-2 em 1d6 (falha nas duas).
      final dice = ScriptedDice([4, 6, 1, 5]);
      expect(TiposDeTesouro.sortear('Tx2', dice: dice), '25 PO');
    });

    test('"B+C" e "Ux2, Fx2" juntam os tipos', () {
      // B: tudo falha (6 nas seis chances). C: tudo falha (6 nas cinco).
      final dice = ScriptedDice([6, 6, 6, 6, 6, 6, 6, 6, 6, 6, 6]);
      expect(TiposDeTesouro.sortear('B+C', dice: dice), 'Nenhum');
      expect(dice.remaining, 0);
      // U: seis chances de 1 em 1d6 (falham); F: cinco chances (falham).
      final outro = ScriptedDice(List.filled(6 * 2 + 5 * 2, 6));
      expect(TiposDeTesouro.sortear('Ux2, Fx2', dice: outro), 'Nenhum');
      expect(outro.remaining, 0);
    });

    test('R: equipamento pela Tabela 9.6', () {
      // 1d6 PO = 3; equipamento 1-2 em 1d6 = 1; 1 equipamento:
      // tipo 2d6 = 7 (Comum), item 2d6 = 7 (Tochas (1d4)), 1d4 = 2.
      final dice = ScriptedDice([3, 1, 7, 7, 2]);
      expect(
        TiposDeTesouro.sortear('R', dice: dice),
        '3 PO + Equipamento: Tochas (2)',
      );
    });

    test('N: 1-2 em 1d6 de 2d4 poções', () {
      // Chance 2; 2d4 = 2; duas poções: 1d100 = 1 e 1d100 = 100.
      final dice = ScriptedDice([2, 2, 1, 100]);
      final r = TiposDeTesouro.sortear('N', dice: dice);
      expect(r, startsWith('Itens mágicos: '));
      expect(r.split(', '), hasLength(2));
    });

    test('G: itens mágicos em 1-2 em 1d6 (LB1 p.154)', () {
      // PO, gemas e objetos falham no 6; o 2 ainda traz 4 Qualquer + 1 Pergaminho.
      final dice = ScriptedDice([6, 6, 6, 2], depois: DiceRoller.withSeed(1));
      final r = TiposDeTesouro.sortear('G', dice: dice);
      expect(r, startsWith('Itens mágicos: '));
    });

    test('letra desconhecida é erro', () {
      expect(() => TiposDeTesouro.sortear('W'), throwsFormatException);
      expect(() => TiposDeTesouro.sortear(''), throwsFormatException);
    });

    test('todos os tipos rolam sem erro', () {
      for (final l in TiposDeTesouro.letras) {
        for (var s = 0; s < 30; s++) {
          expect(
            TiposDeTesouro.sortear(l, dice: DiceRoller.withSeed(s)),
            isNotEmpty,
          );
        }
      }
    });

    test('ordem das peças: PO, PP, PC, gemas, objetos, itens', () {
      // A com todas as chances acertando (1): 2d6 × 1.000 PO = 2,
      // 1d6 × 1.000 PP = 1, 1d6 × 1.000 PC = 1, 6d6 gemas = 6,
      // 6d6 objetos = 6, 3 itens quaisquer.
      final r = TiposDeTesouro.sortear(
        'A',
        dice: ScriptedDice([
          1,
          2,
          1,
          1,
          1,
          1,
          1,
          6,
          1,
          6,
          1,
        ], depois: DiceRoller.withSeed(1)),
      );
      expect(r, startsWith('2.000 PO + 1.000 PP + 1.000 PC + 6 Gemas: '));
      expect(r, contains(' + 6 Objetos de Valor: '));
      expect(r, contains(' + Itens mágicos: '));
    });
  });

  group('Tabela 9.6', () {
    test('2d6 no tipo, depois 2d6 na coluna', () {
      expect(TiposDeTesouro.equipamento(ScriptedDice([2, 2])), 'Porta Mapas');
      expect(TiposDeTesouro.equipamento(ScriptedDice([12, 12])), 'Rede');
      expect(
        TiposDeTesouro.equipamento(ScriptedDice([9, 12])),
        'Ferramenta de Ladrão',
      );
      expect(
        TiposDeTesouro.equipamento(ScriptedDice([10, 6])),
        'Pá ou Picareta',
      );
    });

    test('quantidade entre parênteses é rolada', () {
      expect(
        TiposDeTesouro.equipamento(ScriptedDice([5, 2, 4])),
        'Aljava (4 flechas)',
      );
      expect(
        TiposDeTesouro.equipamento(ScriptedDice([6, 6])),
        'Corda de Cânhamo (15m)',
      );
    });
  });
}
