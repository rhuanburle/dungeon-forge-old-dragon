// Viagem de Hex em Hex (Guia de Campanha Ermos, cap. 2 e 4).

import 'package:dungeon_forge/enums/exploration_enums.dart';
import 'package:dungeon_forge/enums/table_enums.dart';
import 'package:dungeon_forge/services/exploration/clima_ermos.dart';
import 'package:dungeon_forge/services/exploration/jornada_ermos.dart';
import 'package:dungeon_forge/utils/dice_roller.dart';
import 'package:flutter_test/flutter_test.dart';

class _Dados extends DiceRoller {
  _Dados(List<int> r) : _r = List.of(r);
  final List<int> _r;

  @override
  int rollDice(int times, int sides) {
    final v = _r.removeAt(0);
    expect(v, inInclusiveRange(times, times * sides));
    return v;
  }
}

void main() {
  group('Tabela 4.2, terreno e periculosidade (p.47)', () {
    test('1-3 repete o terreno e a periculosidade', () {
      for (final clima in ClimaHex.values) {
        for (final d in [1, 2, 3]) {
          expect(
            JornadaErmos.proximo(
              HexTerrain.forest,
              clima,
              DangerLevel.dangerous,
              d,
            ),
            (HexTerrain.forest, DangerLevel.dangerous),
          );
        }
      }
    });

    test('no clima tropical a Geleira com 1-3 vira Pântano', () {
      expect(
        JornadaErmos.proximo(
          HexTerrain.glacier,
          ClimaHex.tropical,
          DangerLevel.normal,
          2,
        ).$1,
        HexTerrain.swamp,
      );
    });

    test('4 mantém, 5 baixa e 6 sobe a periculosidade', () {
      const c = ClimaHex.temperado;
      expect(
        JornadaErmos.proximo(HexTerrain.plain, c, DangerLevel.dangerous, 4),
        (HexTerrain.forest, DangerLevel.dangerous),
      );
      expect(
        JornadaErmos.proximo(HexTerrain.plain, c, DangerLevel.dangerous, 5),
        (HexTerrain.swamp, DangerLevel.normal),
      );
      expect(
        JornadaErmos.proximo(HexTerrain.plain, c, DangerLevel.dangerous, 6),
        (HexTerrain.hill, DangerLevel.extreme),
      );
      // Não passa de Extremo nem cai abaixo de Normal.
      expect(
        JornadaErmos.proximo(HexTerrain.plain, c, DangerLevel.extreme, 6).$2,
        DangerLevel.extreme,
      );
      expect(
        JornadaErmos.proximo(HexTerrain.plain, c, DangerLevel.normal, 5).$2,
        DangerLevel.normal,
      );
    });

    test('colunas conferidas com o livro', () {
      List<HexTerrain> col(ClimaHex c, HexTerrain t) =>
          JornadaErmos.tabela42[c]![t]!;
      expect(col(ClimaHex.polar, HexTerrain.ocean), [
        HexTerrain.glacier,
        HexTerrain.plain,
        HexTerrain.hill,
      ]);
      expect(col(ClimaHex.temperado, HexTerrain.mountain), [
        HexTerrain.hill,
        HexTerrain.forest,
        HexTerrain.glacier,
      ]);
      expect(col(ClimaHex.tropical, HexTerrain.desert), [
        HexTerrain.plain,
        HexTerrain.hill,
        HexTerrain.forest,
      ]);
      for (final c in ClimaHex.values) {
        expect(
          JornadaErmos.tabela42[c]!.keys.toSet(),
          HexTerrain.values.toSet(),
        );
      }
    });
  });

  group('Custo de entrada (Tabela 2.2, p.20)', () {
    test('custo por terreno; oceano fica de fora', () {
      expect(
        {for (final t in HexTerrain.values) t: JornadaErmos.custoBase(t)},
        {
          HexTerrain.plain: 1,
          HexTerrain.hill: 2,
          HexTerrain.forest: 2,
          HexTerrain.desert: 2,
          HexTerrain.glacier: 3,
          HexTerrain.swamp: 3,
          HexTerrain.mountain: 4,
          HexTerrain.ocean: null,
        },
      );
    });

    test('trilha -1, estrada -2, nunca abaixo de 1; marcha pela metade', () {
      expect(
        JornadaErmos.custo(HexTerrain.mountain, caminho: CaminhoHex.trilha),
        3,
      );
      expect(
        JornadaErmos.custo(HexTerrain.forest, caminho: CaminhoHex.estrada),
        1,
      );
      expect(
        JornadaErmos.custo(
          HexTerrain.forest,
          caminho: CaminhoHex.estrada,
          marcha: true,
        ),
        0.5,
      );
      expect(JornadaErmos.custo(HexTerrain.mountain, marcha: true), 2);
      expect(pontosLegiveis(0.5), '0,5');
      expect(pontosLegiveis(2), '2');
    });
  });

  group('Luz natural (Tabela 2.4, p.25)', () {
    const m = PeriodoDaViagem.manha;
    const t = PeriodoDaViagem.tarde;
    const n = PeriodoDaViagem.noite;
    const md = PeriodoDaViagem.madrugada;
    Set<PeriodoDaViagem> comLuz(ClimaHex c, Estacao e) => {
      for (final p in PeriodoDaViagem.values)
        if (JornadaErmos.luzNatural(c, e, p)) p,
    };

    test('polar: só o verão tem luz o dia todo, o inverno nunca', () {
      expect(comLuz(ClimaHex.polar, Estacao.primavera), {t, n});
      expect(comLuz(ClimaHex.polar, Estacao.verao), {m, t, n, md});
      expect(comLuz(ClimaHex.polar, Estacao.outono), {t});
      expect(comLuz(ClimaHex.polar, Estacao.inverno), isEmpty);
    });

    test('temperado: a madrugada é sempre escura', () {
      expect(comLuz(ClimaHex.temperado, Estacao.primavera), {m, t});
      expect(comLuz(ClimaHex.temperado, Estacao.verao), {m, t, n});
      expect(comLuz(ClimaHex.temperado, Estacao.outono), {m, t});
      expect(comLuz(ClimaHex.temperado, Estacao.inverno), {t});
    });

    test('tropical: manhã e tarde em qualquer estação', () {
      for (final e in Estacao.values) {
        expect(comLuz(ClimaHex.tropical, e), {m, t});
      }
    });

    test('a tabela liga as chaves da navegação (Tabela 2.3, p.24)', () {
      final d = DiaDeViagem()
        ..clima = ClimaHex.polar
        ..estacao = Estacao.inverno
        ..periodo = m
        ..aplicarLuzNatural();
      // De dia sem luz: -2; à noite sem luz: -4, sem somar os dois.
      expect((d.semLuz, d.noite), (true, false));
      d
        ..periodo = n
        ..aplicarLuzNatural();
      expect((d.semLuz, d.noite), (false, true));
      // Sol da meia-noite: viajar de noite no verão polar não perde nada.
      d
        ..estacao = Estacao.verao
        ..aplicarLuzNatural();
      expect((d.semLuz, d.noite), (false, false));
      expect(d.luzNatural, isTrue);
    });

    test('o dia novo começa de manhã, com a luz da manhã', () {
      final d = DiaDeViagem()
        ..clima = ClimaHex.temperado
        ..estacao = Estacao.inverno
        ..periodo = n
        ..aplicarLuzNatural();
      expect(d.noite, isTrue);
      d.novoDia();
      expect(d.periodo, m);
      expect((d.semLuz, d.noite), (true, false));
    });

    test('chave mexida à mão não volta pela tabela até escolher período', () {
      final d = DiaDeViagem()..mudarNoite(true);
      expect(d.luzManual, isTrue);
      // Trocar clima ou estação não apaga a noite posta pelo Mestre.
      d
        ..clima = ClimaHex.tropical
        ..aplicarLuzNatural();
      expect(d.noite, isTrue);
      // Depois de acampar é manhã: a noite posta à mão não passa adiante
      // (a escuridão posta à mão passa; ver o teste do acampamento).
      d.novoDia();
      expect((d.periodo, d.noite, d.luzManual), (m, false, false));
      // Escolher o período volta a valer a tabela.
      d.escolherPeriodo(t);
      expect((d.luzManual, d.semLuz, d.noite), (false, false, false));
      d.mudarSemLuz(true);
      expect((d.luzManual, d.semLuz), (true, true));
    });

    test('sessão antiga com a chave ligada fica à mão', () {
      final antigo = (DiaDeViagem()..noite = true).toJson()
        ..remove('periodo')
        ..remove('luzManual');
      final d = DiaDeViagem.fromJson(antigo)
        ..clima = ClimaHex.polar
        ..aplicarLuzNatural();
      expect((d.luzManual, d.noite), (true, true));
      final semChave = DiaDeViagem().toJson()
        ..remove('periodo')
        ..remove('luzManual');
      expect(DiaDeViagem.fromJson(semChave).luzManual, isFalse);
      final manual = DiaDeViagem()..mudarSemLuz(true);
      expect(DiaDeViagem.fromJson(manual.toJson()).luzManual, isTrue);
    });

    test('a noite posta à mão não atravessa o acampamento', () {
      final d = DiaDeViagem()
        ..periodo = PeriodoDaViagem.values.byName('noite')
        ..aplicarLuzNatural();
      expect(d.noite, isTrue);
      d.mudarSemLuz(false); // à mão: a marca liga, a noite continua
      expect((d.luzManual, d.noite), (true, true));
      d.novoDia();
      // De manhã não é noite; a escuridão posta à mão continua como estava.
      expect((d.noite, d.semLuz), (false, false));
      final fumaca = DiaDeViagem()..mudarSemLuz(true);
      fumaca.novoDia();
      expect(fumaca.semLuz, isTrue);
      // A noite posta à mão no inverno polar: de manhã volta a tabela, que
      // também não tem luz.
      final polar = DiaDeViagem()
        ..clima = ClimaHex.polar
        ..estacao = Estacao.values.byName('inverno')
        ..periodo = PeriodoDaViagem.values.byName('noite')
        ..mudarNoite(true);
      polar.novoDia();
      expect(
        (polar.semLuz, polar.noite, polar.luzManual),
        (true, false, false),
      );
    });

    test('a escuridão da tabela não vira escuridão à mão no dia novo', () {
      final d = DiaDeViagem()
        ..clima = ClimaHex.polar
        ..estacao = Estacao.values.byName('inverno')
        ..periodo = PeriodoDaViagem.values.byName('tarde')
        ..aplicarLuzNatural();
      expect(d.semLuz, isTrue);
      d
        ..mudarNoite(true)
        ..novoDia();
      expect(d.luzManual, isFalse);
      // E a escuridão posta à mão continua passando, inclusive pelo JSON.
      final fumaca = DiaDeViagem()..mudarSemLuz(true);
      final volta = DiaDeViagem.fromJson(fumaca.toJson())..novoDia();
      expect((volta.semLuz, volta.luzManual), (true, true));
      final semAMarcaNova = fumaca.toJson()..remove('escuridaoAMao');
      expect(DiaDeViagem.fromJson(semAMarcaNova).escuridaoAMao, isTrue);
    });

    test('com período salvo e sem a marca, as chaves vêm da tabela', () {
      final pelaTabela =
          (DiaDeViagem()
                ..periodo = PeriodoDaViagem.values.byName('noite')
                ..aplicarLuzNatural())
              .toJson()
            ..remove('luzManual');
      expect(pelaTabela['noite'], isTrue);
      expect(DiaDeViagem.fromJson(pelaTabela).luzManual, isFalse);
    });

    test('o período volta do JSON; sessão antiga abre de manhã', () {
      final d = DiaDeViagem()..periodo = md;
      expect(DiaDeViagem.fromJson(d.toJson()).periodo, md);
      final antigo = DiaDeViagem().toJson()..remove('periodo');
      expect(DiaDeViagem.fromJson(antigo).periodo, m);
    });
  });

  group('Navegação (Tabela 2.3, p.24)', () {
    test('redutores do terreno e das condições', () {
      expect(JornadaErmos.redutor(HexTerrain.plain), 1);
      expect(JornadaErmos.redutor(HexTerrain.mountain), 4);
      // Exemplo do livro: floresta à noite, -6.
      expect(JornadaErmos.redutor(HexTerrain.forest, noite: true), 6);
      expect(
        JornadaErmos.redutor(HexTerrain.swamp, nevoeiro: true, semLuz: true),
        9,
      );
    });

    test('2 ou mais segue; 1 ou menos se perde, com o desvio do diagrama', () {
      expect(const Navegacao(7, 6).perdido, isTrue); // exemplo do livro
      expect(const Navegacao(8, 6).perdido, isFalse);
      expect(const Navegacao(7, 6).direcao, contains('um lado à direita'));
      expect(const Navegacao(6, 6).direcao, contains('um lado à esquerda'));
      expect(const Navegacao(5, 6).direcao, contains('dois lados à esquerda'));
      expect(const Navegacao(4, 6).direcao, contains('dois lados à direita'));
      expect(const Navegacao(2, 6).direcao, contains('oposta'));
    });

    test('seguir rola o Hex e a navegação no terreno adentrado', () {
      final passo = JornadaErmos(_Dados([6, 9])).seguir(
        atual: HexTerrain.plain,
        clima: ClimaHex.temperado,
        perigo: DangerLevel.normal,
      );
      expect(passo.terreno, HexTerrain.hill);
      expect(passo.perigo, DangerLevel.dangerous);
      expect(passo.navegacao!.redutor, 2); // colina
      expect(passo.navegacao!.perdido, isFalse);
      expect(passo.custo, 2);
      expect(passo.textoDoHex, contains('sobe para Perigoso'));

      final guiado = JornadaErmos(_Dados([2])).seguir(
        atual: HexTerrain.plain,
        clima: ClimaHex.temperado,
        perigo: DangerLevel.normal,
        navegacaoLivre: false,
      );
      expect(guiado.navegacao, isNull);
    });
  });

  group('Dia de viagem (p.19-23)', () {
    test('sem descanso depois da metade dos pontos, exaustão', () {
      final d = DiaDeViagem()..pontosDoDia = 9;
      d.gastar(4, emMarcha: false);
      expect(d.exausto, isFalse);
      d.gastar(1, emMarcha: false);
      expect(d.exausto, isTrue);
      expect(d.descansar(), isTrue);
      expect(d.exausto, isFalse);
      expect(d.restante, 3);
      d.novoDia();
      expect(d.restante, 9);
      expect(d.gastosNoDescanso, isNull);
    });

    test('o descanso que conta é o da segunda metade (p.22)', () {
      final d = DiaDeViagem()..pontosDoDia = 9;
      expect(d.descansar(), isTrue);
      expect(d.descansouNaSegundaMetade, isFalse);
      d.gastar(4, emMarcha: false);
      expect(d.exausto, isTrue, reason: '5 de 9 gastos, descanso cedo');
      expect(d.descansar(), isTrue);
      expect(d.exausto, isFalse);
    });

    test('metade dos pontos em marcha cansa até descanso dobrado (p.21)', () {
      final d = DiaDeViagem()..pontosDoDia = 9;
      d.gastar(2, emMarcha: true);
      expect(d.exausto, isFalse);
      expect(d.custoDoDescanso, 2, reason: 'marchou, descanso dobrado');
      d.gastar(2.5, emMarcha: true);
      expect(d.exaustoDaMarcha, isTrue);
      expect(d.motivoDaExaustao, contains('marcha'));
      expect(d.descansar(), isTrue);
      expect(d.restante, 2.5);
      expect(d.exausto, isFalse);
      expect(d.custoDoDescanso, 1, reason: 'sem marcha desde o descanso');
    });

    test('o custo do descanso segue a marcha feita, não a chave', () {
      final d = DiaDeViagem()..pontosDoDia = 9;
      d.marcha = true;
      expect(d.custoDoDescanso, 1, reason: 'chave ligada, nada andado');
      d.gastar(1, emMarcha: true);
      d.marcha = false;
      expect(d.custoDoDescanso, 2, reason: 'marchou e desligou a chave');
    });

    test('o desvio vale nos Hex seguintes até outra falha (p.24)', () {
      final d = DiaDeViagem();
      expect(d.navegar(const Navegacao(3, 2)), contains('perdido'));
      expect(d.desvio, 'um lado à direita da direção desejada');
      final depois = d.navegar(const Navegacao(9, 2));
      expect(depois, contains('mantém o desvio'));
      expect(depois, contains('um lado à direita'));
      d.navegar(const Navegacao(2, 2));
      expect(d.desvio, 'um lado à esquerda da direção desejada');
      d.novoDia();
      expect(d.desvio, isNotNull, reason: 'acampar não acha o caminho');
    });

    test('Reorientar: 1 ponto, novo teste e conta como descanso (p.24)', () {
      final d = DiaDeViagem()..pontosDoDia = 9;
      d.gastar(5, emMarcha: false);
      d.desvio = 'na direção oposta à desejada';
      final falha = d.reorientar(const Navegacao(3, 2))!;
      expect(falha, contains('o desvio continua'));
      expect(d.desvio, isNotNull);
      expect(d.restante, 3);
      expect(d.exausto, isFalse, reason: 'reorientar também descansa');
      final certo = d.reorientar(const Navegacao(8, 2))!;
      expect(certo, contains('aponta a direção certa'));
      expect(d.desvio, isNull);
      d.gastar(1.5, emMarcha: false);
      expect(d.restante, 0.5);
      expect(d.reorientar(const Navegacao(8, 2)), isNull);
    });

    test('entrar agora, amanhã, nunca a pé ou só de barco (p.20)', () {
      final d = DiaDeViagem()..pontosDoDia = 3;
      EntradaNoHex entrada(HexTerrain de, HexTerrain para, double? custo) =>
          JornadaErmos.entrada(atual: de, destino: para, custo: custo, dia: d);
      final f = HexTerrain.forest;
      expect(entrada(f, HexTerrain.plain, 1), EntradaNoHex.entra);
      expect(entrada(f, HexTerrain.mountain, 4), EntradaNoHex.alemDoDia);
      expect(entrada(f, HexTerrain.ocean, null), EntradaNoHex.costa);
      expect(
        entrada(HexTerrain.ocean, HexTerrain.ocean, null),
        EntradaNoHex.entra,
      );
      d.gastar(2, emMarcha: false);
      expect(entrada(f, HexTerrain.forest, 2), EntradaNoHex.amanha);
    });

    test('o Hex pendente volta do JSON sem a navegação', () {
      const passo = PassoDaJornada(
        dadoDoHex: 6,
        terreno: HexTerrain.mountain,
        perigo: DangerLevel.dangerous,
        perigoAnterior: DangerLevel.normal,
        navegacao: Navegacao(7, 4),
        custo: 4,
      );
      final volta = PassoDaJornada.fromJson(passo.toJson());
      expect(volta.toJson(), passo.toJson());
      expect(volta.navegacao, isNull, reason: 'rolada de novo ao entrar');
      expect(volta.comNavegacao(const Navegacao(9, 4)).navegacao?.total, 5);
    });

    test('o dia volta igual do JSON', () {
      final d = DiaDeViagem()
        ..clima = ClimaHex.polar
        ..perigo = DangerLevel.extreme
        ..caminho = CaminhoHex.trilha
        ..gastos = 2.5
        ..gastosEmMarcha = 1.5
        ..gastosNoDescanso = 1
        ..marchaNoDescanso = 0.5
        ..desvio = 'na direção oposta à desejada'
        ..noite = true;
      expect(DiaDeViagem.fromJson(d.toJson()).toJson(), d.toJson());
    });

    test('o tempo, a estação e o registro voltam do JSON', () {
      final d = DiaDeViagem()
        ..estacao = Estacao.inverno
        ..tempo = ClimaErmos(
          _Dados([2, 4, 5]),
        ).rolar(clima: ClimaHex.temperado, estacao: Estacao.inverno)
        ..colunaDoTempo = ColunaDoTempo.chuvoso
        ..variacaoDeTemperatura = true
        ..rangerOuDruida = true
        ..pessoas = 3
        ..rastrear = 2
        ..pescasNoHex = 1
        ..periodosExpostos = 2
        ..diasDePrivacao = 3
        ..registro = ['Noite: nada.'];
      final volta = DiaDeViagem.fromJson(d.toJson());
      expect(volta.toJson(), d.toJson());
      expect(volta.tempo!.tempo, Tempo.nevasca);
    });

    test('sessão de antes do clima abre com os valores de início', () {
      final antigo = DiaDeViagem().toJson()
        ..removeWhere(
          (k, _) => const {
            'estacao',
            'tempo',
            'colunaDoTempo',
            'variacaoDeTemperatura',
            'rangerOuDruida',
            'pessoas',
            'rastrear',
            'pescasNoHex',
            'periodosExpostos',
            'diasDePrivacao',
            'registro',
          }.contains(k),
        );
      final d = DiaDeViagem.fromJson(antigo);
      expect(d.estacao, Estacao.primavera);
      expect(d.tempo, isNull);
      expect(d.registro, isEmpty);
    });

    test('tempestade do dia tira 4 da navegação sem a chave', () {
      final d = DiaDeViagem()
        ..tempo = ClimaErmos(
          _Dados([2, 6]),
        ).rolar(clima: ClimaHex.temperado, estacao: Estacao.primavera);
      expect(d.tempo!.tempo, Tempo.tempestade);
      expect(d.nevoeiro, isFalse);
      final n = JornadaErmos(_Dados([9])).navegar(HexTerrain.plain, d)!;
      expect(n.redutor, 1 + 4);
    });
  });
}
