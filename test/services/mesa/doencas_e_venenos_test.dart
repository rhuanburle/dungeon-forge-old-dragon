// Doenças e venenos (LB2 p.99–100).

import 'package:dungeon_forge/services/mesa/doencas_e_venenos.dart';
import 'package:dungeon_forge/utils/dice_roller.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../utils/scripted_dice.dart';

String _valor(dynamic ficha, String rotulo) => Map.fromEntries(
  (ficha.campos() as List<MapEntry<String, String>>),
).entries.firstWhere((e) => e.key.startsWith(rotulo)).value;

void main() {
  group('jogada de proteção (LB1 p.49)', () {
    test('passa com resultado até o valor; 1 sempre passa', () {
      expect(const JogadaDeProtecao(10, 10).sucesso, isTrue);
      expect(const JogadaDeProtecao(10, 11).sucesso, isFalse);
      expect(const JogadaDeProtecao(0, 1).sucesso, isTrue);
    });
  });

  group('doenças (LB2 p.99)', () {
    test('febre do esgoto: 1 em 1d6 por mordida, não cumulativa, e JPC '
        'evita', () {
      final d = ScriptedDice([4, 1, 15, 3, 2]);
      final r = GeradorDeDoencas(
        d,
      ).contagio(Doenca.febreDoEsgoto, mordidas: 3, jpc: 10);
      // Para na mordida que contagia.
      expect(d.calls, ['1d6', '1d6', '1d20', '1d6', '1d6']);
      expect(r.contagiado, isTrue);
      expect(r.titulo, 'Febre do esgoto: contagiado');
      expect(_valor(r, 'Duração'), contains('Constituição 1 por 3 dias'));
      expect(_valor(r, 'Morte'), contains('Sobrevive'));
    });

    test('febre do esgoto: morre com 1 em 1d6', () {
      final r = GeradorDeDoencas(
        ScriptedDice([1, 20, 6, 1]),
      ).contagio(Doenca.febreDoEsgoto, mordidas: 1, jpc: 10);
      expect(_valor(r, 'Morte'), contains('Morre'));
    });

    test('febre do esgoto sem contágio não pede JPC', () {
      final d = ScriptedDice([3, 5]);
      final r = GeradorDeDoencas(
        d,
      ).contagio(Doenca.febreDoEsgoto, mordidas: 2, jpc: 10);
      expect(d.calls, ['1d6', '1d6']);
      expect(r.contagiado, isFalse);
      expect(r.titulo, 'Febre do esgoto: escapou');
    });

    test('cólera do lixo: chance cumulativa, N mordidas dão N em 1d6', () {
      final d = ScriptedDice([2, 5]);
      final r = GeradorDeDoencas(
        d,
      ).contagio(Doenca.coleraDoLixo, mordidas: 2, jpc: 10);
      expect(d.calls, ['1d6', '1d20']);
      expect(r.contagiado, isFalse);
      expect(_valor(r, 'JPC'), contains('evita'));
    });

    test('cólera do lixo: perde 2d4 de CON por 1d4+2 dias', () {
      final d = ScriptedDice([1, 18, 5, 3]);
      final r = GeradorDeDoencas(
        d,
      ).contagio(Doenca.coleraDoLixo, mordidas: 1, jpc: 10);
      expect(d.calls, ['1d6', '1d20', '2d4', '1d4']);
      expect(_valor(r, 'Duração'), contains('5 de Constituição'));
      expect(_valor(r, 'Duração'), contains('5 dias'));
    });

    test('licantropia: sem JP; vira em 2d12 dias, sintomas na metade', () {
      final d = ScriptedDice([13]);
      final r = GeradorDeDoencas(d).contagio(Doenca.licantropia, jpc: 10);
      expect(d.calls, ['2d12']);
      expect(r.contagiado, isTrue);
      expect(_valor(r, 'Prazo'), contains('13 dias'));
      expect(_valor(r, 'Prazo'), contains('6,5'));
    });

    test('podridão da múmia: sem JP e sem dados', () {
      final d = ScriptedDice([]);
      final r = GeradorDeDoencas(d).contagio(Doenca.podridaoDaMumia, jpc: 10);
      expect(d.calls, isEmpty);
      expect(r.contagiado, isTrue);
      expect(_valor(r, 'Efeito'), contains('10%'));
    });
  });

  group('venenos (LB2 p.99–100)', () {
    test('mortal: falha na JPC mata', () {
      final g = GeradorDeVenenos(ScriptedDice([11, 9]));
      expect(g.envenenar(Veneno.mortal, jpc: 10).titulo, contains('morre'));
      expect(g.envenenar(Veneno.mortal, jpc: 10).titulo, contains('resiste'));
    });

    test('de criatura: 1d6 por DV, metade com JPC', () {
      final d = ScriptedDice([12, 11, 4, 11]);
      final g = GeradorDeVenenos(d);
      final falha = g.envenenar(Veneno.deCriatura, jpc: 10, dv: 3);
      expect(d.calls.take(2), ['1d20', '3d6']);
      expect(falha.titulo, '11 de dano');
      expect(
        g.envenenar(Veneno.deCriatura, jpc: 10, dv: 3).titulo,
        '5 de dano',
      );
    });

    test('paralisante: tira 1d6 de DES por turno até 3', () {
      final d = ScriptedDice([15, 4, 6, 2]);
      final r = GeradorDeVenenos(
        d,
      ).envenenar(Veneno.paralisante, jpc: 10, atributo: 14);
      expect(d.calls, ['1d20', '1d6', '1d6', '1d6']);
      expect(r.titulo, 'Destreza 3 em 3 turnos');
      expect(_valor(r, 'Turno 1'), 'DES 14 → 10');
      expect(_valor(r, 'Turno 3'), 'DES 4 → 3');
    });

    test('preparados: um atributo cada', () {
      expect(Veneno.sonifero.atributo, 'INT');
      expect(Veneno.alucinogeno.atributo, 'SAB');
      expect(Veneno.deformante.atributo, 'CAR');
    });

    test('superdose: falha na JPC mata com 1–3 em 1d6', () {
      final r = GeradorDeVenenos(
        ScriptedDice([15, 3]),
      ).envenenar(Veneno.sonifero, jpc: 10, atributo: 12, superdose: true);
      expect(r.titulo, contains('morre'));
      final vivo = GeradorDeVenenos(
        ScriptedDice([15, 4, 6, 6]),
      ).envenenar(Veneno.sonifero, jpc: 10, atributo: 12, superdose: true);
      expect(vivo.titulo, 'Inteligência 3 em 2 turnos');
    });

    test('preparar: 2d6 × 10 PO a dose, o triplo na superdose, e 1–2 em '
        '1d6 de se envenenar', () {
      final d = ScriptedDice([7, 2, 7, 3]);
      final g = GeradorDeVenenos(d);
      final dose = g.preparar();
      expect(dose.custo, 70);
      expect(dose.seEnvenenou, isTrue);
      final super_ = g.preparar(superdose: true);
      expect(super_.custo, 210);
      expect(super_.seEnvenenou, isFalse);
    });

    test('com sementes, nada quebra', () {
      for (var s = 0; s < 100; s++) {
        final dd = DiceRoller.withSeed(s);
        for (final v in Veneno.values) {
          GeradorDeVenenos(
            dd,
          ).envenenar(v, jpc: 8, dv: 2, atributo: 18, superdose: s.isOdd);
        }
        for (final doenca in Doenca.values) {
          GeradorDeDoencas(dd).contagio(doenca, mordidas: 3, jpc: 8);
        }
      }
    });
  });
}
