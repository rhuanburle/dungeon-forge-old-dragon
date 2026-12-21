// Espadas inteligentes, LB2 Tabela 8.4 (p.107) e poderes (pp.108–109).

import 'package:dungeon_forge/utils/dice_roller.dart';
import 'package:dungeon_forge/utils/espada_inteligente.dart';
import 'package:dungeon_forge/utils/itens_magicos_lb2.dart';
import 'package:flutter_test/flutter_test.dart';

import 'scripted_dice.dart';

void main() {
  EspadaInteligente rolar(List<int> valores, {bool caotica = false}) {
    final dados = ScriptedDice(valores);
    final e = EspadaInteligente.sortear(dados, caotica: caotica);
    expect(dados.remaining, 0, reason: 'sobrou dado: ${dados.calls}');
    return e;
  }

  group('Tabela 8.4 (p.107): Int 1d6+6', () {
    test('Int 7 a 9: empatia, 1 a 3 poderes de detecção', () {
      final sete = rolar([1, 6]);
      expect(sete.inteligencia, 7);
      expect(sete.idiomas, 0);
      expect(sete.deteccao, ['Detectar Magia']);
      expect(sete.poderesMaiores, isEmpty);

      expect(rolar([2, 1, 2]).deteccao, hasLength(2));
      expect(rolar([3, 1, 2, 3]).deteccao, [
        'Detectar Alinhamento',
        'Detectar Armadilhas',
        'Detectar Desníveis',
      ]);
    });

    test('Int 10 e 11: fala, 1d3 e 1d4 idiomas, 3 detecções', () {
      final dez = rolar([4, 3, 4, 5, 8]);
      expect(dez.inteligencia, 10);
      expect(dez.idiomas, 3);
      expect(dez.deteccao, [
        'Detectar Gemas',
        'Detectar Invisibilidade',
        'Detectar Portas Secretas',
      ]);
      expect(rolar([5, 4, 1, 2, 3]).idiomas, 4);
    });

    test('Int 12: fala, 1d6 idiomas, 3 detecções e 1 poder maior (1d12)', () {
      final doze = rolar([6, 6, 1, 2, 7, 12]);
      expect(doze.inteligencia, 12);
      expect(doze.idiomas, 6);
      expect(doze.deteccao, hasLength(3));
      expect(doze.deteccao.last, 'Detectar Metal');
      expect(doze.poderesMaiores, ['Voo']);
    });
  });

  test('poder de detecção repetido é jogado de novo', () {
    final e = rolar([3, 4, 4, 4, 2, 7]);
    expect(e.deteccao, [
      'Detectar Gemas',
      'Detectar Armadilhas',
      'Detectar Metal',
    ]);
  });

  test('os doze poderes maiores, na ordem do 1d12 (pp.108–109)', () {
    final nomes = [
      for (var d = 1; d <= 12; d++)
        rolar([6, 1, 1, 2, 3, d]).poderesMaiores.single,
    ];
    expect(nomes, [
      'Clariaudiência',
      'Clarividência',
      'Regenerar',
      'Dano Extra',
      'Ilusão',
      'Levitação',
      'Percepção Extrassensorial',
      'Telecinesia',
      'Telepatia',
      'Teleporte',
      'Visão de Raio X',
      'Voo',
    ]);
  });

  test('detalhes da ficha', () {
    final e = rolar([5, 1, 6, 2, 1]);
    expect(Map.fromEntries(e.detalhes()), {
      'Inteligência': '11',
      'Comunicação': 'fala, 1 idioma',
      'Detecção': 'Detectar Magia, Detectar Armadilhas, Detectar Alinhamento',
      'Alinhamento': 'à escolha do Mestre',
    });
    final caotica = rolar([1, 1], caotica: true);
    expect(Map.fromEntries(caotica.detalhes()), {
      'Inteligência': '7',
      'Comunicação': 'empatia',
      'Detecção': 'Detectar Alinhamento',
      'Alinhamento': 'caótica',
    });
  });

  group('na Tabela 8.3 (p.107)', () {
    test('a espada inteligente leva a mente nos detalhes', () {
      // O exemplo do livro: 00 e depois 72, matadora de gigantes.
      final dados = ScriptedDice([1, 70, 100, 72, 1, 6]);
      final e = ItensMagicosLb2.espada(dados);
      expect(dados.remaining, 0);
      expect(e.nome, 'Espada Longa +2');
      expect(Map.fromEntries(e.detalhes), {
        'Talento': 'Inteligente, Matadora de gigantes',
        'Inteligência': '7',
        'Comunicação': 'empatia',
        'Detecção': 'Detectar Magia',
        'Alinhamento': 'à escolha do Mestre',
      });
    });

    test('amaldiçoada e inteligente é caótica', () {
      final dados = ScriptedDice([1, 3, 100, 1, 1, 1]);
      final e = ItensMagicosLb2.espada(dados);
      expect(e.nome, 'Espada Longa -2 Amaldiçoada (Caótica)');
      expect(Map.fromEntries(e.detalhes)['Alinhamento'], 'caótica');
    });
  });

  test('muitas sementes: poderes sem repetir e na quantidade da tabela', () {
    for (var s = 0; s < 500; s++) {
      final e = EspadaInteligente.sortear(DiceRoller.withSeed(s));
      expect(e.inteligencia, inInclusiveRange(7, 12));
      expect(e.deteccao.toSet(), hasLength(e.deteccao.length));
      expect(
        e.deteccao,
        hasLength(e.inteligencia >= 9 ? 3 : e.inteligencia - 6),
      );
      expect(e.poderesMaiores, hasLength(e.inteligencia == 12 ? 1 : 0));
    }
  });
}
