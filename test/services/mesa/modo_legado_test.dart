// Aventuras e Turnos de Legado (LB2 Tabelas 9.10–9.14, p.135–139).

import 'package:dungeon_forge/services/mesa/modo_legado.dart';
import 'package:dungeon_forge/utils/dice_roller.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../utils/scripted_dice.dart';

void main() {
  group('aventura do Modo Legado (Tabela 9.10, p.136)', () {
    test('um 1d10 em cada coluna', () {
      final d = ScriptedDice([1, 10, 8]);
      final a = GeradorDeLegado(d).aventura();
      expect(d.calls, ['1d10', '1d10', '1d10']);
      expect(a.tema, 'Defesa');
      expect(a.ameaca, 'Morto-vivo poderoso');
      expect(a.onde, 'Na capital do reino');
      expect(a.titulo, 'Defesa: morto-vivo poderoso, na capital do reino');
    });

    test('vence com metade mais um dos pontos de vitória (p.135)', () {
      expect(pontosParaVencer(5), 3);
      expect(pontosParaVencer(4), 3);
      expect(pontosParaVencer(3), 2);
      expect(xpDeLegado(4), 100000);
    });
  });

  group('Turno de Legado para Domínio (Tabela 9.11, p.137)', () {
    test('1d6 escolhe a coluna, outro 1d6 o acontecimento', () {
      final t = GeradorDeLegado(
        ScriptedDice([1, 1]),
      ).turno(TemaDoTurno.dominio);
      expect(t.coluna, 'Climático');
      expect(t.evento, 'Chuva torrencial');
      expect(t.ajuste, '−1');
    });

    test('monstros e crimes: +1 se resolvidos, −1 se não', () {
      final t = GeradorDeLegado(
        ScriptedDice([3, 2]),
      ).turno(TemaDoTurno.dominio);
      expect(t.evento, 'Orcs nas fronteiras');
      expect(t.ajuste, contains('+1 se'));
    });

    test('6 no acontecimento: nada acontece', () {
      final d = ScriptedDice([6]);
      final t = GeradorDeLegado(d).turno(TemaDoTurno.dominio);
      expect(d.calls, ['1d6']);
      expect(t.titulo, 'Domínio: nada acontece');
    });
  });

  test('Missão (Tabela 9.12, p.138): 1–2 a corte, 3–4 política, 5–6 '
      'militar', () {
    final g = GeradorDeLegado(ScriptedDice([1, 6, 6, 6, 4, 4]));
    final corte = g.turno(TemaDoTurno.missao);
    expect(corte.coluna, 'A corte');
    expect(corte.evento, 'Nasce herdeiro do rei');
    expect(corte.ajuste, '+1');
    final militar = g.turno(TemaDoTurno.missao);
    expect(militar.evento, 'Declaração de guerra');
    expect(militar.ajuste, isNull);
    expect(g.turno(TemaDoTurno.missao).evento, 'Rei prende traidores');
  });

  test('Solitário (Tabela 9.13, p.139)', () {
    final g = GeradorDeLegado(ScriptedDice([5, 6, 3, 1]));
    final rei = g.turno(TemaDoTurno.solitario);
    expect(rei.coluna, 'No domínio');
    expect(rei.evento, 'É visitado pelo rei');
    expect(rei.ajuste, '+1');
    final preso = g.turno(TemaDoTurno.solitario);
    expect(preso.coluna, 'Está perdido');
    expect(preso.evento, 'É aprisionado');
    // O livro imprime "[=1]".
    expect(preso.ajuste, contains('=1'));
  });

  group('Pessoal (Tabela 9.14, p.139): 2d6 na coluna da situação', () {
    test('cortejando', () {
      final g = GeradorDeLegado(ScriptedDice([4, 8, 9]));
      expect(
        g.turno(TemaDoTurno.pessoal).evento,
        'O pretendente encerra o cortejo',
      );
      expect(g.turno(TemaDoTurno.pessoal).evento, 'Você corteja alguém');
      expect(g.turno(TemaDoTurno.pessoal).evento, 'Enfim, o casamento');
    });

    test('casado: 9–11 traz um filho, menino com 1–3 em 1d6', () {
      final d = ScriptedDice([10, 2]);
      final t = GeradorDeLegado(
        d,
      ).turno(TemaDoTurno.pessoal, situacao: SituacaoPessoal.casado);
      expect(d.calls, ['2d6', '1d6']);
      expect(t.evento, 'Casamento feliz, com um filho');
      expect(t.campos().last.value, 'Menino.');
    });

    test('com filhos: casamento e um 2d6 por filho; 2 é morte', () {
      final d = ScriptedDice([6, 2, 7]);
      final t = GeradorDeLegado(d).turno(
        TemaDoTurno.pessoal,
        situacao: SituacaoPessoal.casadoComFilhos,
        filhos: 2,
      );
      expect(d.calls, ['2d6', '2d6', '2d6']);
      expect(t.evento, 'Casamento feliz');
      final campos = t.campos();
      expect(campos[campos.length - 2].value, 'Morre.');
      expect(campos.last.value, 'Nasce ou cresce sem novidade.');
    });
  });

  test('com sementes, todo tema gera sem erro', () {
    for (var s = 0; s < 100; s++) {
      final g = GeradorDeLegado(DiceRoller.withSeed(s));
      g.aventura().campos();
      for (final t in TemaDoTurno.values) {
        for (final sit in SituacaoPessoal.values) {
          g.turno(t, situacao: sit, filhos: 3).campos();
        }
      }
    }
  });
}
