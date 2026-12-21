import 'package:dungeon_forge/services/urban/telhados.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../utils/scripted_dice.dart';

void main() {
  // Telhados no Urbancrawl, Urbana p. 100: 1 em 1d6 de queda por hexágono
  // para quem não é ladrão (1–2 com sobrecarga), 1d6 por andar.
  test('cada não ladrão testa a queda a cada hexágono até cair', () {
    // Primeiro: 3, 5, 2 (atravessa). Segundo: 4, 1 (cai no 2º); 2d6 = 7.
    final dados = ScriptedDice([3, 5, 2, 4, 1, 7]);
    final t = atravessarTelhados(
      hexagonos: 3,
      naoLadroes: 2,
      andares: 2,
      dados: dados,
    );
    expect(dados.calls, ['1d6', '1d6', '1d6', '1d6', '1d6', '2d6']);
    expect(t.caminhantes[0].caiu, isFalse);
    expect(t.caminhantes[1].hexagonoDaQueda, 2);
    expect(t.caminhantes[1].dano, 7);
    expect(t.titulo, 'Pelos telhados: 1 queda');
    final c = Map.fromEntries(t.campos());
    expect(c['Não ladrão 1, 1 em 1d6 por hexágono: 3, 5, 2'], 'Atravessa.');
    expect(
      c['Não ladrão 2, 1 em 1d6 por hexágono: 4, 1'],
      'Cai no 2º hexágono: 2 andares, 7 de dano (2d6).',
    );
  });

  test('sobrecarga cai com 1–2 em 1d6', () {
    final dados = ScriptedDice([2, 1]);
    final t = atravessarTelhados(
      hexagonos: 2,
      naoLadroes: 1,
      comSobrecarga: 1,
      andares: 1,
      dados: dados,
    );
    expect(t.caminhantes.single.hexagonoDaQueda, 1);
    expect(t.caminhantes.single.dano, 1);
    expect(
      Map.fromEntries(t.campos()).keys,
      contains('Não ladrão 1 (sobrecarga), 1–2 em 1d6 por hexágono: 2'),
    );
  });

  test('tempo: 1 turno por hexágono, atalho tira 1 até o mínimo de 1', () {
    expect(atravessarTelhados(hexagonos: 4, dados: ScriptedDice([])).turnos, 4);
    expect(
      atravessarTelhados(
        hexagonos: 4,
        atalho: true,
        dados: ScriptedDice([]),
      ).turnos,
      3,
    );
    expect(
      atravessarTelhados(
        hexagonos: 1,
        atalho: true,
        dados: ScriptedDice([]),
      ).turnos,
      1,
    );
  });

  test('só ladrões: sem teste de queda; visto com 1 em 1d6 se procuram', () {
    final dados = ScriptedDice([1]);
    final t = atravessarTelhados(hexagonos: 3, procurando: true, dados: dados);
    expect(dados.calls, ['1d6']);
    expect(t.visto, isTrue);
    expect(t.titulo, 'Pelos telhados: avistados');
    final c = Map.fromEntries(t.campos());
    expect(c['Visto do chão, 1 em 1d6: 1'], isNotNull);
    expect(c['Eventos urbanos'], isNotNull);
    final sem = atravessarTelhados(hexagonos: 3, dados: ScriptedDice([]));
    expect(sem.visto, isFalse);
    expect(sem.titulo, 'Pelos telhados: ninguém caiu');
  });
}
