// Animais em viagem (Guia de Campanha Ermos, Tabela 2.6, p.29-31).

import 'package:dungeon_forge/enums/exploration_enums.dart';
import 'package:dungeon_forge/services/exploration/animais_em_viagem.dart';
import 'package:dungeon_forge/services/exploration/jornada_ermos.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../utils/scripted_dice.dart';

void main() {
  group('Tabela 2.6 (p.29)', () {
    test('movimento, moedas, veículos e rações como o livro', () {
      final linhas = {
        for (final a in AnimalDeViagem.values)
          a: (a.movimento, a.moedas, a.puxaVeiculo, a.racoes),
      };
      expect(linhas, {
        AnimalDeViagem.cavaloDeTracao: (12, 4500, true, 4),
        AnimalDeViagem.cavaloDeMontaria: (12, 3000, false, 4),
        AnimalDeViagem.cavaloDeGuerra: (12, 4000, false, 4),
        AnimalDeViagem.ponei: (9, 1500, true, 3),
        AnimalDeViagem.poneiDeGuerra: (9, 1500, false, 3),
        AnimalDeViagem.jumentoOuMula: (9, 2000, false, 4),
        AnimalDeViagem.bufalo: (9, 4000, true, 6),
        AnimalDeViagem.camelo: (9, 3000, false, 10),
        AnimalDeViagem.elefante: (9, 5000, true, 15),
        AnimalDeViagem.parelhaDeCaes: (12, 2000, true, 2),
        AnimalDeViagem.boiOuIaque: (9, 2000, true, 4),
      });
    });

    test('moral do LB3 (p.15-18); boi e iaque não têm ficha', () {
      expect(AnimalDeViagem.cavaloDeTracao.moral, 6);
      expect(AnimalDeViagem.cavaloDeGuerra.moral, 9);
      expect(AnimalDeViagem.bufalo.moral, 5);
      expect(AnimalDeViagem.parelhaDeCaes.moral, 8); // o do cão
      expect(AnimalDeViagem.boiOuIaque.moral, isNull);
    });

    test('montado: um montador leva metade da carga, dois levam tudo', () {
      expect(AnimalDeViagem.cavaloDeMontaria.cargaMontado(0), 3000);
      expect(AnimalDeViagem.cavaloDeMontaria.cargaMontado(1), 1500);
      expect(AnimalDeViagem.cavaloDeMontaria.cargaMontado(2), 0);
      // Montaria é quem tem carga com montador na ficha do LB3.
      expect(
        {
          for (final a in AnimalDeViagem.values)
            if (a.montaria) a,
        },
        {
          AnimalDeViagem.cavaloDeMontaria,
          AnimalDeViagem.cavaloDeGuerra,
          AnimalDeViagem.ponei,
          AnimalDeViagem.poneiDeGuerra,
          AnimalDeViagem.jumentoOuMula,
          AnimalDeViagem.camelo,
          AnimalDeViagem.elefante,
        },
      );
    });
  });

  group('Grupo de animais', () {
    final grupo = {
      AnimalDeViagem.cavaloDeMontaria: 2,
      AnimalDeViagem.jumentoOuMula: 1,
    };

    test('soma moedas e rações e pega o menor movimento', () {
      expect(AnimaisEmViagem.moedas(grupo), 8000);
      expect(AnimaisEmViagem.racoesPorDia(grupo), 12);
      expect(AnimaisEmViagem.menorMovimento(grupo), 9);
      expect(AnimaisEmViagem.menorMovimento({}), isNull);
    });

    test('geleira força quem não é iaque nem cão de trenó (p.30)', () {
      final avisos = AnimaisEmViagem.avisos(
        {...grupo, AnimalDeViagem.boiOuIaque: 1},
        terreno: HexTerrain.glacier,
        clima: ClimaHex.polar,
        caminho: CaminhoHex.nenhum,
        segundoDiaDeMarcha: false,
      );
      expect(avisos.first, contains('Cavalo de Montaria, Jumento ou Mula'));
      expect(avisos.first, isNot(contains('Boi')));
    });

    test('forçados pelo Hex e pela marcha: só esses testam (p.30)', () {
      final todos = {...grupo, AnimalDeViagem.boiOuIaque: 1};
      Set<AnimalDeViagem> forcados(HexTerrain t, {bool marcha = false}) =>
          AnimaisEmViagem.forcados(
            todos,
            terreno: t,
            segundoDiaDeMarcha: marcha,
          ).toSet();
      expect(forcados(HexTerrain.glacier), {
        AnimalDeViagem.cavaloDeMontaria,
        AnimalDeViagem.jumentoOuMula,
      });
      expect(forcados(HexTerrain.plain), isEmpty);
      expect(forcados(HexTerrain.plain, marcha: true), todos.keys.toSet());
    });

    test('segundo dia seguido de marcha força os animais (p.30)', () {
      final avisos = AnimaisEmViagem.avisos(
        grupo,
        terreno: HexTerrain.plain,
        clima: ClimaHex.temperado,
        caminho: CaminhoHex.estrada,
        segundoDiaDeMarcha: true,
      );
      expect(avisos.single, contains('2º dia seguido'));
    });

    test('veículo de rodas só em estrada (p.30)', () {
      final puxa = {AnimalDeViagem.cavaloDeTracao: 2};
      List<String> em(CaminhoHex c) => AnimaisEmViagem.avisos(
        puxa,
        terreno: HexTerrain.plain,
        clima: ClimaHex.temperado,
        caminho: c,
        segundoDiaDeMarcha: false,
      );
      expect(em(CaminhoHex.trilha).single, contains('estrada'));
      expect(em(CaminhoHex.estrada), isEmpty);
    });

    test('elefante: deserto, montanha e floresta fria (p.30)', () {
      final e = {AnimalDeViagem.elefante: 1};
      List<String> em(HexTerrain t, ClimaHex c) => AnimaisEmViagem.avisos(
        e,
        terreno: t,
        clima: c,
        caminho: CaminhoHex.estrada,
        segundoDiaDeMarcha: false,
      );
      expect(em(HexTerrain.desert, ClimaHex.tropical), isNotEmpty);
      expect(em(HexTerrain.mountain, ClimaHex.tropical), isNotEmpty);
      expect(em(HexTerrain.forest, ClimaHex.temperado), isNotEmpty);
      expect(em(HexTerrain.forest, ClimaHex.tropical), isEmpty);
      expect(em(HexTerrain.plain, ClimaHex.tropical), isEmpty);
    });
  });

  group('Teste de moral (p.30-31; LB1 p.86)', () {
    test('forçado: 2d6 até o moral aguenta, acima foge ou empaca', () {
      final s = AnimaisEmViagem(ScriptedDice([7, 8]));
      final ok = s.testarMoral(
        AnimalDeViagem.cavaloDeMontaria,
        MotivoDoMoral.forcado,
      );
      expect(ok, contains('moral 7, 2d6: 7'));
      expect(ok, contains('obedece'));
      final falha = s.testarMoral(
        AnimalDeViagem.cavaloDeMontaria,
        MotivoDoMoral.forcado,
      );
      expect(falha, contains('2d6: 8'));
      expect(falha, contains('empaca'));
    });

    test('perigo: falha foge ou fica agitado; os de guerra têm nota', () {
      final s = AnimaisEmViagem(ScriptedDice([12, 2]));
      expect(
        s.testarMoral(AnimalDeViagem.camelo, MotivoDoMoral.perigo),
        contains('agitado'),
      );
      expect(
        s.testarMoral(AnimalDeViagem.cavaloDeGuerra, MotivoDoMoral.perigo),
        contains('só se pressente'),
      );
    });

    test('sem moral no LB3 não rola: o Mestre decide', () {
      final dados = ScriptedDice([]);
      final t = AnimaisEmViagem(
        dados,
      ).testarMoral(AnimalDeViagem.boiOuIaque, MotivoDoMoral.forcado);
      expect(t, contains('Mestre'));
      expect(dados.calls, isEmpty);
    });
  });

  test('os animais e a marcha de ontem voltam do JSON', () {
    final d = DiaDeViagem()
      ..animais = {AnimalDeViagem.camelo: 3}
      ..marchouOntem = true;
    final volta = DiaDeViagem.fromJson(d.toJson());
    expect(volta.animais, {AnimalDeViagem.camelo: 3});
    expect(volta.marchouOntem, isTrue);
    final antigo = DiaDeViagem().toJson()
      ..remove('animais')
      ..remove('marchouOntem');
    expect(DiaDeViagem.fromJson(antigo).animais, isEmpty);
  });

  test('acampar guarda se o grupo marchou hoje', () {
    final d = DiaDeViagem()..gastar(2, emMarcha: true);
    d.novoDia();
    expect(d.marchouOntem, isTrue);
    d.novoDia();
    expect(d.marchouOntem, isFalse);
  });
}
