// Acertos críticos (LB2 Tabela 7.3, p.98) e eventos de batalha (LB2
// Tabela 7.2, p.95).

import 'package:dungeon_forge/services/mesa/combate.dart';
import 'package:dungeon_forge/utils/dice_roller.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../utils/scripted_dice.dart';

void main() {
  const d6mais1 = DanoDaArma(1, 6, 1);

  group('Dano das armas (p.98)', () {
    test('aumentado: d3 > d4 > d6 > d8 > d12 > 2d6; 2d6 vira 2d8', () {
      expect(const DanoDaArma(1, 3).aumentado, const DanoDaArma(1, 4));
      expect(const DanoDaArma(1, 4).aumentado, const DanoDaArma(1, 6));
      expect(d6mais1.aumentado, const DanoDaArma(1, 8, 1));
      expect(const DanoDaArma(1, 8).aumentado, const DanoDaArma(1, 12));
      expect(const DanoDaArma(1, 12).aumentado, const DanoDaArma(2, 6));
      expect(const DanoDaArma(2, 6).aumentado, const DanoDaArma(2, 8));
      expect(const DanoDaArma(1, 10).aumentado, const DanoDaArma(1, 12));
    });

    test('máximo de 1d6+1 é 7', () {
      expect(d6mais1.maximo, 7);
      expect('$d6mais1', '1d6+1');
      expect('${const DanoDaArma(1, 4, -1)}', '1d4-1');
    });
  });

  group('Tabela 7.3', () {
    AcertoCritico critico(List<int> dados, [DanoDaArma arma = d6mais1]) =>
        GeradorDeCombate(ScriptedDice(dados)).critico(arma);

    test('exemplos do livro com 1d6+1: máximo 7, duplo 14, triplo 21', () {
      expect(critico([5, 2]).dano, 7);
      expect(critico([3]).dano, 14);
      expect(critico([2, 3]).dano, 21);
    });

    test('dano duplo de 1d6+1 que tirou 3 é 8', () {
      final c = critico([4, 3]);
      expect(c.dano, 8);
      expect(c.ondeACicatriz, 'no braço ou na mão');
    });

    test('dano aumentado de 1d6+1 rola 1d8+1', () {
      final d = ScriptedDice([7, 5]);
      final c = GeradorDeCombate(d).critico(d6mais1);
      expect(c.dano, 6);
      expect(d.calls, ['2d6', '1d8']);
      expect(c.textoDoEfeito, 'Nenhum efeito além do dano.');
    });

    test('golpe na garganta morre em 1d4 rodadas', () {
      final c = critico([2, 3]);
      expect(c.efeito, EfeitoCritico.morteEmRodadas);
      expect(c.textoDoEfeito, contains('3 rodadas'));
    });

    test('sangramento de 4 faz 4, 3, 2 e 1', () {
      final c = critico([9, 4]);
      expect(c.dano, 7);
      expect(c.textoDoEfeito, contains('4, 3, 2 e 1'));
    });

    test('12 é morte imediata, sem dano a contar', () {
      final c = critico([12]);
      expect(c.dano, isNull);
      expect(c.efeito, EfeitoCritico.morteImediata);
    });

    test('todas as armas e sementes dão um crítico com texto', () {
      for (var s = 0; s < 200; s++) {
        final g = GeradorDeCombate(DiceRoller.withSeed(s));
        for (final a in DanoDaArma.opcoes) {
          final c = g.critico(a.comBonus(s % 3 - 1));
          expect(c.campos(), hasLength(2));
          if (c.dano != null) expect(c.dano, greaterThan(0));
        }
      }
    });
  });

  group('Eventos de batalha (p.95)', () {
    test('faixas do 2d6', () {
      expect(EventoDeBatalha.doDado(3), EventoDeBatalha.fechandoBrecha);
      expect(EventoDeBatalha.doDado(4), EventoDeBatalha.resgatandoAliado);
      expect(EventoDeBatalha.doDado(5), EventoDeBatalha.mudancaDePlanos);
      expect(EventoDeBatalha.doDado(8), EventoDeBatalha.campeaoInimigo);
      expect(EventoDeBatalha.doDado(10), EventoDeBatalha.neutralizarArtilharia);
      expect(EventoDeBatalha.doDado(11), EventoDeBatalha.guardaDeElite);
      expect(EventoDeBatalha.doDado(12), EventoDeBatalha.liderInimigo);
    });

    test('1-2 em 1d6 há evento; 3+ não rola o 2d6', () {
      final sim = GeradorDeCombate(
        ScriptedDice([2, 12]),
      ).combateEntreUnidades();
      expect(sim.evento, EventoDeBatalha.liderInimigo);
      final d = ScriptedDice([3]);
      final nao = GeradorDeCombate(d).combateEntreUnidades();
      expect(nao.evento, isNull);
      expect(nao.titulo, 'Sem evento');
      expect(d.remaining, 0);
    });
  });
}
