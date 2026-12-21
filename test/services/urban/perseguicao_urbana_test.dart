import 'package:dungeon_forge/services/urban/perseguicao_urbana.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../utils/scripted_dice.dart';

Map<String, String> _campos(dynamic f) =>
    Map.fromEntries(f.campos() as List<MapEntry<String, String>>);

void main() {
  test('dado de velocidade pelo movimento (Urbana p. 69)', () {
    expect(dadoDeVelocidade(1), 4);
    expect(dadoDeVelocidade(3), 4);
    expect(dadoDeVelocidade(4), 6);
    expect(dadoDeVelocidade(6), 6);
    expect(dadoDeVelocidade(7), 8);
    expect(dadoDeVelocidade(9), 8);
    expect(dadoDeVelocidade(10), 10);
    expect(dadoDeVelocidade(15), 10);
  });

  test('o grupo anda a soma dos dois menores resultados (p. 70)', () {
    // Perseguidos 9, 9, 6: d8 5, d8 2, d6 4 → 2 + 4 = 6.
    // Perseguidores 12, 3: d10 7, d4 1 → 8.
    final dados = ScriptedDice([5, 2, 4, 7, 1]);
    final p = PerseguicaoUrbana(
      dados: dados,
      perseguidos: [9, 9, 6],
      perseguidores: [12, 3],
    );
    final r = p.rodada();
    expect(dados.calls, ['1d8', '1d8', '1d6', '1d10', '1d4']);
    expect(r.perseguidos.casas, 6);
    expect(r.perseguidores.casas, 8);
    expect(r.titulo, 'Rodada 1');
    final c = _campos(r);
    expect(c['Perseguidos, d8 d8 d6: 5, 2, 4'], 'Andam 6 casas (2 + 4).');
    expect(c['Perseguidores, d10 d4: 7, 1'], 'Andam 8 casas (1 + 7).');
  });

  test('um corredor sozinho anda o próprio dado', () {
    final p = PerseguicaoUrbana(
      dados: ScriptedDice([3, 5]),
      perseguidos: [9],
      perseguidores: [6],
    );
    final r = p.rodada();
    expect(r.perseguidos.casas, 3);
    expect(r.perseguidores.casas, 5);
  });

  test('Tabela 3.2: colunas por ambiente (p. 71)', () {
    expect(
      obstaculoDaTabela(AmbienteDaPerseguicao.ruas, 2).efeito,
      EfeitoDeObstaculo.maiorDosPerseguidosDesce,
    );
    expect(
      obstaculoDaTabela(AmbienteDaPerseguicao.telhados, 2).efeito,
      EfeitoDeObstaculo.perseguidosSemOMaior,
    );
    expect(
      obstaculoDaTabela(AmbienteDaPerseguicao.esgotos, 2).efeito,
      EfeitoDeObstaculo.perseguidosSemOMaior,
    );
    for (final a in AmbienteDaPerseguicao.values) {
      expect(
        obstaculoDaTabela(a, 1).efeito,
        EfeitoDeObstaculo.perseguidosSemOMaior,
      );
      expect(
        obstaculoDaTabela(a, 3).efeito,
        EfeitoDeObstaculo.perseguidosRolamDoisDeNovo,
      );
      expect(
        obstaculoDaTabela(a, 4).efeito,
        EfeitoDeObstaculo.perseguidoresSemOMaior,
      );
      expect(obstaculoDaTabela(a, 5).efeito, EfeitoDeObstaculo.duasCasasExtras);
      expect(
        obstaculoDaTabela(a, 6).efeito,
        EfeitoDeObstaculo.menorDosPerseguidosSobe,
      );
    }
  });

  test('perseguidos sem o maior dado na rodada seguinte', () {
    final dados = ScriptedDice([1, 6, 3, 2, 5]);
    final p = PerseguicaoUrbana(
      dados: dados,
      perseguidos: [12, 9, 6],
      perseguidores: [9],
    );
    final o = p.obstaculo();
    expect(dados.calls, ['1d6']);
    expect(o.efeito, EfeitoDeObstaculo.perseguidosSemOMaior);
    // Sem o d10: d8 6, d6 3 → 9; perseguidor d8 2.
    final r = p.rodada();
    expect(dados.calls, ['1d6', '1d8', '1d6', '1d8']);
    expect(r.perseguidos.casas, 9);
    expect(
      _campos(r)['Perseguidos, d8 d6: 6, 3'],
      contains('sem o maior dado'),
    );
    // O efeito vale uma rodada só.
    final dados2 = ScriptedDice([1, 1, 1, 1]);
    final p2 = PerseguicaoUrbana(
      dados: dados2,
      perseguidos: [12, 9],
      perseguidores: [9],
    );
    p2.rodada();
    expect(dados2.calls, ['1d10', '1d8', '1d8']);
  });

  test('o maior desce e o menor sobe um nível', () {
    // Ruas 2: maior dos perseguidos desce (d10 → d8).
    final p = PerseguicaoUrbana(
      dados: ScriptedDice([2, 4, 4, 4]),
      perseguidos: [12, 9],
      perseguidores: [9],
    );
    p.obstaculo();
    p.rodada();
    expect(p.rodadas.last.perseguidos.lados, [8, 8]);
    // 6: menor dos perseguidos sobe (d4 → d6); d10 vira d12 se subir.
    final q = PerseguicaoUrbana(
      dados: ScriptedDice([6, 5, 5, 4]),
      perseguidos: [12, 2],
      perseguidores: [9],
    );
    q.obstaculo();
    q.rodada();
    expect(q.rodadas.last.perseguidos.lados, [10, 6]);
    expect(subirNivel(10), 12);
    expect(descerNivel(4), 4);
  });

  test('perseguidos rolam de novo os dois menores', () {
    // Obstáculo 3; d8 1, d8 2, d8 7 → relança 1 e 2: 6 e 5 → 5 + 6 = 11.
    final dados = ScriptedDice([3, 1, 2, 7, 6, 5, 4]);
    final p = PerseguicaoUrbana(
      dados: dados,
      perseguidos: [9, 9, 9],
      perseguidores: [9],
    );
    p.obstaculo();
    final r = p.rodada();
    expect(r.perseguidos.casas, 11);
    expect(_campos(r)['Perseguidos, d8 d8 d8: 1, 2, 7'], contains('de novo'));
  });

  test('perseguidores sem o maior e as 2 casas na hora', () {
    final p = PerseguicaoUrbana(
      dados: ScriptedDice([4, 3, 2, 5]),
      perseguidos: [9],
      perseguidores: [12, 9],
    );
    p.obstaculo();
    final r = p.rodada();
    expect(r.perseguidores.lados, [8]);
    final o = PerseguicaoUrbana(
      dados: ScriptedDice([5]),
      perseguidos: [9],
      perseguidores: [9],
      ambiente: AmbienteDaPerseguicao.telhados,
    ).obstaculo();
    expect(_campos(o).values.join(), contains('2 casas'));
    expect(o.titulo, startsWith('Obstáculo nos telhados'));
  });
}
