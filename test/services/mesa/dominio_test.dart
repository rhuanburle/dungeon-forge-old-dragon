// Domínios (LB2 p.131–134, Tabela 9.9, p.133).

import 'package:dungeon_forge/services/mesa/dominio.dart';
import 'package:dungeon_forge/utils/dice_roller.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../utils/scripted_dice.dart';

String _valor(List<MapEntry<String, String>> campos, String rotulo) =>
    campos.firstWhere((e) => e.key.startsWith(rotulo)).value;

void main() {
  group('Tabela 9.9 (p.133)', () {
    test('ano passado em normalidade ou seguro', () {
      const c = ColunaDoGoverno.normalidadeOuSeguro;
      expect(resultadoDoGoverno(c, 5), EstadoDoDominio.instabilidade);
      expect(resultadoDoGoverno(c, 6), EstadoDoDominio.normalidade);
      expect(resultadoDoGoverno(c, 9), EstadoDoDominio.normalidade);
      expect(resultadoDoGoverno(c, 10), EstadoDoDominio.seguro);
      expect(resultadoDoGoverno(c, 12), EstadoDoDominio.prospero);
    });

    test('ano passado em prosperidade', () {
      const c = ColunaDoGoverno.prosperidade;
      expect(resultadoDoGoverno(c, 4), EstadoDoDominio.instabilidade);
      expect(resultadoDoGoverno(c, 5), EstadoDoDominio.normalidade);
      expect(resultadoDoGoverno(c, 9), EstadoDoDominio.seguro);
      expect(resultadoDoGoverno(c, 11), EstadoDoDominio.prospero);
    });

    test('ano passado em instabilidade', () {
      const c = ColunaDoGoverno.instabilidade;
      expect(resultadoDoGoverno(c, 6), EstadoDoDominio.convulsao);
      expect(resultadoDoGoverno(c, 7), EstadoDoDominio.instabilidade);
      expect(resultadoDoGoverno(c, 9), EstadoDoDominio.normalidade);
      expect(resultadoDoGoverno(c, 12), EstadoDoDominio.seguro);
    });

    test('totais fora de 2–12 ficam na ponta da tabela', () {
      const c = ColunaDoGoverno.normalidadeOuSeguro;
      expect(resultadoDoGoverno(c, 0), EstadoDoDominio.instabilidade);
      expect(resultadoDoGoverno(c, 15), EstadoDoDominio.prospero);
    });

    test('impostos por família em cada estado (p.133–134)', () {
      expect(EstadoDoDominio.prospero.imposto, 15);
      expect(EstadoDoDominio.seguro.imposto, 12);
      expect(EstadoDoDominio.normalidade.imposto, 10);
      expect(EstadoDoDominio.instabilidade.imposto, 7);
      expect(EstadoDoDominio.convulsao.imposto, 0);
    });
  });

  test('fundação: (1d6+4) × 1.000 PO, um quarto no tesouro, 5d6 famílias '
      '(p.131–132)', () {
    final d = ScriptedDice([2, 17]);
    final dom = Dominio.fundar(d);
    expect(d.calls, ['1d6', '5d6']);
    expect(dom.investimento, 6000);
    expect(dom.tesouro, 1500);
    expect(dom.familias, 17);
    expect(dom.dadoDeApuracao, 4);
    expect(dom.estado, EstadoDoDominio.normalidade);
  });

  test('apuração: o exemplo do livro, d6 com 4 e 3 dá +100 e sobe a d8', () {
    final d = ScriptedDice([4, 3, 7, 10]);
    final dom = Dominio(dados: d, tesouro: 500, familias: 20)
      ..dadoDeApuracao = 6;
    final ano = dom.fecharAno(carisma: 10);
    expect(d.calls.take(3), ['1d6', '1d6', '2d6']);
    expect(dom.tesouro, 600);
    expect(dom.dadoDeApuracao, 8);
    expect(ano.saldo, 100);
    // 7 em normalidade: normalidade, chegam 5d6 = 10 famílias.
    expect(dom.estado, EstadoDoDominio.normalidade);
    expect(dom.familias, 30);
    expect(dom.ano, 2);
    expect(_valor(ano.campos(), 'Impostos'), contains('300 PO'));
  });

  test('apuração negativa desce o dado; d4 é o mínimo', () {
    final dom = Dominio(dados: ScriptedDice([1, 4, 7, 5]), tesouro: 500);
    dom.fecharAno(carisma: 10);
    expect(dom.tesouro, 200);
    expect(dom.dadoDeApuracao, 4);
  });

  test('modificadores do teste de governo (p.132)', () {
    // 2d6 = 9, CAR 16 (+2), retirada (−2), ausente (−1), venceu guerra
    // (+1), turno de legado (−1): total 8.
    final d = ScriptedDice([2, 2, 9, 10]);
    final dom = Dominio(dados: d, tesouro: 5000, familias: 10)..retirar(1000);
    final ano = dom.fecharAno(
      carisma: 16,
      ausente: true,
      venceuGuerra: true,
      ajusteDoTurno: -1,
    );
    expect(ano.totalDoGoverno, 8);
    expect(dom.estado, EstadoDoDominio.normalidade);
    expect(_valor(ano.campos(), 'Teste de governo'), contains('retirada −2'));
  });

  test('falência: tesouro negativo tira 2 do teste', () {
    final dom = Dominio(dados: ScriptedDice([1, 4, 8, 5]), tesouro: 100);
    final ano = dom.fecharAno(carisma: 10);
    expect(dom.tesouro, -200);
    expect(ano.totalDoGoverno, 6);
    expect(ano.falencia, isTrue);
  });

  test('distribuição: 1.000 PO do governante, +1, uma vez a cada três anos '
      'e nunca logo depois de uma retirada', () {
    final dom = Dominio(
      dados: ScriptedDice([2, 2, 7, 5, 2, 2, 7, 5, 2, 2, 7, 5]),
      tesouro: 5000,
      familias: 50,
    );
    expect(dom.podeDistribuir, isTrue);
    dom.distribuir();
    expect(dom.fecharAno(carisma: 10).totalDoGoverno, 8);
    expect(dom.podeDistribuir, isFalse);
    dom.fecharAno(carisma: 10);
    dom.fecharAno(carisma: 10);
    // Três anos depois, de novo; mas não com retirada neste ano.
    expect(dom.podeDistribuir, isTrue);
    dom.retirar(100);
    expect(dom.podeDistribuir, isFalse);
  });

  test('instabilidade: perde 5d6 famílias e 1 em 1d6 de conspiração', () {
    final d = ScriptedDice([2, 2, 3, 8, 1]);
    final dom = Dominio(dados: d, tesouro: 500, familias: 30);
    final ano = dom.fecharAno(carisma: 10);
    expect(d.calls.skip(3), ['5d6', '1d6']);
    expect(dom.estado, EstadoDoDominio.instabilidade);
    expect(dom.familias, 22);
    expect(_valor(ano.campos(), 'Conspiração'), contains('atentado'));
  });

  test('convulsão: 30% das famílias vão embora; não há outro ano até a '
      'luta (p.134)', () {
    final d = ScriptedDice([2, 2, 4]);
    final dom = Dominio(dados: d, tesouro: 500, familias: 40)
      ..estado = EstadoDoDominio.instabilidade;
    dom.fecharAno(carisma: 10);
    expect(dom.estado, EstadoDoDominio.convulsao);
    expect(dom.familias, 28);
    expect(dom.emConvulsao, isTrue);
    expect(() => dom.fecharAno(carisma: 10), throwsStateError);
  });

  test('reconstrução: novo investimento, metade no tesouro, −2 por três '
      'anos (p.134)', () {
    final d = ScriptedDice([3, 2, 2, 9, 10]);
    final dom = Dominio(dados: d, tesouro: 500, familias: 40)
      ..estado = EstadoDoDominio.convulsao;
    dom.reconstruir();
    expect(dom.tesouro, 3500);
    expect(dom.estado, EstadoDoDominio.normalidade);
    final ano = dom.fecharAno(carisma: 10);
    expect(ano.totalDoGoverno, 7);
    expect(dom.anosDePenalidade, 2);
  });

  test('exército: um soldado a cada duas famílias; dois por família na '
      'guerra (p.132)', () {
    final dom = Dominio(dados: DiceRoller.withSeed(1), familias: 41);
    expect(dom.soldados, 20);
    expect(dom.soldadosNaGuerra, 82);
  });

  test('com sementes, cem anos não quebram', () {
    for (var s = 0; s < 20; s++) {
      final dom = Dominio.fundar(DiceRoller.withSeed(s));
      for (var a = 0; a < 100; a++) {
        if (dom.emConvulsao) {
          dom.reconstruir();
        } else {
          dom.fecharAno(carisma: 10).campos();
        }
      }
      expect(dom.familias, greaterThanOrEqualTo(0));
    }
  });
}
