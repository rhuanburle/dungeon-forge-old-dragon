// Funil com ajudantes (LB2 Apêndice III, p.148-150) e o XP de uma aventura
// (LB1 Tabela 9.4, p.149-150).

import 'package:dungeon_forge/services/mesa/experiencia_da_sessao.dart';
import 'package:dungeon_forge/services/mesa/funil.dart';
import 'package:dungeon_forge/services/mesa/npc.dart';
import 'package:dungeon_forge/utils/dice_roller.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../utils/scripted_dice.dart';

void main() {
  test('modificador de atributo (LB1 Tabela 1.1)', () {
    expect([3, 4, 6, 8, 9, 12, 13, 15, 17, 18].map(modificadorDeAtributo), [
      -3,
      -2,
      -1,
      -1,
      0,
      0,
      1,
      2,
      3,
      3,
    ]);
  });

  test('profissões da A3.2 pelas faixas, com o Estudante em 89-90', () {
    expect(profissaoDoDado(1), startsWith('Vagabundo'));
    expect(profissaoDoDado(11), 'Camponês');
    expect(profissaoDoDado(46), 'Armeiro');
    expect(profissaoDoDado(80), 'Cocheiro ou mecânico');
    expect(profissaoDoDado(88), 'Taverneiro');
    expect(profissaoDoDado(89), 'Estudante');
    expect(profissaoDoDado(100), 'À escolha do jogador');
  });

  test('ajudante: raça 1d6, sexo, nome, 3d6 em ordem, profissão', () {
    final d = ScriptedDice([2, 1, 3, 3, 10, 14, 6, 12, 9, 17, 52]);
    final a = GeradorDeAjudantes(d).ajudante();
    expect(d.calls.first, '1d6');
    expect(a.pessoa.raca, RacaNpc.anao);
    expect(a.pessoa.nome.nome, 'Gilthan');
    expect(a.valores, [10, 14, 6, 12, 9, 17]);
    expect(a.profissao, 'Pescador');
    // CON 6 dá −1: 3 PV. DES 14 dá +1: CA 11.
    expect(a.pontosDeVida, 3);
    expect(a.ca, 11);
    final ficha = Map.fromEntries(a.campos())['Ficha']!;
    expect(ficha, contains('JPD 5'));
    expect(ficha, contains('JPC 3'));
    expect(ficha, contains('JPS 4'));
    expect(ficha, contains('2 idiomas'));
    expect(a.titulo, 'Gilthan, pescador');
  });

  test('raças do Livro II rolam 1d8', () {
    final d = ScriptedDice([8], depois: DiceRoller.withSeed(1));
    final a = GeradorDeAjudantes(d).ajudante(comRacasDoLivroII: true);
    expect(d.calls.first, '1d8');
    expect(a.pessoa.raca, RacaNpc.gnomo);
  });

  test('pilhagem: três vezes na A3.3, com as quantidades roladas', () {
    final d = ScriptedDice([57, 4, 85, 7, 95]);
    final p = GeradorDeAjudantes(d).pilhar('Gilthan');
    expect(p.achados.map((a) => a.$2), [
      '6 (1d4+2) tochas',
      'Arco curto com 9 (2d6+2) flechas (dano 1d6)',
      'Um item desta tabela, à escolha',
    ]);
    expect(d.calls, ['1d100', '1d4', '1d100', '2d6', '1d100']);
  });

  test('ajudantes e pilhagens com sementes nunca falham', () {
    for (var s = 0; s < 200; s++) {
      final g = GeradorDeAjudantes(DiceRoller.withSeed(s));
      final a = g.ajudante(comRacasDoLivroII: s.isOdd);
      expect(a.pontosDeVida, greaterThanOrEqualTo(1));
      expect(g.pilhar(a.pessoa.nome.nome).achados, hasLength(3));
    }
  });

  group('XP da aventura', () {
    test('exemplo do LB1: 2 DV com 2 habilidades dá 65', () {
      const x = XpDaAventura(
        inimigos: [InimigoDerrotado(dv: 2, habilidades: 2)],
        personagens: 1,
      );
      expect(x.total, 65);
    });

    test('mago de 5º nível dá 205; ladrão, 175 (p.150)', () {
      expect(
        const InimigoDerrotado(
          dv: 5,
          personagemDoMestre: true,
          conjuraMagias: true,
        ).xpDeCada,
        205,
      );
      expect(
        const InimigoDerrotado(dv: 5, personagemDoMestre: true).xpDeCada,
        175,
      );
    });

    test('soma monstros e tesouro e divide entre os personagens', () {
      const x = XpDaAventura(
        inimigos: [
          InimigoDerrotado(quantidade: 6, dv: 1),
          InimigoDerrotado(dv: 0),
        ],
        tesouro: 265,
        personagens: 4,
      );
      expect(x.xpDosInimigos, 95);
      expect(x.total, 360);
      expect(x.porPersonagem, 90);
      expect(x.campos().first.key, '6 × monstro de 1 DV');
      expect(x.campos().first.value, '15 XP cada, 90 XP');
      expect(
        const XpDaAventura(inimigos: [InimigoDerrotado()]).campos().last.value,
        '3 XP para cada um (sobram 3)',
      );
    });
  });
}
