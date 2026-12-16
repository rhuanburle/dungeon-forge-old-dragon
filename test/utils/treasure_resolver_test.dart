// test/utils/treasure_resolver_test.dart
//
// Tesouros: Tabela 9.2 colunas 13-15 (LB1 p. 146), Tabela 9.3 (p. 149),
// Tabela 9.7 e 9.8 (p. 157) e Tabela A1.1 (pp. 160-161).

import 'package:test/test.dart';
import 'package:dungeon_forge/enums/table_enums.dart';
import 'package:dungeon_forge/utils/gem_resolver.dart';
import 'package:dungeon_forge/utils/magic_item_resolver.dart';
import 'package:dungeon_forge/utils/treasure_resolver.dart';
import 'package:dungeon_forge/utils/money_format.dart';
import 'package:dungeon_forge/utils/valuable_object_resolver.dart';

import 'scripted_dice.dart';

void main() {
  group('TreasureResolver.resolve', () {
    test('exemplo do livro: 200 PP e 30 PO (LB1 p. 147)', () {
      final dice = ScriptedDice([2, 3]);
      expect(
        TreasureResolver.resolve('1d6 x 100 PP + 1d6 x 10 PO', dice: dice),
        '200 PP + 30 PO',
      );
    });

    test('"1.000" é multiplicador de mil (LB1 p. 146, coluna 14)', () {
      final dice = ScriptedDice([4, 3]);
      expect(
        TreasureResolver.resolve('1d6 x 1.000 PP + 1d6 x 200 PO', dice: dice),
        '4.000 PP + 600 PO',
      );
    });

    test('1d10 x 100 PP', () {
      final dice = ScriptedDice([10]);
      expect(TreasureResolver.resolve('1d10 x 100 PP', dice: dice), '1.000 PP');
    });

    test('gemas usam a Tabela 9.8', () {
      // 1d4 = 2; gema 1: 2d6 = 2 (Preciosa), lapidação 6, dano 6;
      // gema 2: 2d6 = 12 (Joia), bruta (1 ≤ 2), danificada (1).
      final dice = ScriptedDice([2, 2, 6, 6, 12, 1, 1]);
      expect(
        TreasureResolver.resolve('1d4 Gemas', dice: dice),
        '2 Gemas: Preciosa (500 PO), Joia bruta e danificada (375 PO)',
      );
    });

    test('objetos de valor usam a Tabela 9.7', () {
      // 1d4 = 1; tipo 2d6 = 2 (Obras de Arte); objeto 2d6 = 4; valor
      // 2d6 = 7 → 700 PO; Tapeçaria Fina tem * (carga +1).
      final dice = ScriptedDice([1, 2, 4, 7]);
      expect(
        TreasureResolver.resolve('1d4 Objetos de Valor', dice: dice),
        '1 Objeto de Valor: Tapeçaria Fina (700 PO, carga +1)',
      );
    });

    test('"2 Qualquer" sorteia dois itens na coluna Todos', () {
      final dice = ScriptedDice([1, 100]);
      expect(
        TreasureResolver.resolveMagicItem(MagicItem.any2, dice: dice),
        'Espada Longa -1 Amaldiçoada (Caótica), Manoplas da Força do Ogro',
      );
    });

    test('entradas vazias', () {
      expect(TreasureResolver.resolve(''), 'Nenhum');
      expect(TreasureResolver.resolve('—'), 'Nenhum');
      expect(TreasureResolver.resolve('Nenhum Tesouro'), 'Nenhum');
    });
  });

  group('TreasureResolver.resolveByLevel (Tabela 9.3, LB1 p. 149)', () {
    test('2º-3º: PO é 1-3 em 1d6, 1d6 x 10', () {
      // PO: chance 1 (≤3), 1d6 = 6 → 60; PP 2d6 = 7 → 700; gemas 1 em 1d6
      // falha (2); objetos 1 em 1d6 falha (6); sem itens mágicos.
      final dice = ScriptedDice([1, 6, 7, 2, 6]);
      expect(
        TreasureResolver.resolveByLevel(TreasureLevel.level2to3, dice: dice),
        '60 PO + 700 PP',
      );
      expect(dice.remaining, 0);
    });

    test('1º: PO falha com 4 em 1d6; objeto de valor é 1', () {
      // PO 4 (falha); PP 1d6 = 3; gemas falha (5); objetos 1 em 1d6 = 1 →
      // 1 objeto: tipo 12 (Joias), objeto 12 (Tiara com Pedraria).
      final dice = ScriptedDice([4, 3, 5, 1, 12, 12, 2]);
      expect(
        TreasureResolver.resolveByLevel(TreasureLevel.level1, dice: dice),
        '300 PP + 1 Objeto de Valor: Tiara com Pedraria (200 PO)',
      );
      expect(dice.remaining, 0);
    });

    test('4º-5º: item mágico 1 em 1d6 sorteado na coluna Todos', () {
      // PO 1d6 = 1 → 200; PP 1d6 = 1 → 1.000; gemas 1 em 1d6 = 1, 1d6 = 1,
      // gema 7 (Decorativa); objetos falha (2); item 1 em 1d6 = 1, d100 45.
      final dice = ScriptedDice([1, 1, 1, 1, 7, 3, 2, 2, 1, 45]);
      expect(
        TreasureResolver.resolveByLevel(TreasureLevel.level4to5, dice: dice),
        '200 PO + 1.000 PP + 1 Gema: Decorativa (10 PO) + '
        'Item mágico: Poção de Cura',
      );
      expect(dice.remaining, 0);
    });

    test('10º+: gemas 1-3 em 1d6 e 1d12', () {
      final dice = ScriptedDice([
        6,
        6,
        3,
        12,
        for (int i = 0; i < 12; i++) ...[12, 6, 6],
        3,
        2,
      ]);
      final result = TreasureResolver.resolveByLevel(
        TreasureLevel.level10plus,
        dice: dice,
      );
      expect(
        result,
        '12.000 PO + 30.000 PP + 12 Gemas: 12 Joias (1.000 PO cada)',
      );
      expect(result, isNot(contains('Nenhum')));
    });

    test('fórmulas exibidas do 2º-3º', () {
      expect(TreasureLevel.level2to3.goldFormula, '1-3 em 1d6\n1d6 x 10');
    });
  });

  group('Gemas (Tabela 9.8, LB1 p. 157)', () {
    const expected = {
      2: 'Preciosa (500 PO)',
      3: 'Preciosa (500 PO)',
      4: 'Ornamental (50 PO)',
      5: 'Ornamental (50 PO)',
      6: 'Decorativa (10 PO)',
      9: 'Decorativa (10 PO)',
      10: 'Semipreciosa (100 PO)',
      11: 'Semipreciosa (100 PO)',
      12: 'Joia (1.000 PO)',
    };
    expected.forEach((roll, gem) {
      test(
        '$roll → $gem',
        () => expect(GemResolver.gemFor(roll).toString(), gem),
      );
    });
  });

  group('Estado das gemas (LB1 p. 157)', () {
    const preciosa = GemData('Preciosa', 500);
    const decorativa = GemData('Decorativa', 10);

    test('bruta perde 25%, danificada fica com 50%', () {
      expect(
        GemResolver.describe(preciosa, uncut: true),
        'Preciosa bruta (375 PO)',
      );
      expect(
        GemResolver.describe(preciosa, damaged: true),
        'Preciosa danificada (250 PO)',
      );
      expect(
        GemResolver.describe(preciosa, uncut: true, damaged: true),
        'Preciosa bruta e danificada (187,5 PO)',
      );
      expect(
        GemResolver.describe(decorativa, uncut: true),
        'Decorativa bruta (7,5 PO)',
      );
    });

    test('1-2 em 1d6 bruta, 1 em 1d6 danificada', () {
      expect(
        GemResolver.resolve(1, dice: ScriptedDice([7, 2, 2])),
        'Decorativa bruta (7,5 PO)',
      );
      expect(
        GemResolver.resolve(1, dice: ScriptedDice([7, 3, 1])),
        'Decorativa danificada (5 PO)',
      );
      expect(
        GemResolver.resolve(1, dice: ScriptedDice([7, 3, 2])),
        'Decorativa (10 PO)',
      );
    });
  });

  group('Objetos de Valor (Tabela 9.7, LB1 p. 157)', () {
    test('valor 2d6 x 100 PO e carga dos itens com *', () {
      expect(
        ValuableObjectResolver.resolve(1, dice: ScriptedDice([6, 2, 12])),
        'Peles de Animais Raros (1.200 PO, carga +1)',
      );
      expect(
        ValuableObjectResolver.resolve(1, dice: ScriptedDice([6, 4, 2])),
        'Objetos de Marfim (200 PO)',
      );
      expect(ValuableObjectResolver.heavy.length, 10);
    });

    test('coluna Tipo', () {
      expect(ValuableObjectResolver.typeFor(2), 'Obras de Arte');
      expect(ValuableObjectResolver.typeFor(5), 'Utensílios');
      expect(ValuableObjectResolver.typeFor(6), 'Mercadoria');
      expect(ValuableObjectResolver.typeFor(9), 'Mercadoria');
      expect(ValuableObjectResolver.typeFor(11), 'Louças');
      expect(ValuableObjectResolver.typeFor(12), 'Joias');
    });

    test('objetos por coluna', () {
      expect(
        ValuableObjectResolver.itemFor('Mercadoria', 2),
        'Peles de Animais Raros',
      );
      expect(
        ValuableObjectResolver.itemFor('Mercadoria', 12),
        'Metros de Fina Seda',
      );
      expect(
        ValuableObjectResolver.itemFor('Louças', 8),
        'Baixelas de Porcelana com ouro',
      );
      expect(
        ValuableObjectResolver.itemFor('Utensílios', 10),
        'Cálices de Ouro',
      );
      expect(ValuableObjectResolver.itemFor('Obras de Arte', 6), 'Livro Raro');
      expect(ValuableObjectResolver.itemFor('Joias', 4), 'Brincos de Pérola');
    });
  });

  group('Itens Mágicos (Tabela A1.1, LB1 pp. 160-161)', () {
    test('coluna Todos', () {
      expect(
        MagicItemResolver.lookup(MagicItemColumn.todos, 3),
        'Espada Longa -1 Amaldiçoada (Caótica)',
      );
      expect(
        MagicItemResolver.lookup(MagicItemColumn.todos, 20),
        'Espada Longa +2',
      );
      expect(
        MagicItemResolver.lookup(MagicItemColumn.todos, 23),
        'Flechas +1 (10 unidades)',
      );
      expect(MagicItemResolver.lookup(MagicItemColumn.todos, 64), 'Venenos');
      expect(
        MagicItemResolver.lookup(MagicItemColumn.todos, 84),
        'Mapa de Tesouro',
      );
      expect(
        MagicItemResolver.lookup(MagicItemColumn.todos, 96),
        'Sacola Devoradora (Caótico)',
      );
      expect(
        MagicItemResolver.lookup(MagicItemColumn.todos, 100),
        'Manoplas da Força do Ogro',
      );
    });

    test('coluna Não Arma', () {
      expect(
        MagicItemResolver.lookup(MagicItemColumn.naoArma, 3),
        'Armadura -1 Amaldiçoada (Caótica)',
      );
      // Livro imprime Acolchoada 4-6 e Couro 5-6: a primeira linha vence.
      expect(
        MagicItemResolver.lookup(MagicItemColumn.naoArma, 5),
        'Armadura Acolchoada +1',
      );
      expect(
        MagicItemResolver.lookup(MagicItemColumn.naoArma, 7),
        'Armadura de Couro Batido +1',
      );
      expect(
        MagicItemResolver.lookup(MagicItemColumn.naoArma, 10),
        'Cota de Malha +1',
      );
      expect(
        MagicItemResolver.lookup(MagicItemColumn.naoArma, 14),
        'Escudo +1',
      );
      expect(
        MagicItemResolver.lookup(MagicItemColumn.naoArma, 15),
        'Poção Amaldiçoada (Caótica)',
      );
      expect(
        MagicItemResolver.lookup(MagicItemColumn.naoArma, 21),
        'Poção de Cura',
      );
      expect(
        MagicItemResolver.lookup(MagicItemColumn.naoArma, 82),
        'Mapa de Tesouro',
      );
    });

    test('coluna Armas', () {
      expect(
        MagicItemResolver.lookup(MagicItemColumn.armas, 10),
        'Espada Longa -1 Amaldiçoada (Caótica)',
      );
      expect(
        MagicItemResolver.lookup(MagicItemColumn.armas, 65),
        'Espada Longa +2',
      );
      expect(
        MagicItemResolver.lookup(MagicItemColumn.armas, 76),
        'Flechas +1 (10 unidades)',
      );
      expect(MagicItemResolver.lookup(MagicItemColumn.armas, 99), 'Adaga +2');
    });

    test('coluna Caóticos', () {
      expect(
        MagicItemResolver.lookup(MagicItemColumn.caoticos, 20),
        'Arma -1 Amaldiçoada (Caótica)',
      );
      expect(
        MagicItemResolver.lookup(MagicItemColumn.caoticos, 69),
        'Poção Amaldiçoada (Caótica)',
      );
      expect(
        MagicItemResolver.lookup(MagicItemColumn.caoticos, 95),
        'Sacola Devoradora (Caótico)',
      );
    });

    test('coluna Tipo para poções e pergaminhos', () {
      expect(
        MagicItemResolver.lookupTipo(MagicItemGroup.pocao, 16),
        'Poção Amaldiçoada (Caótica)',
      );
      expect(
        MagicItemResolver.lookupTipo(MagicItemGroup.pocao, 17),
        'Poção de Cura',
      );
      expect(MagicItemResolver.lookupTipo(MagicItemGroup.pocao, 95), 'Venenos');
      expect(
        MagicItemResolver.lookupTipo(MagicItemGroup.pergaminho, 11),
        'Pergaminho Arcano',
      );
      expect(
        MagicItemResolver.lookupTipo(MagicItemGroup.pergaminho, 100),
        'Mapa de Tesouro',
      );
    });

    test('colunas cobrem 1-100 sem lacunas', () {
      for (int roll = 1; roll <= 100; roll++) {
        for (final column in MagicItemColumn.values) {
          expect(
            () => MagicItemResolver.lookup(column, roll),
            returnsNormally,
            reason: '$column $roll',
          );
        }
        expect(
          () => MagicItemResolver.lookupTipo(MagicItemGroup.pocao, roll),
          returnsNormally,
        );
        expect(
          () => MagicItemResolver.lookupTipo(MagicItemGroup.pergaminho, roll),
          returnsNormally,
        );
      }
    });

    test('coluna 15 da Tabela 9.2 usa a coluna certa', () {
      expect(
        MagicItemResolver.resolve(MagicItem.potion1, dice: ScriptedDice([50])),
        ['Poção de Cura'],
      );
      expect(
        MagicItemResolver.resolve(MagicItem.scroll1, dice: ScriptedDice([70])),
        ['Pergaminho Divino'],
      );
      expect(
        MagicItemResolver.resolve(MagicItem.weapon1, dice: ScriptedDice([99])),
        ['Adaga +2'],
      );
      expect(
        MagicItemResolver.resolve(
          MagicItem.any1NotWeapon,
          dice: ScriptedDice([15]),
        ),
        ['Poção Amaldiçoada (Caótica)'],
      );
      expect(
        MagicItemResolver.resolve(MagicItem.any1, dice: ScriptedDice([45])),
        ['Poção de Cura'],
      );
    });
  });

  group('Textos do tesouro (singular, plural e milhar)', () {
    test('ponto de milhar', () {
      expect(formatMilhar(0), '0');
      expect(formatMilhar(999), '999');
      expect(formatMilhar(1000), '1.000');
      expect(formatMilhar(15000), '15.000');
      expect(formatMilhar(1234567), '1.234.567');
      expect(formatMoedas(6000, 'PP'), '6.000 PP');
      expect(formatPo(18.75), '18,75 PO');
      expect(formatPo(1000), '1.000 PO');
    });

    test('1 Gema no singular, gemas iguais agrupadas com "cada"', () {
      // 1d4 = 1 → uma gema decorativa intacta.
      expect(
        TreasureResolver.resolve('1d4 Gemas', dice: ScriptedDice([1, 7, 3, 2])),
        '1 Gema: Decorativa (10 PO)',
      );
      // 1d4 = 3 → duas decorativas brutas e uma preciosa.
      expect(
        TreasureResolver.resolve(
          '1d4 Gemas',
          dice: ScriptedDice([3, 7, 1, 2, 8, 2, 3, 2, 3, 2]),
        ),
        '3 Gemas: 2 Decorativas brutas (7,5 PO cada), Preciosa (500 PO)',
      );
    });

    test('objetos de valor iguais viram "n unidades"', () {
      expect(
        ValuableObjectResolver.resolve(
          2,
          dice: ScriptedDice([6, 2, 5, 6, 2, 5]),
        ),
        'Peles de Animais Raros, 2 unidades (500 PO cada, carga +1 cada)',
      );
    });
  });
}
