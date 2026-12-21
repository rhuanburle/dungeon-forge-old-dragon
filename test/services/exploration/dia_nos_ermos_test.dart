// Acampar, forragear, caçar, pescar, procurar água e privação (Guia de
// Campanha Ermos, p.25-37) e a Tabela 4.2A (p.48).

import 'package:dungeon_forge/enums/exploration_enums.dart';
import 'package:dungeon_forge/services/exploration/clima_ermos.dart';
import 'package:dungeon_forge/services/exploration/dia_nos_ermos.dart';
import 'package:dungeon_forge/services/exploration/jornada_ermos.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../utils/scripted_dice.dart';

void main() {
  const temperado = ClimaHex.temperado;

  group('Acampar (Tabela 2.5, p.26-27)', () {
    test('1-2 seguro rola 1d12; 3-5 normal, 1d6; 6 perigoso, 1d4', () {
      final seguro = SobrevivenciaErmos(ScriptedDice([2, 7])).acampar();
      expect(seguro.tipo, TipoDeAcampamento.seguro);
      expect(seguro.ocorrencia, OcorrenciaDaNoite.nada);
      final normal = SobrevivenciaErmos(ScriptedDice([4, 2])).acampar();
      expect(normal.tipo, TipoDeAcampamento.normal);
      expect(normal.ocorrencia, OcorrenciaDaNoite.ocorrencia);
      final d = ScriptedDice([6, 1]);
      final perigoso = SobrevivenciaErmos(d).acampar();
      expect(perigoso.tipo, TipoDeAcampamento.perigoso);
      expect(perigoso.ocorrencia, OcorrenciaDaNoite.encontro);
      expect(d.calls, ['1d6', '1d4']);
    });

    test('ranger ou druida no grupo: seguro sem teste', () {
      final d = ScriptedDice([3]);
      final n = SobrevivenciaErmos(d).acampar(rangerOuDruida: true);
      expect(n.tipo, TipoDeAcampamento.seguro);
      expect(n.dadoDoTeste, isNull);
      expect(d.calls, ['1d12']);
      expect(n.texto, contains('Ranger'));
    });

    test('interrupção do sono avisa a chance de exaustão', () {
      final n = SobrevivenciaErmos(ScriptedDice([4, 1])).acampar();
      expect(n.texto, contains('1-2 em 1d6'));
      final calma = SobrevivenciaErmos(ScriptedDice([4, 5])).acampar();
      expect(calma.texto, isNot(contains('1-2 em 1d6')));
    });
  });

  group('Forragear (Tabela 2.7, p.33)', () {
    test('chances do clima temperado e os ajustes de clima', () {
      int? c(HexTerrain t, Estacao e, [ClimaHex clima = temperado]) =>
          SobrevivenciaErmos.chanceDeForragear(t, e, clima);
      expect(c(HexTerrain.plain, Estacao.verao), 5);
      expect(c(HexTerrain.forest, Estacao.inverno), 4);
      expect(c(HexTerrain.swamp, Estacao.inverno), 2);
      expect(c(HexTerrain.hill, Estacao.outono, ClimaHex.tropical), 5);
      expect(c(HexTerrain.mountain, Estacao.primavera, ClimaHex.polar), 1);
      expect(c(HexTerrain.mountain, Estacao.inverno, ClimaHex.polar), 0);
      expect(c(HexTerrain.ocean, Estacao.verao), isNull);
    });

    test('cada pessoa rola; sucesso dá 1 ração', () {
      final r = SobrevivenciaErmos(ScriptedDice([2, 5, 1])).forragear(
        terreno: HexTerrain.plain,
        estacao: Estacao.primavera,
        clima: temperado,
        pessoas: 3,
      );
      expect(r.racoes, 2);
      expect(r.custo, 1);
      expect(r.texto, contains('1-4 em 1d6'));
    });

    test('o ranger soma Rastrear à chance e forrageia uma ração por '
        'ponto', () {
      // Pântano no inverno (1-2) com Rastrear 3: 1-5, 3 rações.
      final r = SobrevivenciaErmos(ScriptedDice([5])).forragear(
        terreno: HexTerrain.swamp,
        estacao: Estacao.inverno,
        clima: temperado,
        rastrear: 3,
      );
      expect(r.racoes, 3);
    });

    test('sem chance não rola nem gasta ponto', () {
      final d = ScriptedDice([]);
      final r = SobrevivenciaErmos(d).forragear(
        terreno: HexTerrain.mountain,
        estacao: Estacao.inverno,
        clima: ClimaHex.polar,
      );
      expect(r.custo, 0);
      expect(r.racoes, 0);
      final oceano = SobrevivenciaErmos(d).forragear(
        terreno: HexTerrain.ocean,
        estacao: Estacao.verao,
        clima: temperado,
      );
      expect(oceano.custo, 0);
    });
  });

  group('Caçar (Tabelas 2.8 e 2.9, p.33-34)', () {
    test('chances e ajustes', () {
      int? c(HexTerrain t, Estacao e, [ClimaHex clima = temperado]) =>
          SobrevivenciaErmos.chanceDeCacar(t, e, clima);
      expect(c(HexTerrain.swamp, Estacao.verao), 3);
      expect(c(HexTerrain.swamp, Estacao.verao, ClimaHex.tropical), 4);
      expect(c(HexTerrain.hill, Estacao.outono, ClimaHex.tropical), 4);
      expect(c(HexTerrain.desert, Estacao.inverno), 1);
    });

    test('custa 2 pontos e pede um teste extra de encontro', () {
      final r = SobrevivenciaErmos(ScriptedDice([5])).cacar(
        terreno: HexTerrain.forest,
        estacao: Estacao.verao,
        clima: temperado,
      );
      expect(r.custo, 2);
      expect(r.racoes, 0);
      expect(r.encontroExtra, isTrue);
    });

    test('o dado do teste escolhe a linha da Tabela 2.9', () {
      // Sozinho, 1d6: 3 em 1-3, linha 3: 1d4 rações.
      final d = ScriptedDice([3, 4]);
      final r = SobrevivenciaErmos(d).cacar(
        terreno: HexTerrain.forest,
        estacao: Estacao.verao,
        clima: temperado,
      );
      expect(r.racoes, 4);
      expect(d.calls, ['1d6', '1d4']);
    });

    test('dois ou mais: chance -2 e resultado +1', () {
      // Pântano tropical no verão: 1-4, em grupo 1-2. Dado 2, linha 3.
      final d = ScriptedDice([2, 3]);
      final r = SobrevivenciaErmos(d).cacar(
        terreno: HexTerrain.swamp,
        estacao: Estacao.verao,
        clima: ClimaHex.tropical,
        pessoas: 2,
      );
      expect(r.texto, contains('1-2 em 1d6'));
      expect(r.racoes, 3);
      expect(d.calls, ['1d6', '1d4']);
    });

    test('Tabela 2.9: 1, 2, 1d4, 2d6, 4d6, 6d6 e 6d10 com 7 ou mais', () {
      expect(SobrevivenciaErmos.racoesDaCaca(1), (0, 0, 1));
      expect(SobrevivenciaErmos.racoesDaCaca(2), (0, 0, 2));
      expect(SobrevivenciaErmos.racoesDaCaca(3), (1, 4, 0));
      expect(SobrevivenciaErmos.racoesDaCaca(4), (2, 6, 0));
      expect(SobrevivenciaErmos.racoesDaCaca(5), (4, 6, 0));
      expect(SobrevivenciaErmos.racoesDaCaca(6), (6, 6, 0));
      expect(SobrevivenciaErmos.racoesDaCaca(9), (6, 10, 0));
    });
  });

  group('Pescar (p.35)', () {
    test('sem água não se pesca', () {
      final r = SobrevivenciaErmos(
        ScriptedDice([]),
      ).pescar(terreno: HexTerrain.forest, comRio: false);
      expect(r.custo, 0);
    });

    test('1d6-1 sozinho, 1d6-2 em grupo, -1 por tentativa anterior', () {
      final so = SobrevivenciaErmos(
        ScriptedDice([4]),
      ).pescar(terreno: HexTerrain.swamp, comRio: false);
      expect(so.racoes, 3);
      final grupo = SobrevivenciaErmos(ScriptedDice([4, 1])).pescar(
        terreno: HexTerrain.forest,
        comRio: true,
        pessoas: 2,
        tentativasAnteriores: 1,
      );
      expect(grupo.racoes, 1, reason: '4-3 e 1-3, que não pesca nada');
      expect(grupo.custo, 1);
    });

    test('o ranger soma Rastrear ao que pesca', () {
      final r = SobrevivenciaErmos(
        ScriptedDice([1]),
      ).pescar(terreno: HexTerrain.ocean, comRio: false, rastrear: 3);
      expect(r.racoes, 3);
    });
  });

  group('Procurar água (Tabela 2.10, p.36)', () {
    test('rio ou geleira: água à vontade, sem teste', () {
      final d = ScriptedDice([]);
      final rio = SobrevivenciaErmos(d).procurarAgua(
        terreno: HexTerrain.forest,
        estacao: Estacao.verao,
        clima: temperado,
        comRio: true,
      );
      expect(rio.custo, 0);
      expect(rio.achou, isTrue);
      final gelo = SobrevivenciaErmos(d).procurarAgua(
        terreno: HexTerrain.glacier,
        estacao: Estacao.verao,
        clima: temperado,
        comRio: false,
      );
      expect(gelo.achou, isTrue);
    });

    test('polar e tropical melhoram a chance', () {
      expect(
        SobrevivenciaErmos.chanceDeAgua(
          HexTerrain.mountain,
          Estacao.primavera,
          ClimaHex.polar,
        ),
        3,
      );
      expect(
        SobrevivenciaErmos.chanceDeAgua(
          HexTerrain.hill,
          Estacao.outono,
          ClimaHex.tropical,
        ),
        3,
      );
    });

    test('deserto rola 2d6', () {
      final d = ScriptedDice([3]);
      final r = SobrevivenciaErmos(d).procurarAgua(
        terreno: HexTerrain.desert,
        estacao: Estacao.primavera,
        clima: ClimaHex.polar,
        comRio: false,
      );
      expect(d.calls, ['2d6']);
      expect(r.achou, isTrue);
      expect(r.texto, contains('2-3 em 2d6'));
    });
  });

  group('Testes cumulativos (p.17 e 37)', () {
    test('privação: chance de 1 em 1d6 por dia', () {
      final s = SobrevivenciaErmos(ScriptedDice([4, 5]));
      expect(s.privacao(4).sofreu, isTrue);
      expect(s.privacao(4).sofreu, isFalse);
    });

    test('exposição: hipotermia ou hipertermia por período', () {
      final frio = SobrevivenciaErmos(ScriptedDice([1])).exposicao(1);
      expect(frio.sofreu, isTrue);
      expect(frio.texto, contains('exaust'));
    });

    test(
      'exposição: qual extremidade congela, amputação e insolação (p.17)',
      () {
        final t = SobrevivenciaErmos(ScriptedDice([1])).exposicao(1).texto;
        expect(t, contains('1 nariz, 2 orelhas, 3-4 mãos, 5-6 pés'));
        expect(t, contains('amputada'));
        expect(t, contains('nenhuma atividade física'));
      },
    );
  });

  group('Tabela 4.2A, vegetação e solo (p.48)', () {
    test('um 1d6 para cada', () {
      final p = JornadaErmos(ScriptedDice([4, 6])).paisagem(HexTerrain.forest);
      expect(
        p,
        'Tabela 4.2A, 1d6: 4 e 6. Vegetação: pinheiros; solo: '
        'acidentado com ravinas.',
      );
    });

    test('todos os terrenos têm seis linhas', () {
      for (final t in HexTerrain.values) {
        for (var v = 1; v <= 6; v++) {
          expect(
            JornadaErmos(ScriptedDice([v, v])).paisagem(t),
            startsWith('Tabela 4.2A'),
          );
        }
      }
    });
  });
}
