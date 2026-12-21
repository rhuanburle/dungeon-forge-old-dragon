// Reinos, assentamentos e distritos comerciais (LB2 Tabelas 9.17–9.19,
// p.143–145).

import 'package:dungeon_forge/services/mesa/reinos.dart';
import 'package:dungeon_forge/utils/dice_roller.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../utils/scripted_dice.dart';

String _valor(List<MapEntry<String, String>> campos, String rotulo) =>
    campos.firstWhere((e) => e.key.startsWith(rotulo)).value;

void main() {
  group('Tabela 9.17 (p.143): faixas 1–4, 5–6, 7–8, 9 e 10', () {
    test('cultura, governo e alinhamentos', () {
      expect(colunaDoReino(ColunaDoReino.cultura, 4), 'Medieval');
      expect(colunaDoReino(ColunaDoReino.cultura, 5), 'Era do Bronze');
      expect(colunaDoReino(ColunaDoReino.cultura, 9), 'Tribal, selvagem');
      expect(colunaDoReino(ColunaDoReino.governo, 10), 'Magocracia');
      expect(colunaDoReino(ColunaDoReino.leis, 8), 'Rígidas e caótico');
      expect(colunaDoReino(ColunaDoReino.povo, 8), 'Ordeiro');
      expect(colunaDoReino(ColunaDoReino.povo, 10), 'Caótico');
      expect(
        colunaDoReino(ColunaDoReino.economia, 10),
        'Muito rica, centro do mundo',
      );
    });

    test('extensão: quantos assentamentos o reino tem', () {
      final d = ScriptedDice([
        1,
        5,
        2,
        3,
        4,
        6,
        3,
        1,
        2,
        3,
        4,
        7,
        4,
        9,
        2,
        10,
        1,
      ]);
      final r = GeradorDeReinos(d).reino();
      // Seis 1d10 nas colunas e 1d6+2 da extensão "Pequeno (1d6+2)".
      expect(d.calls.take(7), [
        '1d10',
        '1d10',
        '1d10',
        '1d10',
        '1d10',
        '1d10',
        '1d6',
      ]);
      expect(r.assentamentos, hasLength(5));
      expect(r.assentamentos[0].tipo, TipoDeAssentamento.aldeia);
      expect(r.assentamentos[1].tipo, TipoDeAssentamento.aldeia);
      expect(r.assentamentos[2].tipo, TipoDeAssentamento.vila);
      expect(r.assentamentos[3].tipo, TipoDeAssentamento.cidade);
      expect(r.assentamentos[4].tipo, TipoDeAssentamento.metropole);
      expect(_valor(r.campos(), 'Extensão'), contains('5 assentamentos'));
    });

    test('cidade-estado: um assentamento, sem rolar a extensão', () {
      final d = ScriptedDice([1, 10, 1, 1, 1, 1, 9, 5]);
      final r = GeradorDeReinos(d).reino();
      expect(d.calls, [...List.filled(7, '1d10'), '1d10']);
      expect(r.assentamentos.single.populacao, 5000);
    });
  });

  group('Tabela 9.18 (p.143)', () {
    test('aldeia 1–6: 1d4 × 100, teto 10 PO, especialistas 5%', () {
      final a = GeradorDeReinos(ScriptedDice([6, 3])).assentamento();
      expect(a.tipo, TipoDeAssentamento.aldeia);
      expect(a.populacao, 300);
      expect(a.titulo, 'Aldeia de 300 habitantes');
      expect(_valor(a.campos(), 'Teto'), '10 PO');
      expect(_valor(a.campos(), 'Especialistas'), '5%');
    });

    test('vila 7–8: (1d6+4) × 100', () {
      final a = GeradorDeReinos(ScriptedDice([7, 3])).assentamento();
      expect(a.populacao, 700);
      expect(_valor(a.campos(), 'Teto'), '20 PO');
    });

    test('metrópole 10: 1d10 × 10.000, sem teto, 95%', () {
      final a = GeradorDeReinos(ScriptedDice([10, 4])).assentamento();
      expect(a.titulo, 'Metrópole de 40.000 habitantes');
      expect(_valor(a.campos(), 'Teto'), contains('Sem teto'));
      expect(_valor(a.campos(), 'Especialistas'), '95%');
    });
  });

  group('Tabela 9.19 (p.145): 1d10+10 na coluna do mercado', () {
    test('as três colunas têm 20 linhas', () {
      for (final m in TamanhoDoMercado.values) {
        expect(m.negocios, hasLength(20));
      }
      expect(TamanhoDoMercado.pequeno.negocios.first, 'Taverneiro');
      expect(TamanhoDoMercado.medio.negocios[12], 'Fabricante de velas');
    });

    test('o exemplo do livro: mercado médio com 13', () {
      final d = ScriptedDice([3]);
      final m = GeradorDeReinos(d).distrito(TamanhoDoMercado.medio);
      expect(d.calls, ['1d10']);
      expect(m.resultado, 13);
      expect(m.tem('Armeiro'), isTrue);
      expect(m.tem('Fabricante de velas'), isTrue);
      expect(m.tem('Tanoeiro'), isFalse);
      expect(m.tem('Cartógrafo'), isFalse);
    });

    test('mercado pequeno só tem o pequeno até o resultado', () {
      final m = GeradorDeReinos(
        ScriptedDice([1]),
      ).distrito(TamanhoDoMercado.pequeno);
      expect(m.resultado, 11);
      expect(m.tem('Barbeiro'), isTrue);
      expect(m.tem('Peixeiro'), isFalse);
      expect(m.tem('Moleiro'), isFalse);
    });

    test('mercado grande tem os dois primeiros inteiros', () {
      final m = GeradorDeReinos(
        ScriptedDice([10]),
      ).distrito(TamanhoDoMercado.grande);
      expect(m.tem('Tapeceiro'), isTrue);
      expect(m.tem('Tabelião/copista'), isTrue);
    });

    test('em dia de feira: 1–5, 1–3 ou 1–2 em 1d6 pela coluna do negócio', () {
      final m = GeradorDeReinos(
        ScriptedDice([3]),
      ).distrito(TamanhoDoMercado.medio);
      final g = GeradorDeReinos(ScriptedDice([3, 3, 9]));
      expect(g.procurarNaFeira(m, 'Tanoeiro').achou, isTrue);
      expect(g.procurarNaFeira(m, 'Cartógrafo').achou, isFalse);
      // Quem já está no mercado não precisa de feira.
      expect(g.procurarNaFeira(m, 'Moleiro').dado, isNull);
    });
  });

  test('com sementes, nada quebra', () {
    for (var s = 0; s < 100; s++) {
      final g = GeradorDeReinos(DiceRoller.withSeed(s));
      expect(g.reino().assentamentos, isNotEmpty);
      for (final t in TamanhoDoMercado.values) {
        g.distrito(t).campos();
      }
    }
  });
}
