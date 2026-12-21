// Clima do dia (Guia de Campanha Ermos, Tabelas 1.1 a 1.4, p.12-17).

import 'package:dungeon_forge/services/exploration/clima_ermos.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../utils/scripted_dice.dart';

void main() {
  group('Tabelas 1.1 a 1.3, o tempo do dia', () {
    test('primeiro dia: coluna Aberto, temperatura da estação', () {
      final d = ScriptedDice([7]);
      final t = ClimaErmos(
        d,
      ).rolar(clima: ClimaHex.temperado, estacao: Estacao.primavera);
      expect(t.coluna, ColunaDoTempo.aberto);
      expect(t.tempo, Tempo.bom);
      expect(t.temperatura, 20);
      expect(t.texto, startsWith('Tabela 1.2, coluna Aberto, 2d6: 7.'));
      expect(d.remaining, 0);
    });

    test('a coluna Chuvoso tem as próprias linhas', () {
      final t = ClimaErmos(ScriptedDice([5])).rolar(
        clima: ClimaHex.temperado,
        estacao: Estacao.verao,
        coluna: ColunaDoTempo.chuvoso,
      );
      expect(t.tempo, Tempo.ventania);
      expect(t.temperatura, 30);
    });

    test('no tropical as três colunas são primavera, inverno e outono', () {
      final t = ClimaErmos(
        ScriptedDice([5]),
      ).rolar(clima: ClimaHex.tropical, estacao: Estacao.inverno);
      expect(t.tempo, Tempo.nublado);
      expect(t.temperatura, 30);
    });

    test('inverno polar usa sempre a coluna Tempestuoso', () {
      final t = ClimaErmos(ScriptedDice([6, 1])).rolar(
        clima: ClimaHex.polar,
        estacao: Estacao.inverno,
        coluna: ColunaDoTempo.aberto,
      );
      expect(t.coluna, ColunaDoTempo.tempestuoso);
      expect(t.tempo, Tempo.neveForte);
      expect(t.temperatura, -10);
    });

    test('verão tropical usa sempre a coluna Tempestuoso', () {
      final d = ScriptedDice([2, 6]);
      final t = ClimaErmos(d).rolar(
        clima: ClimaHex.tropical,
        estacao: Estacao.verao,
        coluna: ColunaDoTempo.chuvoso,
      );
      expect(t.coluna, ColunaDoTempo.tempestuoso);
      expect(t.tempo, Tempo.furacao);
      expect(t.temperatura, 25);
      expect(d.remaining, 0, reason: 'o furacão rola a chance elétrica');
    });

    test('Nevasca marcada rola 1-4 em 1d6 e os centímetros', () {
      final d = ScriptedDice([2, 4, 5]);
      final t = ClimaErmos(
        d,
      ).rolar(clima: ClimaHex.temperado, estacao: Estacao.inverno);
      expect(t.tempo, Tempo.nevasca);
      expect(t.neveCm, 15);
      expect(t.texto, contains('15 cm'));
      expect(t.eletrica, isFalse);
      expect(d.remaining, 0);
    });

    test('falhou a chance de neve: fica a tempestade, que pode ser '
        'elétrica', () {
      final d = ScriptedDice([2, 5, 1]);
      final t = ClimaErmos(
        d,
      ).rolar(clima: ClimaHex.temperado, estacao: Estacao.inverno);
      expect(t.tempo, Tempo.tempestade);
      expect(t.neveCm, isNull);
      expect(t.eletrica, isTrue);
      expect(t.texto, contains('elétrica'));
    });

    test('Neve leve: 1-3 em 1d6 e 1d2 cm', () {
      final d = ScriptedDice([5, 3, 2]);
      final t = ClimaErmos(
        d,
      ).rolar(clima: ClimaHex.temperado, estacao: Estacao.inverno);
      expect(t.tempo, Tempo.neveLeve);
      expect(t.neveCm, 2);
    });

    test('Neve Forte da tabela neva sem rolar a chance: 1d3+1 cm', () {
      final d = ScriptedDice([5, 2]);
      final t = ClimaErmos(
        d,
      ).rolar(clima: ClimaHex.polar, estacao: Estacao.inverno);
      expect(t.tempo, Tempo.neveForte);
      expect(t.neveCm, 3);
      expect(d.remaining, 0);
    });

    test('variação: polar tira 2d10, temperado tira 1d10, tropical soma '
        '1d10', () {
      final polar = ClimaErmos(
        ScriptedDice([7, 7]),
      ).rolar(clima: ClimaHex.polar, estacao: Estacao.verao, variacao: true);
      expect(polar.temperatura, 10 - 7);
      final temperado = ClimaErmos(ScriptedDice([7, 7])).rolar(
        clima: ClimaHex.temperado,
        estacao: Estacao.verao,
        variacao: true,
      );
      expect(temperado.temperatura, 30 - 7);
      final tropical = ClimaErmos(ScriptedDice([7, 7])).rolar(
        clima: ClimaHex.tropical,
        estacao: Estacao.primavera,
        variacao: true,
      );
      expect(tropical.temperatura, 35 + 7);
      expect(tropical.texto, contains('35° + 7 (1d10) = 42°'));
    });

    test('depois da tempestade, fora do inverno: coluna Tempestuoso com a '
        'temperatura da estação', () {
      final t = ClimaErmos(ScriptedDice([7])).rolar(
        clima: ClimaHex.temperado,
        estacao: Estacao.primavera,
        coluna: ColunaDoTempo.tempestuoso,
      );
      expect(t.coluna, ColunaDoTempo.tempestuoso);
      expect(t.tempo, Tempo.bom);
      expect(t.temperatura, 20, reason: 'Chuvoso, primavera, 7');
    });

    test('acima de 0° a marca de neve não neva', () {
      final d = ScriptedDice([2, 6]);
      final t = ClimaErmos(d).rolar(
        clima: ClimaHex.temperado,
        estacao: Estacao.verao,
        coluna: ColunaDoTempo.tempestuoso,
      );
      expect(t.tempo, Tempo.tempestade);
      expect(t.temperatura, 25);
      expect(d.remaining, 0, reason: 'só a chance elétrica');
    });

    test('Nevasca e Neve Forte certas viram chuva acima de 0°', () {
      // Polar, outono depois da tempestade: Tempestuoso 2 é Nevasca, mas o
      // Chuvoso do outono dá -30°; no verão, 5 dá Neve Forte com 5°.
      final t = ClimaErmos(ScriptedDice([5])).rolar(
        clima: ClimaHex.polar,
        estacao: Estacao.verao,
        coluna: ColunaDoTempo.tempestuoso,
      );
      expect(t.temperatura, 5);
      expect(t.tempo, Tempo.chuvaForte);
    });

    test('-0° da tabela é 0°', () {
      final t = ClimaErmos(
        ScriptedDice([7]),
      ).rolar(clima: ClimaHex.temperado, estacao: Estacao.inverno);
      expect(t.temperatura, 0);
      expect(t.texto, isNot(contains('-0')));
    });

    test('todas as linhas de 2 a 12 rolam em todo clima, estação e '
        'coluna', () {
      for (final clima in ClimaHex.values) {
        for (final estacao in Estacao.values) {
          for (final coluna in ColunaDoTempo.values) {
            for (var r = 2; r <= 12; r++) {
              final t = ClimaErmos(
                ScriptedDice([r], depois: _UmDado()),
              ).rolar(clima: clima, estacao: estacao, coluna: coluna);
              expect(t.dados, r);
              expect(t.temperatura, inInclusiveRange(-30, 40));
            }
          }
        }
      }
    });
  });

  group('O tempo de amanhã', () {
    TempoDoDia hoje(
      Tempo tempo, {
      ColunaDoTempo coluna = ColunaDoTempo.aberto,
      Estacao estacao = Estacao.primavera,
    }) => TempoDoDia(
      clima: ClimaHex.temperado,
      estacao: estacao,
      coluna: coluna,
      dados: 7,
      tempo: tempo,
      media: 20,
    );

    test('tempo bom, nublado, ventania e chuva forte: Aberto', () {
      for (final t in [
        Tempo.bom,
        Tempo.nublado,
        Tempo.ventania,
        Tempo.chuvaForte,
        Tempo.neveForte,
      ]) {
        expect(ClimaErmos.seguinte(hoje(t)), ColunaDoTempo.aberto);
      }
    });

    test('chuva leve: Chuvoso', () {
      expect(ClimaErmos.seguinte(hoje(Tempo.chuvaLeve)), ColunaDoTempo.chuvoso);
      expect(ClimaErmos.seguinte(hoje(Tempo.neveLeve)), ColunaDoTempo.chuvoso);
    });

    test('tempestade: Tempestuoso amanhã e Chuvoso depois, seja qual for '
        'o resultado', () {
      expect(
        ClimaErmos.seguinte(hoje(Tempo.tempestade)),
        ColunaDoTempo.tempestuoso,
      );
      expect(
        ClimaErmos.seguinte(
          hoje(Tempo.tempestade, coluna: ColunaDoTempo.tempestuoso),
        ),
        ColunaDoTempo.chuvoso,
      );
    });

    test('no inverno a coluna fixa não conta como dia depois da '
        'tempestade', () {
      expect(
        ClimaErmos.seguinte(
          hoje(
            Tempo.bom,
            coluna: ColunaDoTempo.tempestuoso,
            estacao: Estacao.inverno,
          ),
        ),
        ColunaDoTempo.aberto,
      );
    });

    test('ida e volta em JSON', () {
      final t = ClimaErmos(ScriptedDice([2, 4, 5, 3])).rolar(
        clima: ClimaHex.temperado,
        estacao: Estacao.inverno,
        variacao: true,
      );
      final volta = TempoDoDia.fromJson(t.toJson());
      expect(volta.texto, t.texto);
      expect(volta.temperatura, t.temperatura);
      expect(volta.efeitos, t.efeitos);
    });
  });

  group('Combate e viagem no clima (p.15 e 41)', () {
    test('tempestade, nevasca e furacão tiram 4 da navegação', () {
      expect(Tempo.values.where((t) => t.fechaANavegacao), [
        Tempo.tempestade,
        Tempo.nevasca,
        Tempo.furacao,
      ]);
    });

    test('ventania dificulta ataques à distância; tempestade os impede', () {
      expect(Tempo.ventania.efeitos.join(' '), contains('distância'));
      expect(Tempo.tempestade.efeitos.join(' '), contains('impossíveis'));
      expect(Tempo.nevasca.efeitos.join(' '), contains('JPD'));
      expect(Tempo.furacao.efeitos.join(' '), contains('Força'));
      expect(Tempo.bom.efeitos, isEmpty);
    });
  });

  group('Tabela 1.4, roupas e temperaturas', () {
    test('faixas', () {
      expect(FaixaDeTemperatura.de(-60), FaixaDeTemperatura.muitoFrio);
      expect(FaixaDeTemperatura.de(-20), FaixaDeTemperatura.muitoFrio);
      expect(FaixaDeTemperatura.de(-19), FaixaDeTemperatura.frio);
      expect(FaixaDeTemperatura.de(0), FaixaDeTemperatura.frio);
      expect(FaixaDeTemperatura.de(1), FaixaDeTemperatura.moderado);
      expect(FaixaDeTemperatura.de(20), FaixaDeTemperatura.moderado);
      expect(FaixaDeTemperatura.de(21), FaixaDeTemperatura.quente);
      expect(FaixaDeTemperatura.de(35), FaixaDeTemperatura.quente);
      expect(FaixaDeTemperatura.de(36), FaixaDeTemperatura.muitoQuente);
    });

    test('linhas da tabela', () {
      expect(
        Roupa.couro.efeito(FaixaDeTemperatura.muitoFrio),
        EfeitoDaTemperatura.hipotermia,
      );
      expect(Roupa.couro.efeito(FaixaDeTemperatura.frio), isNull);
      expect(
        Roupa.inverno.efeito(FaixaDeTemperatura.moderado),
        EfeitoDaTemperatura.hipertermia,
      );
      expect(Roupa.acolchoada.efeito(FaixaDeTemperatura.muitoFrio), isNull);
      expect(
        Roupa.placas.efeito(FaixaDeTemperatura.quente),
        EfeitoDaTemperatura.hipertermia,
      );
      expect(Roupa.exploracao.efeito(FaixaDeTemperatura.muitoQuente), isNull);
    });

    test('resumo do dia', () {
      expect(
        resumoDasRoupas(25),
        'Tabela 1.4, quente (21° a 35°): hipertermia com traje para '
        'inverno, armadura de placas e armadura completa.',
      );
      expect(
        resumoDasRoupas(-10),
        'Tabela 1.4, frio (-19° a 0°): hipotermia com traje de '
        'exploração, traje nobre, armadura de couro batido, cota de malha, '
        'armadura de placas e armadura completa.',
      );
    });
  });
}

/// Dado que sempre dá o menor valor possível.
class _UmDado extends ScriptedDice {
  _UmDado() : super(const []);

  @override
  int rollDice(int times, int sides) => times;
}
