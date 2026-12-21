// NPC: nome (LB2 Tabela 4.1, p.38), aparência e personalidade (LB1 4.1 e
// 4.2, p.52-53; LB2 4.2 e 4.3, p.39-41) e histórico (LB1 4.3, p.54).

import 'package:dungeon_forge/services/mesa/npc.dart';
import 'package:dungeon_forge/services/mesa/tabelas_de_personagem.dart';
import 'package:dungeon_forge/utils/dice_roller.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../utils/scripted_dice.dart';

void main() {
  test('tabelas do Livro II têm 4 colunas de 19 e nomes 6 por coluna', () {
    for (final t in [personalidadeDoLivroII, aparenciaDoLivroII]) {
      expect(t, hasLength(4));
      for (final c in t) {
        expect(c, hasLength(19));
      }
    }
    for (final r in RacaNpc.values) {
      for (final s in SexoNpc.values) {
        expect(nomesDoLivroII[r]![s], hasLength(6), reason: '$r $s');
      }
    }
    expect(historicoDoLivroI.values.every((c) => c.length == 6), isTrue);
  });

  test('nome junta prefixo e sufixo de 1d6 cada (p.38)', () {
    final d = ScriptedDice([2, 4]);
    final n = GeradorDeNpc(d).nome(RacaNpc.anao, SexoNpc.feminino);
    expect(n.nome, 'Dravanak');
    expect(d.calls, ['1d6', '1d6']);
    expect(
      GeradorDeNpc(
        ScriptedDice([1, 1]),
      ).nome(RacaNpc.humano, SexoNpc.masculino).nome,
      'Adanmut',
    );
  });

  test('raça pela A3.1: 1d8, 4-6 humano, 7 meio-elfo, 8 gnomo', () {
    expect(RacaNpc.daTabelaA31(1), RacaNpc.halfling);
    expect(RacaNpc.daTabelaA31(2), RacaNpc.anao);
    expect(RacaNpc.daTabelaA31(3), RacaNpc.elfo);
    expect(RacaNpc.daTabelaA31(6), RacaNpc.humano);
    expect(RacaNpc.daTabelaA31(7), RacaNpc.meioElfo);
    expect(RacaNpc.daTabelaA31(8), RacaNpc.gnomo);
    final d = ScriptedDice([5]);
    expect(
      GeradorDeNpc(d).racaAleatoria(comRacasDoLivroII: false).$1,
      RacaNpc.humano,
    );
    expect(d.calls, ['1d6']);
  });

  group('Livro I: três colunas de 1d6, o 6 vai à especial', () {
    test('exemplo do Bongo (p.52): 2 baixo, 2 calvo, 6 → especial 2 feio', () {
      final d = ScriptedDice([2, 2, 6, 2]);
      final t = GeradorDeNpc(d).tracosDoLivroI(aparenciaDoLivroI);
      expect(t.map((x) => x.valor), ['Baixo', 'Calvo', 'Feio']);
      expect(t.last.rolagem, '6 e especial 2');
    });

    test('a especial vale uma vez; outro 6 rola na própria coluna', () {
      final d = ScriptedDice([6, 4, 6, 6, 5, 4]);
      final t = GeradorDeNpc(d).tracosDoLivroI(personalidadeDoLivroI);
      expect(t.map((x) => x.valor), ['Galanteador', 'Extrovertido', 'Teimoso']);
      expect(t[1].rolagem, '6, 6, 5');
      expect(d.remaining, 0);
    });
  });

  group('Livro II: 1d4 na coluna e 1d20, colunas diferentes', () {
    test('dois traços; coluna repetida rola o 1d4 de novo', () {
      final d = ScriptedDice([1, 14, 1, 3, 18]);
      final t = GeradorDeNpc(d).tracosDoLivroII(personalidadeDoLivroII);
      expect(t.map((x) => x.valor), ['Calmo', 'Nervoso']);
      expect(d.calls, ['1d4', '1d20', '1d4', '1d4', '1d20']);
    });

    test('o 20 gasta a coluna e pede mais duas jogadas', () {
      final d = ScriptedDice([2, 20, 1, 1, 3, 2, 4, 19]);
      final t = GeradorDeNpc(d).tracosDoLivroII(aparenciaDoLivroII);
      expect(t.map((x) => x.valor), ['Alto', 'Marca de nascença', 'Vitiligo']);
      expect(d.remaining, 0);
    });

    test('acabam as colunas antes da conta: para', () {
      final d = ScriptedDice([1, 20, 2, 20, 3, 20, 4, 20]);
      final t = GeradorDeNpc(d).tracosDoLivroII(aparenciaDoLivroII);
      expect(t, isEmpty);
      expect(d.remaining, 0);
    });
  });

  test('histórico: 1d6 em lugar, motivo, família e tragédia (p.54)', () {
    final h = GeradorDeNpc(ScriptedDice([4, 4, 2, 6])).historico();
    expect(h.keys, ['Lugar', 'Motivo', 'Família', 'Tragédia']);
    expect(h['Motivo']!.valor, 'matar a curiosidade sobre o mundo');
    expect(h['Tragédia']!.valor, 'uma epidemia de peste');
  });

  test('NPC completo com raça e sexo escolhidos não rola os dois', () {
    final d = ScriptedDice([1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1]);
    final n = GeradorDeNpc(
      d,
    ).gerar(raca: RacaNpc.elfo, sexo: SexoNpc.masculino);
    expect(n.titulo, 'Adeildir');
    expect(n.rolagemDaRaca, isNull);
    expect(d.remaining, 0);
    final campos = Map.fromEntries(n.campos());
    expect(campos['Raça e sexo'], 'Elfo, masculino');
    expect(campos.keys, contains('Lugar, Livro I, 4.3, 1d6: 1'));
    expect(
      campos['Aparência, Livro I, 4.1, 1d6: 1; 1; 1'],
      'alto, careca, barba ou bigode',
    );
  });

  test('com sementes, nunca falha nem repete coluna do Livro II', () {
    for (var s = 0; s < 300; s++) {
      final g = GeradorDeNpc(DiceRoller.withSeed(s));
      for (final f in FonteDosTracos.values) {
        final n = g.gerar(fonte: f, comHistorico: s.isEven);
        expect(n.titulo, isNotEmpty);
        expect(n.aparencia, isNotEmpty);
        expect(n.aparencia.length, lessThanOrEqualTo(4));
        if (f == FonteDosTracos.livroII) {
          final cols = n.aparencia.map((t) => t.rolagem.split(' ').first);
          expect(cols.toSet().length, cols.length, reason: 'semente $s');
        }
      }
    }
  });
}
