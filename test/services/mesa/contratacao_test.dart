// Contratar ajudantes e lealdade diária (LB1 p.77–78), em cima do funil.

import 'package:dungeon_forge/services/mesa/funil.dart';
import 'package:dungeon_forge/utils/dice_roller.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../utils/scripted_dice.dart';

void main() {
  test('limite de ajudantes: mod de CAR + 1; 8 ou menos não contrata '
      '(LB1 p.78)', () {
    expect(limiteDeAjudantes(3), 0);
    expect(limiteDeAjudantes(8), 0);
    expect(limiteDeAjudantes(9), 1);
    expect(limiteDeAjudantes(12), 1);
    // O exemplo do livro: CAR 13 contrata até 2.
    expect(limiteDeAjudantes(13), 2);
    expect(limiteDeAjudantes(18), 4);
  });

  test('custo de 2 PP por semana por ajudante (LB1 p.78)', () {
    expect(custoSemanalDosAjudantes(1), '2 PP');
    expect(custoSemanalDosAjudantes(3), '6 PP');
    expect(custoSemanalDosAjudantes(5), '1 PO');
    expect(custoSemanalDosAjudantes(6), '1 PO e 2 PP');
  });

  test('moral do ajudante: 7, +1 com empregador bondoso, −1 com cruel '
      '(LB1 p.78)', () {
    expect(TratoDoEmpregador.comum.moral, 7);
    expect(TratoDoEmpregador.bondoso.moral, 8);
    expect(TratoDoEmpregador.cruel.moral, 6);
  });

  group('fim do dia: um teste de moral em 2d6 para cada ajudante', () {
    final g = GeradorDeAjudantes(DiceRoller.withSeed(3));
    final a = g.ajudante();
    final b = g.ajudante();

    test('passa com resultado até o moral; acima dele, foge', () {
      final d = ScriptedDice([7, 8]);
      final noite = GeradorDeAjudantes(
        d,
      ).fimDoDia(1, [a, b], TratoDoEmpregador.comum);
      expect(d.calls, ['2d6', '2d6']);
      expect(noite.ficam, [a]);
      expect(noite.fogem, [b]);
      expect(noite.titulo, 'Fim do dia 1: 1 foge');
      expect(noite.campos().first.value, contains('fica'));
      expect(noite.campos().last.value, contains('foge'));
    });

    test('com empregador bondoso, o 8 fica', () {
      final noite = GeradorDeAjudantes(
        ScriptedDice([8, 8]),
      ).fimDoDia(2, [a, b], TratoDoEmpregador.bondoso);
      expect(noite.fogem, isEmpty);
      expect(noite.titulo, 'Fim do dia 2: ninguém foge');
    });

    test('com empregador cruel, o 7 foge', () {
      final noite = GeradorDeAjudantes(
        ScriptedDice([7, 2]),
      ).fimDoDia(3, [a, b], TratoDoEmpregador.cruel);
      expect(noite.fogem, [a]);
      expect(noite.campos().first.key, contains('moral 6'));
    });
  });

  test('aprendiz recebe 3d6 × 10 PO ao fim da aventura (LB1 p.77)', () {
    final d = ScriptedDice([11]);
    final p = GeradorDeAjudantes(d).pagamentoDeAprendiz();
    expect(d.calls, ['3d6']);
    expect(p.titulo, 'Parte do aprendiz: 110 PO');
  });
}
