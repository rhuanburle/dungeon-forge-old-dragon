import 'package:dungeon_forge/utils/dice_roller.dart';
import 'package:dungeon_forge/utils/formula.dart';
import 'package:flutter_test/flutter_test.dart';

/// Dado que sempre tira [valor] em cada face rolada e anota as rolagens.
class _DadoFixo extends DiceRoller {
  final int valor;
  final rolagens = <(int, int)>[];
  _DadoFixo(this.valor);

  @override
  int rollDice(int times, int sides) {
    rolagens.add((times, sides));
    return times * valor;
  }
}

void main() {
  group('Formula.parse', () {
    // (texto, fórmula esperada, total com cada dado tirando 2)
    final casos = <(String, Formula, int)>[
      ('3', const Formula(fixo: 3), 3),
      ('0', const Formula(), 0),
      ('d6', const Formula(vezes: 1, lados: 6), 2),
      ('D20', const Formula(vezes: 1, lados: 20), 2),
      ('2d4', const Formula(vezes: 2, lados: 4), 4),
      ('10d4', const Formula(vezes: 10, lados: 4), 20),
      ('1d2+1', const Formula(vezes: 1, lados: 2, ajuste: 1), 3),
      ('1d4-1', const Formula(vezes: 1, lados: 4, ajuste: -1), 1),
      ('4d6+10', const Formula(vezes: 4, lados: 6, ajuste: 10), 18),
      ('5+1d3', const Formula(fixo: 5, vezes: 1, lados: 3), 7),
      ('8 + 1d4', const Formula(fixo: 8, vezes: 1, lados: 4), 10),
      (
        '1d6+1x10',
        const Formula(vezes: 1, lados: 6, ajuste: 1, multiplicador: 10),
        30,
      ),
      ('2d10 x 10', const Formula(vezes: 2, lados: 10, multiplicador: 10), 40),
      (
        '1d6 × 1.000',
        const Formula(vezes: 1, lados: 6, multiplicador: 1000),
        2000,
      ),
      ('2d6 * 5', const Formula(vezes: 2, lados: 6, multiplicador: 5), 20),
      (' 2d6 + 4 ', const Formula(vezes: 2, lados: 6, ajuste: 4), 8),
    ];
    for (final (texto, esperada, total) in casos) {
      test('"$texto"', () {
        final f = Formula.parse(texto);
        expect(f, esperada);
        expect(f.rolar(_DadoFixo(2)), total);
      });
    }

    for (final ruim in [
      '',
      'abc',
      'd',
      '2d',
      '0d6',
      '1d0',
      '-3',
      '2d6+',
      '1d6 salas',
      '2d6+4+1',
    ]) {
      test('"$ruim" não é fórmula', () {
        expect(() => Formula.parse(ruim), throwsFormatException);
        expect(Formula.tentar(ruim), isNull);
      });
    }

    test('mínimo, máximo e texto', () {
      final f = Formula.parse('1d6+1x10');
      expect(f.minimo, 20);
      expect(f.maximo, 70);
      expect(f.toString(), '1d6+1x10');
      expect(Formula.parse('5 + 1d3').toString(), '5+1d3');
      expect(Formula.parse('1d4-1').toString(), '1d4-1');
      expect(Formula.parse('7').toString(), '7');
    });

    test('rola o dado uma vez, com todos os dados juntos', () {
      final d = _DadoFixo(3);
      Formula.parse('3d8+2').rolar(d);
      expect(d.rolagens, [(3, 8)]);
      final s = _DadoFixo(3);
      expect(Formula.parse('12').rolar(s), 12);
      expect(s.rolagens, isEmpty);
    });

    test('com semente, fica entre o mínimo e o máximo', () {
      final d = DiceRoller.withSeed(9);
      final f = Formula.parse('2d6+1x10');
      for (var i = 0; i < 200; i++) {
        expect(f.rolar(d), inInclusiveRange(f.minimo, f.maximo));
      }
    });
  });

  group('Formula no texto', () {
    String trocar(String t) =>
        Formula.trocarNoTexto(t, (f) => '${f.rolar(_DadoFixo(2))}');

    test('troca cada fórmula pelo total', () {
      expect(trocar('1d6+3 andares'), '5 andares');
      expect(
        trocar('4 torres, 1d3+1 balestra, 1 fosso'),
        '4 torres, 3 balestra, 1 fosso',
      );
      expect(trocar('2d4 bandidos e 1d2 - 1 cães'), '4 bandidos e 1 cães');
      expect(trocar('2d10 x 10 moedas'), '40 moedas');
    });

    test('não pega número solto, "d6" sem quantidade nem parcela antes', () {
      expect(trocar('5 + 1d3 guardas'), '5 + 2 guardas');
      expect(trocar('role um d6'), 'role um d6');
      expect(trocar('sem dados aqui, só 12 e 3'), 'sem dados aqui, só 12 e 3');
      expect(trocar('xd6 ou a1d6'), 'xd6 ou a1d6');
    });

    test('devolve o trecho de cada uma', () {
      final achadas = Formula.noTexto('2d4 lobos (1d2+1 feridos)').toList();
      expect(achadas.map((a) => a.$1[0]), ['2d4', '1d2+1']);
      expect(achadas.last.$2, const Formula(vezes: 1, lados: 2, ajuste: 1));
    });
  });
}
