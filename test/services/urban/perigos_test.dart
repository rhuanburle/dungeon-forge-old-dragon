import 'package:dungeon_forge/services/urban/perigos.dart';
import 'package:dungeon_forge/utils/dice_roller.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../utils/scripted_dice.dart';

Map<String, String> _campos(dynamic f) =>
    Map.fromEntries(f.campos() as List<MapEntry<String, String>>);

void main() {
  test('todo perigo rola sem erro (Urbana apêndice A, p. 102–107)', () {
    final g = GeradorDePerigos(DiceRoller.withSeed(7));
    for (final p in PerigoUrbano.values) {
      final f = g.rolar(p);
      expect(f.titulo, p.rotulo);
      expect(f.campos(), isNotEmpty);
    }
  });

  test('alagamento: desabastecimento com 1–2 em 1d6 (p. 102)', () {
    final f = GeradorDePerigos(
      ScriptedDice([2]),
    ).rolar(PerigoUrbano.alagamento);
    final t = f.testes.single;
    expect(t.chance, 2);
    expect(t.ocorreu, isTrue);
    expect(_campos(f)['Desabastecimento, 1–2 em 1d6: 2'], contains('Mercado'));
  });

  test('cerco: convocação por classe e desabastecimento 1–5 (p. 102–103)', () {
    // Mago 3 (1–2: não), ladrão 4 (1–4: sim), clérigo 5 (não), guerreiro 5
    // (1–5: sim); desabastecimento 6 (não).
    final dados = ScriptedDice([3, 4, 5, 5, 6]);
    final f = GeradorDePerigos(dados).rolar(PerigoUrbano.cerco);
    expect(dados.remaining, 0);
    expect([for (final t in f.testes) t.chance], [2, 4, 4, 5, 5]);
    expect(
      [for (final t in f.testes) t.ocorreu],
      [false, true, false, true, false],
    );
    expect(_campos(f).keys, contains('Convocação de um mago, 1–2 em 1d6: 3'));
  });

  test('invasão: rendição muda a chance de morte de 1–4 para 1–2 (p. 103)', () {
    final sem = GeradorDePerigos(
      ScriptedDice([6, 6, 3, 6]),
    ).rolar(PerigoUrbano.invasao);
    final com = GeradorDePerigos(
      ScriptedDice([6, 6, 3, 6]),
    ).rolar(PerigoUrbano.invasao, rendicao: true);
    expect(sem.testes[2].chance, 4);
    expect(sem.testes[2].ocorreu, isTrue);
    expect(com.testes[2].chance, 2);
    expect(com.testes[2].ocorreu, isFalse);
  });

  test('motim: turba só com repressão; vox populi sem turba (p. 105)', () {
    // Repressão 2 (sim), turba 1 (sim): sem vox populi; rigor 1d4 3 +2.
    final a = GeradorDePerigos(
      ScriptedDice([2, 1, 3]),
    ).rolar(PerigoUrbano.motim);
    expect(a.testes.map((t) => t.nome), ['Repressão', 'Turba descontrolada']);
    expect(_campos(a)['Rigor, 1d4+2'], contains('5 meses'));
    // Repressão 6 (não): vox populi 1 (cai o governo).
    final b = GeradorDePerigos(
      ScriptedDice([6, 1, 1]),
    ).rolar(PerigoUrbano.motim);
    expect(b.testes.map((t) => t.nome), ['Repressão', 'Vox populi']);
    expect(b.testes.last.ocorreu, isTrue);
    expect(_campos(b)['Rigor, 1d4+2'], contains('3 meses'));
    // Repressão 1, turba 5 (não): vox populi 4 (não).
    final c = GeradorDePerigos(
      ScriptedDice([1, 5, 4, 2]),
    ).rolar(PerigoUrbano.motim);
    expect(c.testes.map((t) => t.nome), [
      'Repressão',
      'Turba descontrolada',
      'Vox populi',
    ]);
  });

  test('peste: propagação por vizinho, quarentena e baixas (p. 105–106)', () {
    // 2 vizinhos: 3 (sim, 1d4 = 2 dias) e 4 (não). 3 de 5 distritos
    // fechados: quarentena, 30% de baixas; desabastecimento 6; contágio
    // fechado 4 (não) e quarentena 4 (sim).
    final dados = ScriptedDice([3, 2, 4, 6, 4, 4]);
    final f = GeradorDePerigos(
      dados,
    ).rolar(PerigoUrbano.peste, vizinhos: 2, fechados: 3, distritos: 5);
    expect(dados.remaining, 0);
    final c = _campos(f);
    expect(c['Vizinho 1, 1–3 em 1d6: 3'], contains('2 dias'));
    expect(c['Vizinho 2, 1–3 em 1d6: 4'], isNotNull);
    expect(c['Quarentena'], contains('3 de 5'));
    expect(c['Baixas'], contains('30%'));
    // Sem quarentena não há desabastecimento.
    final s = GeradorDePerigos(
      ScriptedDice([6, 6, 6]),
    ).rolar(PerigoUrbano.peste, vizinhos: 1, fechados: 1, distritos: 5);
    expect(s.testes.map((t) => t.nome), isNot(contains('Desabastecimento')));
    expect(baixasDaPeste(9), 80);
  });

  test('monstro gigante: rodadas até o abandono (p. 104–105)', () {
    // Rodada 1: 1d10 8% das construções, 1d6 6 → 60% dos vivos.
    // Rodada 2: 5%, 1d6 1 → 10% dos 40% restantes = 36% vivos.
    final m = AtaqueDeMonstroGigante(ScriptedDice([8, 6, 5, 1]));
    final r1 = m.rodada();
    expect(r1.construcoesDestruidas, 8);
    expect(r1.populacaoMorta, 60);
    expect(m.abandonada, isFalse);
    final r2 = m.rodada();
    expect(r2.construcoesDestruidas, 13);
    expect(r2.populacaoMorta, 64);
    expect(m.abandonada, isTrue);
    expect(r2.titulo, 'Rodada 2: a cidade será abandonada');
  });
}
