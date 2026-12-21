// Especializações para monstros (LB3 Apêndice X, pp. 202–204) e XP pela
// Tabela A7.5 (LB3 p. 195).

import 'package:dungeon_forge/services/monstros/especializacoes.dart';
import 'package:dungeon_forge/services/monstros/sorteio.dart';
import 'package:dungeon_forge/utils/dice_roller.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../utils/scripted_dice.dart';

typedef _E = Especializacao;
typedef _H = HabilidadeDeEspecializacao;

Map<String, String> _campos(MonstroEspecializado m) =>
    Map.fromEntries(m.campos());

void main() {
  group('tabelas das pp. 202–204', () {
    test('páginas', () {
      expect(_E.aberracao.pagina, 202);
      for (final e in [_E.batedor, _E.brutal, _E.campeao, _E.filhote]) {
        expect(e.pagina, 203, reason: e.nome);
      }
      expect(_E.gigante.pagina, 203);
      for (final e in [_E.lider, _E.possuido, _E.velho, _E.xama]) {
        expect(e.pagina, 204, reason: e.nome);
      }
    });

    test('modificadores: DV, CA, JP, MV, MO, ataque e dano', () {
      List<int> m(Especializacao e) {
        final x = e.modificadores;
        return [x.dv, x.ca, x.jp, x.mv, x.mo, x.ataque, x.dano];
      }

      expect(m(_E.aberracao), [2, 2, 0, -1, 1, 1, 2]);
      expect(m(_E.batedor), [0, 0, 0, 0, 0, 0, 0]);
      expect(m(_E.brutal), [3, 3, -1, 3, 2, 4, 3]);
      expect(m(_E.campeao), [3, 1, 2, 0, 2, 5, 3]);
      expect(m(_E.filhote), [0, -3, -2, 0, 0, -5, -3]);
      expect(_E.filhote.modificadores.dvPelaMetade, isTrue);
      expect(m(_E.gigante), [4, -1, -1, 3, 1, 3, 4]);
      expect(m(_E.lider), [2, 3, 1, 0, 2, 2, 1]);
      expect(m(_E.possuido), [3, 4, 2, 0, 0, 4, 4]);
      expect(_E.possuido.modificadores.moralSempre12, isTrue);
      expect(m(_E.velho), [5, 0, -2, 0, 0, 1, 3]);
      expect(m(_E.xama), [1, -1, 2, 0, 0, 0, 0]);
    });

    test('habilidades de cada uma', () {
      expect(_E.aberracao.habilidades, hasLength(6));
      expect(_E.brutal.habilidades, hasLength(5));
      expect(_E.possuido.habilidades, hasLength(5));
      expect(_E.batedor.habilidades, [_H.montaria]);
      expect(_E.lider.habilidades, [_H.moral]);
      expect(_E.xama.habilidades, [_H.magia, _H.transe]);
      for (final e in [_E.campeao, _E.filhote, _E.gigante, _E.velho]) {
        expect(e.habilidades, isEmpty, reason: e.nome);
      }
      expect(
        [
          for (final e in _E.values)
            if (e.sorteiaHabilidades) e,
        ],
        [_E.aberracao, _E.brutal, _E.possuido],
      );
    });

    test('uma à escolha e mais uma a cada 3 DV: 9 DV dão 4 (p. 202)', () {
      int q(int dv) =>
          GeradorDeEspecializacoes.quantasHabilidades(_E.aberracao, dv);
      expect(q(0), 1);
      expect(q(2), 1);
      expect(q(3), 2);
      expect(q(9), 4);
      expect(q(30), 6, reason: 'não passa da lista');
      expect(GeradorDeEspecializacoes.quantasHabilidades(_E.xama, 9), 2);
    });
  });

  group('aplicar', () {
    test('Brutal num 3 DV: 6 DV, a escolhida e mais 2 sem repetir', () {
      // 6 DV: 1 + 2 sorteadas. Lista sem Agarrar: Tamanho, Atropelar,
      // Inquebrável, Ataques 2. 1d4 = 2 → Atropelar; depois 1d3 sobre
      // Tamanho, Inquebrável, Ataques 2: 3 → Ataques 2.
      final d = ScriptedDice([2, 3]);
      final m = GeradorDeEspecializacoes(
        d,
      ).aplicar(_E.brutal, dvBase: 3, escolhida: _H.agarrar);
      expect(m.dv, 6);
      expect(
        [for (final h in m.habilidades) h.habilidade],
        [_H.agarrar, _H.atropelar, _H.ataques2],
      );
      expect(m.habilidades.first.escolhida, isTrue);
      expect(d.calls, ['1d4', '1d3']);
      final c = _campos(m);
      expect(c['Dados de Vida'], '3 → 6');
      expect(
        c['Modificadores'],
        'CA +3, JP -1, MV +3, MO +2, ataque +4, dano +3',
      );
      expect(c.containsKey('Agarrar (escolhida)'), isTrue);
      // 6 DV sem habilidade que conte: 270 XP (A7.5).
      expect(m.xp, 270);
    });

    test('sem escolhida, sorteia também a primeira', () {
      // Aberração num 1 DV: 3 DV → 2 habilidades. 1d6 = 2 → Veneno;
      // depois 1d6 sobre as 5 restantes: 6 rola de novo, 1 → Gosma.
      // Veneno rola o tipo no 1d3: 3 → alucinógeno.
      final d = ScriptedDice([2, 6, 1, 3]);
      final m = GeradorDeEspecializacoes(d).aplicar(_E.aberracao, dvBase: 1);
      expect(m.dv, 3);
      expect(
        [for (final h in m.habilidades) h.habilidade],
        [_H.veneno, _H.gosma],
      );
      expect(m.habilidades.first.detalhe, contains('alucinógeno'));
      // 3 DV com Veneno, que conta: 75 + 20 (A7.5; exemplo da p. 195).
      expect(m.xp, 95);
      expect(_campos(m)['XP'], startsWith('95, com 1 habilidade especial'));
    });

    test('Filhote divide os DV e arredonda para baixo', () {
      final g = GeradorDeEspecializacoes(ScriptedDice([]));
      expect(g.aplicar(_E.filhote, dvBase: 5).dv, 2);
      expect(g.aplicar(_E.filhote, dvBase: 1).dv, 0);
      expect(
        _campos(g.aplicar(_E.filhote, dvBase: 1))['Dados de Vida'],
        '1 → menos de 1',
      );
    });

    test('Gigante soma os bônus por categoria de tamanho (p. 203)', () {
      final m = GeradorDeEspecializacoes(
        ScriptedDice([]),
      ).aplicar(_E.gigante, dvBase: 2, categorias: 2);
      expect(m.dv, 10);
      expect(
        _campos(m)['Modificadores'],
        'CA -2, JP -2, MV +6, MO +2, ataque +6, dano +8',
      );
      expect(_campos(m)['Tamanho'], contains('2 vezes'));
    });

    test('Possuído: moral sempre 12', () {
      final m = GeradorDeEspecializacoes(
        ScriptedDice([1]),
      ).aplicar(_E.possuido, dvBase: 0, escolhida: _H.menteForte);
      expect(m.dv, 3);
      expect(_campos(m)['Modificadores'], contains('MO sempre 12'));
      expect(m.habilidades, hasLength(2));
    });

    test('Batedor rola a montaria: 1-2 em 1d6', () {
      String montaria(int d) => GeradorDeEspecializacoes(
        ScriptedDice([d]),
      ).aplicar(_E.batedor, dvBase: 2).habilidades.single.detalhe;
      expect(montaria(2), startsWith('Vem montado'));
      expect(montaria(3), startsWith('Vem a pé'));
    });

    test('Xamã conjura como Clérigo do nível dos DV, e conta no XP', () {
      final m = GeradorDeEspecializacoes(
        ScriptedDice([]),
      ).aplicar(_E.xama, dvBase: 3);
      expect(m.dv, 4);
      expect(m.habilidades.first.detalhe, contains('4º nível'));
      // 4 DV + 1 habilidade: 125 + 25.
      expect(m.xp, 150);
      expect(_campos(m)['Modificadores'], 'CA -1, JP +2');
    });

    test('escolhida de outra especialização é erro', () {
      expect(
        () => GeradorDeEspecializacoes(
          ScriptedDice([]),
        ).aplicar(_E.brutal, dvBase: 3, escolhida: _H.gosma),
        throwsArgumentError,
      );
    });

    test('sortear uma no 1d10', () {
      final g = GeradorDeEspecializacoes(ScriptedDice([1, 10]));
      expect(g.sortear(), _E.aberracao);
      expect(g.sortear(), _E.xama);
    });

    test('nunca repete habilidade, em muitas sementes', () {
      for (var s = 0; s < 50; s++) {
        final g = GeradorDeEspecializacoes(DiceRoller.withSeed(s));
        for (final e in [_E.aberracao, _E.brutal, _E.possuido]) {
          final m = g.aplicar(e, dvBase: s % 15);
          final hs = [for (final h in m.habilidades) h.habilidade];
          expect(hs.toSet(), hasLength(hs.length));
          expect(
            hs.length,
            GeradorDeEspecializacoes.quantasHabilidades(e, m.dv),
          );
        }
      }
    });
  });

  group('sortearAte', () {
    test('usa o menor dado que cobre e rola de novo o que passa', () {
      final d = ScriptedDice([6, 5]);
      expect(sortearAte(d, 5), 5);
      expect(d.calls, ['1d6', '1d6']);
      expect(sortearAte(ScriptedDice([]), 1), 1);
    });

    test('acima de 100: centena num dado e unidade no d100', () {
      // 230: centena no 1d3. 3 e 31 → 231, passa; 2 e 30 → 130.
      final d = ScriptedDice([3, 31, 2, 30]);
      expect(sortearAte(d, 230), 130);
      expect(d.calls, ['1d3', '1d100', '1d3', '1d100']);
    });
  });
}
