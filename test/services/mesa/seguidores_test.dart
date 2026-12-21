// Seguidores do Modo Legado (LB2 Tabelas 6.4–6.11, p.62–69; custo, p.70).

import 'package:dungeon_forge/services/mesa/seguidores.dart';
import 'package:dungeon_forge/utils/dice_roller.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../utils/scripted_dice.dart';

void main() {
  test('cada subtabela cobre 2 a 12 em faixas crescentes', () {
    final todas = todasAsSubtabelasDeSeguidores;
    // 4 classes básicas com 4 subtabelas e 16 especializações.
    expect(todas, hasLength(32));
    for (final t in todas) {
      expect(t.first.$1, greaterThanOrEqualTo(2));
      expect(t.last.$1, 12);
      for (var i = 1; i < t.length; i++) {
        expect(t[i].$1, greaterThan(t[i - 1].$1));
      }
    }
  });

  test('custo: 2 PO por DV ao mês, com nível valendo DV (p.70)', () {
    expect(quantosEDv('12 piqueiros de 2 DV: pique'), (12, 2));
    expect(custoMensal('12 piqueiros de 2 DV: pique'), 48);
    expect(custoMensal('Humano guerreiro de 4º nível: espada'), 8);
    expect(custoMensal('18 aprendizes de clérigo de 1 DV'), 36);
    // O nível entre parênteses é o do Xamã, não o do animal.
    expect(
      custoMensal(
        '1 animal (do mesmo tipo do animal sagrado escolhido no 1º nível)',
      ),
      isNull,
    );
    expect(custoMensal('3 animais médios (águia, leão)'), isNull);
  });

  test('guerreiro, Tabela 6.4 (p.62): líder e uma tropa com CAR sem bônus', () {
    final d = ScriptedDice([7, 2]);
    final s = GeradorDeSeguidores(d).gerar(ClasseDoPatrono.guerreiro, 12);
    expect(d.calls, ['2d6', '2d6']);
    expect(s.rolagens[0].linha, startsWith('Humano guerreiro de 2º nível'));
    expect(s.rolagens[1].linha, startsWith('12 piqueiros de 2 DV'));
    // 2 × 2 + 12 × 2 × 2.
    expect(s.custo, 52);
  });

  test('10–12 manda para a especial', () {
    final d = ScriptedDice([11, 12, 12, 2]);
    final s = GeradorDeSeguidores(d).gerar(ClasseDoPatrono.guerreiro, 10);
    expect(s.rolagens[0].especial, 'Líder especial');
    expect(s.rolagens[0].linha, startsWith('Humano guerreiro de 7º nível'));
    expect(s.rolagens[1].especial, 'Tropa especial');
    expect(s.rolagens[1].linha, startsWith('8 cavaleiros de guerra'));
    expect(s.rolagens[1].rotulo, 'Tropa, 2d6: 12; Tropa especial, 2d6: 2');
  });

  test('uma rolagem a mais por ponto de CAR; repetidos não contam', () {
    // CAR 16 dá +2: três rolagens na Tropa.
    final d = ScriptedDice([8, 6, 7, 3]);
    final s = GeradorDeSeguidores(d).gerar(ClasseDoPatrono.guerreiro, 16);
    expect(s.rolagens, hasLength(4));
    expect(s.rolagens[2].repetida, isTrue);
    expect(s.rolagens[3].repetida, isFalse);
    expect(s.campos()[2].value, startsWith('Repetido'));
  });

  test('mago, Tabela 6.10 (p.68): bedel e aprendizes', () {
    final s = GeradorDeSeguidores(
      ScriptedDice([10, 4, 2]),
    ).gerar(ClasseDoPatrono.mago, 9);
    expect(s.rolagens[0].especial, 'Bedel especial');
    expect(s.rolagens[0].linha, startsWith('Elfo mago de 5º nível'));
    expect(s.rolagens[1].subtabela, 'Aprendizes');
    expect(s.rolagens[1].linha, '3 magos de 1º nível');
  });

  test('especialização: dois 2d6 mais um por ponto de CAR (Tabela 6.5, '
      'p.63)', () {
    final d = ScriptedDice([12, 10, 11]);
    final s = GeradorDeSeguidores(d).gerar(ClasseDoPatrono.arqueiro, 13);
    expect(d.calls, ['2d6', '2d6', '2d6']);
    expect(s.rolagens[0].linha, startsWith('Arqueiro humano de 7º nível'));
    expect(s.rolagens[1].linha, startsWith('2 arqueiros elfos'));
    expect(s.rolagens[2].repetida, isTrue);
    expect(s.campos().any((c) => c.key == 'Itens mágicos'), isTrue);
  });

  test('animais entram sem custo calculado', () {
    final s = GeradorDeSeguidores(
      ScriptedDice([2, 6]),
    ).gerar(ClasseDoPatrono.druida, 10);
    expect(s.custo, 36);
    expect(s.campos().last.value, contains('animais'));
  });

  test('com sementes, toda classe gera sem erro', () {
    for (var sem = 0; sem < 50; sem++) {
      final g = GeradorDeSeguidores(DiceRoller.withSeed(sem));
      for (final c in ClasseDoPatrono.values) {
        expect(g.gerar(c, 18).campos(), isNotEmpty);
      }
    }
  });
}
