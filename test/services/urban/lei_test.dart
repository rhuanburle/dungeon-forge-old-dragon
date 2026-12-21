import 'package:dungeon_forge/services/urban/lei.dart';
import 'package:dungeon_forge/utils/dice_roller.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../utils/scripted_dice.dart';

Map<String, String> _campos(Object f) =>
    Map.fromEntries((f as dynamic).campos() as List<MapEntry<String, String>>);

void main() {
  test('faixas da Tabela 2.11', () {
    expect(ReacaoDaGuarda.doTotal(-1), ReacaoDaGuarda.hostil);
    expect(ReacaoDaGuarda.doTotal(3), ReacaoDaGuarda.hostil);
    expect(ReacaoDaGuarda.doTotal(4), ReacaoDaGuarda.ameaca);
    expect(ReacaoDaGuarda.doTotal(9), ReacaoDaGuarda.neutro);
    expect(ReacaoDaGuarda.doTotal(11), ReacaoDaGuarda.indiferente);
    expect(ReacaoDaGuarda.doTotal(14), ReacaoDaGuarda.amigavel);
  });

  test('a guarda atende com chance igual ao Status', () {
    final longe = GeradorDaLei(ScriptedDice([4])).chamar(status: 3);
    expect(longe.atendeu, isFalse);
    expect(longe.titulo, 'A guarda não veio');

    final dados = ScriptedDice([3, 2, 3, 8]);
    final c = GeradorDaLei(dados).chamar(status: 3, modificador: -1);
    expect(dados.calls, ['1d6', '1d4', '1d3', '2d6']);
    expect(c.titulo, 'A guarda: neutro');
    final campos = _campos(c);
    expect(
      campos['Socorro, 3 em 1d6: 3'],
      'Uma patrulha de 4 soldados (1d3+1) chega em 2 minutos (1d4).',
    );
    expect(campos.keys, contains('Reação, 2d6: 8 -1 = 7'));
  });

  test('suborno: 1–2 enfurece e pede reação com -4', () {
    final ruim = GeradorDaLei(ScriptedDice([2, 9])).subornar();
    expect(ruim.deuCerto, isFalse);
    expect(ruim.reacao!.total, 5);
    expect(ruim.reacao!.reacao, ReacaoDaGuarda.ameaca);
    final bom = GeradorDaLei(ScriptedDice([3])).subornar();
    expect(bom.deuCerto, isTrue);
    expect(bom.reacao, isNull);
  });

  test('reforços em 2d6 rodadas e ondas a cada 1d6+2', () {
    final r = GeradorDaLei(ScriptedDice([1, 7, 4])).reforcos();
    expect(r.vem, isTrue);
    expect(
      _campos(r).values.single,
      'Outra patrulha chega em 7 rodadas (2d6), e depois outra a cada 6 '
      'rodadas (1d6+2).',
    );
    expect(GeradorDaLei(ScriptedDice([4])).reforcos().vem, isFalse);
  });

  test('modificador do réu', () {
    expect(GeradorDaLei.modificadorDoReu(), 0);
    expect(
      GeradorDaLei.modificadorDoReu(
        reputacao: 2,
        mesmoAlinhamento: true,
        forasteiro: true,
      ),
      2,
    );
  });

  test('julgamento: dia bom dá +4 só no dia seguinte', () {
    // 10 (dia bom) → 4 +4 = 8 (neutro) → 5 (dia ruim) → 6 -4 = 2: condenado.
    // Pena leve: 2d6 3 +8 = 11, multa de 1d6 = 5 PO.
    final dados = ScriptedDice([10, 4, 5, 6, 3, 5]);
    final j = GeradorDaLei(dados).julgar(grau: GrauDoCrime.leve);
    expect(dados.remaining, 0);
    expect(j.dias.map((d) => d.total), [10, 8, 5, 2]);
    expect(j.condenado, isTrue);
    expect(j.pena!.descricao, 'Multa de 5 PO (1d6), paga na hora.');
    final c = _campos(j);
    expect(
      c['4 dias, 2d6 por dia'],
      'dia 1: 10, dia bom, +4 amanhã; dia 2: 4 +4 = 8, neutro; '
      'dia 3: 5, dia ruim, -4 amanhã; dia 4: 6 -4 = 2, condenado',
    );
    expect(c.keys, contains('Pena, 2d6: 3 +8 = 11'));
  });

  test('inocentado com 12 ou mais', () {
    final j = GeradorDaLei(
      ScriptedDice([11]),
    ).julgar(grau: GrauDoCrime.grave, modificador: 1);
    expect(j.condenado, isFalse);
    expect(j.titulo, 'Inocentado');
    expect(j.dias.single.total, 12);
  });

  test('crime especial é sempre condenado', () {
    // Pena: 2d6 7 -6 = 1, morte; 1d6 = 4, guilhotina.
    final j = GeradorDaLei(
      ScriptedDice([7, 4]),
    ).julgar(grau: GrauDoCrime.especial);
    expect(j.dias, isEmpty);
    expect(j.pena!.descricao, 'Morte, na guilhotina (1d6: 4).');
    expect(_campos(j).containsKey('Saídas'), isFalse);
  });

  test('penas por faixa e grau', () {
    Pena pena(GrauDoCrime g, List<int> v) =>
        GeradorDaLei(ScriptedDice(v)).pena(g);
    expect(pena(GrauDoCrime.grave, [9]).descricao, startsWith('Degredo, banido'));
    expect(
      pena(GrauDoCrime.grave, [12, 6]).descricao,
      'Prisão por 6 anos (2d6).',
    );
    expect(
      pena(GrauDoCrime.medio, [2, 5]).descricao,
      'Prisão por 5 meses (2d6).',
    );
    expect(
      pena(GrauDoCrime.medio, [4, 7]).descricao,
      'Multa de 70 PO (2d6 × 10), paga na hora.',
    );
    expect(
      pena(GrauDoCrime.leve, [6, 3]).descricao,
      contains('estigma público por 4 dias (1d4+1)'),
    );
  });

  test('apelação: 10 ou mais perdoa', () {
    final a = GeradorDaLei(ScriptedDice([11])).apelar(GrauDoCrime.grave);
    expect(a.total, 9);
    expect(a.perdoado, isFalse);
    expect(a.campos().single.key, 'Apelação, 2d6: 11 -2 = 9');
    final b = GeradorDaLei(ScriptedDice([10])).apelar(GrauDoCrime.leve);
    expect(b.perdoado, isTrue);
    expect(b.campos().single.key, 'Apelação, 2d6: 10');
    expect(
      () => GeradorDaLei(ScriptedDice([])).apelar(GrauDoCrime.especial),
      throwsArgumentError,
    );
  });

  test('Livro II, Tabela 6.14', () {
    PenaDoLivroII p(ClasseDoLivroII c, List<int> v) =>
        GeradorDaLei(ScriptedDice(v)).penaDoLivroII(c);
    expect(p(ClasseDoLivroII.simples, [1]).descricao, 'Reprimenda pública.');
    expect(
      p(ClasseDoLivroII.medio, [4, 2, 3]).descricao,
      '2 dias de prisão (1d6) e 30 PO de multa (1d10 × 10).',
    );
    final grave = p(ClasseDoLivroII.grave, [3, 5]);
    expect(grave.descricao, 'Banimento por 9 anos (1d6+4).');
    expect(grave.campos().single.key, 'Crime grave, 1d6+4: 3+4 = 7');
    expect(p(ClasseDoLivroII.gravissimo, [6]).descricao, 'Execução pública.');
  });

  test('fugitivo: reconhecido e caçado', () {
    final dados = ScriptedDice([3, 2, 2, 8]);
    final f = GeradorDaLei(dados).fugitivo(GrauDoCrime.grave);
    expect(dados.calls, ['1d6', '1d6', '1d6', '2d6']);
    expect(f.titulo, 'Reconhecido e caçado');
    final c = _campos(f);
    expect(c['Recompensa'], 'Cartaz de procura-se: 500 PO.');
    expect(
      c['Caçadores, 1–3 em 1d6: 2'],
      '1d6: 2, 8 guardas de um destacamento (2d6) aparecem nos próximos '
      'dias. Livro III, p. 190.',
    );
  });

  test('fugitivo leve passa sem cartaz', () {
    final f = GeradorDaLei(ScriptedDice([3])).fugitivo(GrauDoCrime.leve);
    expect(f.reconhecido, isFalse);
    expect(_campos(f)['Recompensa'], startsWith('Nenhuma'));
  });

  test('vivo ou morto só no especial', () {
    final f = GeradorDaLei(ScriptedDice([6])).fugitivo(GrauDoCrime.especial);
    expect(
      _campos(f)['Recompensa'],
      'Cartaz de procura-se: 1000 PO, vivo ou morto.',
    );
  });

  test('julgamentos sorteados sempre terminam', () {
    final g = GeradorDaLei(DiceRoller.withSeed(5));
    for (final grau in GrauDoCrime.values) {
      for (var i = 0; i < 100; i++) {
        final j = g.julgar(grau: grau, modificador: -3);
        expect(j.dias.length, lessThan(365));
        expect(j.campos(), isNotEmpty);
      }
    }
  });
}
