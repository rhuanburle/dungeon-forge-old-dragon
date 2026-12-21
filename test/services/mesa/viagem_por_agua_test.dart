// Ventos e viagem por água (LB2 Tabela 6.13, p.79–80) e embarcações
// (LB2 Tabela 5.11, p.55).

import 'package:dungeon_forge/services/mesa/viagem.dart';
import 'package:dungeon_forge/utils/dice_roller.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../utils/scripted_dice.dart';

String _valor(DiaNaAgua dia, String rotulo) =>
    dia.campos().firstWhere((e) => e.key.startsWith(rotulo)).value;

void main() {
  test('6.13: 2 calmaria, 3–11 ventos, 12 tempestade (2d6)', () {
    expect(ventoDoDado(2), Vento.calmaria);
    expect(ventoDoDado(3), Vento.normal);
    expect(ventoDoDado(11), Vento.normal);
    expect(ventoDoDado(12), Vento.tempestade);
  });

  test('5.11: movimento, mastros e custo das embarcações', () {
    expect(Embarcacao.canoa.movimentos, [18]);
    expect(Embarcacao.canoa.mastros, 0);
    expect(Embarcacao.barcoAVela.mastros, 1);
    expect(Embarcacao.navioAVela.mastros, 2);
    expect(Embarcacao.galeao.movimentos, [45]);
    expect(Embarcacao.galeao.mastros, 3);
    expect(Embarcacao.trirreme.movimentos, [27, 54]);
    expect(Embarcacao.trirreme.remos, isTrue);
    expect(Embarcacao.navioAVela.custo, '20.000 PO');
  });

  group('rios (LB2 p.79): sem vento', () {
    test('a favor da corrente dobra; contra, divide por quatro', () {
      final d = ScriptedDice([]);
      final g = GeradorDeViagemPorAgua(d);
      final favor = g.dia(
        1,
        embarcacao: Embarcacao.canoa,
        mv: 18,
        aguas: Aguas.rioAFavor,
      );
      expect(favor.hex, 36);
      expect(favor.titulo, 'Dia 1: 36 Hex (216 km)');
      final contra = g.dia(
        2,
        embarcacao: Embarcacao.canoa,
        mv: 18,
        aguas: Aguas.rioContra,
      );
      expect(contra.titulo, 'Dia 2: 4,5 Hex (27 km)');
      expect(d.calls, isEmpty);
    });
  });

  group('mar (LB2 p.80)', () {
    test('vento normal: o movimento do barco; 10% de nevoeiro', () {
      final d = ScriptedDice([7, 50, 7, 10]);
      final g = GeradorDeViagemPorAgua(d);
      final limpo = g.dia(1, embarcacao: Embarcacao.barcoAVela, mv: 36);
      expect(d.calls.take(2), ['2d6', '1d100']);
      expect(limpo.hex, 36);
      expect(_valor(limpo, 'Nevoeiro'), contains('Sem nevoeiro'));
      final nevoa = g.dia(2, embarcacao: Embarcacao.barcoAVela, mv: 36);
      expect(_valor(nevoa, 'Nevoeiro'), contains('mesmo Hex'));
    });

    test('calmaria para as velas, não os remos', () {
      final g = GeradorDeViagemPorAgua(ScriptedDice([2, 80, 2, 80]));
      expect(g.dia(1, embarcacao: Embarcacao.navioAVela, mv: 36).hex, 0);
      expect(g.dia(2, embarcacao: Embarcacao.canoa, mv: 18).hex, 18);
    });

    test('tempestade: MV × 1d3 para uma direção em 1d8, e naufrágio com 2 '
        'em 1d6 (um mastro)', () {
      final d = ScriptedDice([12, 2, 5, 2]);
      final t = GeradorDeViagemPorAgua(
        d,
      ).dia(1, embarcacao: Embarcacao.barcoAVela, mv: 36);
      expect(d.calls, ['2d6', '1d3', '1d8', '1d6']);
      expect(t.hex, 72);
      expect(_valor(t, 'Direção'), contains('popa'));
      expect(t.naufragou, isTrue);
    });

    test('dois mastros ou mais: naufrágio só com 1 em 1d6', () {
      final t = GeradorDeViagemPorAgua(
        ScriptedDice([12, 3, 1, 2]),
      ).dia(1, embarcacao: Embarcacao.navioAVela, mv: 36);
      expect(t.hex, 108);
      expect(t.naufragou, isFalse);
      expect(_valor(t, 'Direção'), contains('proa'));
    });

    test('paralelo à costa: encalha com 1–3 em 1d8', () {
      final d = ScriptedDice([12, 1, 3, 3, 6]);
      final t = GeradorDeViagemPorAgua(
        d,
      ).dia(1, embarcacao: Embarcacao.galeao, mv: 45, paraleloACosta: true);
      expect(d.calls, ['2d6', '1d3', '1d8', '1d8', '1d6']);
      expect(_valor(t, 'Paralelo à costa'), contains('encalha'));
    });

    test('sem capitão nem navegador, fica perdido depois da tempestade', () {
      final t = GeradorDeViagemPorAgua(
        ScriptedDice([12, 1, 1, 6]),
      ).dia(1, embarcacao: Embarcacao.barcoAVela, mv: 36, comCapitao: false);
      expect(_valor(t, 'Perdidos'), contains('ninguém sabe'));
    });

    test('ancorada em porto protegido, a tempestade passa', () {
      final d = ScriptedDice([12]);
      final t = GeradorDeViagemPorAgua(
        d,
      ).dia(1, embarcacao: Embarcacao.barcoAVela, mv: 36, ancorada: true);
      expect(d.calls, ['2d6']);
      expect(t.hex, 0);
    });
  });

  test('com sementes, nada quebra', () {
    for (var s = 0; s < 200; s++) {
      final g = GeradorDeViagemPorAgua(DiceRoller.withSeed(s));
      for (final e in Embarcacao.values) {
        for (final a in Aguas.values) {
          g.dia(s, embarcacao: e, mv: e.movimentos.last, aguas: a).campos();
        }
      }
    }
  });
}
