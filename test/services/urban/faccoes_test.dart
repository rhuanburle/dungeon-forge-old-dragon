import 'package:dungeon_forge/services/urban/faccoes.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../utils/scripted_dice.dart';

Map<String, String> _campos(dynamic f) =>
    Map.fromEntries(f.campos() as List<MapEntry<String, String>>);

void main() {
  test('influência dá o dado; recursos e PV por nível (Urbana p. 39)', () {
    expect(
      [for (var n = 1; n <= 5; n++) Faccao('F', nivel: n).dado],
      [4, 6, 8, 10, 12],
    );
    expect(Faccao('F').recursos, [10, 10]);
    expect(Faccao('F', nivel: 2).recursos, [10, 10, 10]);
    expect(Faccao('F', nivel: 3).recursos, [15, 15, 15]);
    expect(Faccao('F', nivel: 4).recursos, [15, 15, 15, 15]);
    expect(Faccao('F', nivel: 5).recursos, [20, 20, 20, 20, 20]);
    expect(Faccao('F').xpParaSubir, 10);
    expect(Faccao('F', nivel: 4).xpParaSubir, 60);
    expect(Faccao('F', nivel: 5).xpParaSubir, isNull);
  });

  test('Tabela 2.10 Teste de Reação com Facções (p. 40)', () {
    expect(ReacaoDaFaccao.doTotal(-2), ReacaoDaFaccao.hostil);
    expect(ReacaoDaFaccao.doTotal(3), ReacaoDaFaccao.hostil);
    expect(ReacaoDaFaccao.doTotal(4), ReacaoDaFaccao.ameaca);
    expect(ReacaoDaFaccao.doTotal(5), ReacaoDaFaccao.ameaca);
    expect(ReacaoDaFaccao.doTotal(8), ReacaoDaFaccao.neutra);
    expect(ReacaoDaFaccao.doTotal(10), ReacaoDaFaccao.contato);
    expect(ReacaoDaFaccao.doTotal(15), ReacaoDaFaccao.aliada);
  });

  test('o exemplo do turno de facções (p. 41)', () {
    final mata = Faccao('Mata-Porcos', nivel: 2);
    final flautistas = Faccao('Flautistas');
    final trancadores = Faccao('Trancadores', xp: 7);
    final dados = ScriptedDice([3, 1, 3]);
    final f = Faccoes(dados)..todas.addAll([mata, flautistas, trancadores]);
    final turno = f.turno();
    expect(dados.calls, ['1d6', '1d4', '1d4']);
    expect(flautistas.xp, 1);
    expect(mata.xp, 3);
    expect(mata.recursos, [7, 10, 10]);
    expect(trancadores.nivel, 2);
    expect(trancadores.dado, 6);
    expect(trancadores.xp, 0);
    expect(trancadores.recursos, [7, 10, 10]);
    final c = _campos(turno);
    expect(c['Flautistas, 1d4: 1'], contains('+1 XP'));
    expect(c['Mata-Porcos, 1d6: 3'], contains('falha'));
    expect(c['Conflito no 3'], contains('Mata-Porcos e Trancadores'));
    expect(c['Trancadores sobe'], contains('nível 2'));
  });

  test('o 3º e o 5º nível restauram os recursos; destruído não volta', () {
    final f = Faccao('F', nivel: 2, xp: 15)..recursos.setAll(0, [0, 4, 10]);
    Faccoes(ScriptedDice([])).ganharXp(f, 5);
    expect(f.nivel, 3);
    expect(f.recursos, [0, 15, 15]);
    final g = Faccao('G', nivel: 4, xp: 59)
      ..recursos.setAll(0, [3, 15, 15, 15]);
    Faccoes(ScriptedDice([])).ganharXp(g, 1);
    expect(g.nivel, 5);
    expect(g.recursos, [20, 20, 20, 20, 20]);
  });

  test('no 5º nível o XP vira PV para os recursos feridos (p. 40)', () {
    final f = Faccao('F', nivel: 5)..recursos.setAll(0, [12, 18, 20, 0, 20]);
    Faccoes(ScriptedDice([])).ganharXp(f, 9);
    expect(f.recursos, [20, 19, 20, 0, 20]);
    expect(f.xp, 0);
  });

  test('dano vai no recurso com mais PV; sem recursos, a facção cai', () {
    final f = Faccao('F')..recursos.setAll(0, [4, 6]);
    final fs = Faccoes(ScriptedDice([]));
    fs.danificar(f, 8);
    expect(f.recursos, [4, 0]);
    fs.danificar(f, 5);
    expect(f.destruida, isTrue);
  });

  test('o grupo atrapalha: PV a menos; a facção atrapalha: XP', () {
    final f = Faccao('F', nivel: 2);
    final fs = Faccoes(ScriptedDice([5, 4]))..todas.add(f);
    final a = fs.grupoAtrapalhou(f);
    expect(f.recursos, [5, 10, 10]);
    expect(a.titulo, 'O grupo atrapalhou F');
    fs.faccaoAtrapalhou(f);
    expect(f.xp, 4);
  });

  test('o XP que leva do 4º ao 5º nível aparece como XP', () {
    final f = Faccao('F', nivel: 4, xp: 55);
    final fs = Faccoes(ScriptedDice([8]))..todas.add(f);
    final ficha = fs.faccaoAtrapalhou(f);
    expect(f.nivel, 5);
    expect(_campos(ficha)['Ganho, 1d10: 8'], '+8 XP.');
  });

  test('outro Hostil na vingança total não volta a trilha a 1', () {
    final f = Faccao('F')
      ..vinganca = Vinganca.total
      ..trilha = 4;
    Faccoes(ScriptedDice([2])).reagir(f);
    expect((f.vinganca, f.trilha), (Vinganca.total, 4));
  });

  test('reação com +4/-4 e as duas vinganças (p. 40–41)', () {
    final f = Faccao('F');
    final fs = Faccoes(ScriptedDice([6, 2, 3, 6, 1]));
    // 2d6 6 -4 = 2: Hostil, vingança total com trilha 1.
    final r = fs.reagir(f, modificador: -4);
    expect(r.reacao, ReacaoDaFaccao.hostil);
    expect(f.vinganca, Vinganca.total);
    expect(f.trilha, 1);
    // 1d6 2 > 1: nada, trilha sobe a 2. Depois 1d6 3 > 2: trilha 3.
    expect(fs.testarVinganca(f).veio, isFalse);
    expect(f.trilha, 2);
    fs.testarVinganca(f);
    expect(f.trilha, 3);
    // 1d6 6 > 3: trilha 4; 1d6 1 ≤ 4: a facção vem matar.
    fs.testarVinganca(f);
    final v = fs.testarVinganca(f);
    expect(v.veio, isTrue);
    expect(f.vinganca, Vinganca.total);
  });

  test('vingança de Ameaça: um teste só, e acabou', () {
    final f = Faccao('F');
    final fs = Faccoes(ScriptedDice([4, 2]));
    expect(fs.reagir(f).reacao, ReacaoDaFaccao.ameaca);
    expect(f.vinganca, Vinganca.simples);
    expect(fs.testarVinganca(f).veio, isFalse);
    expect(f.vinganca, isNull);
    expect(f.trilha, 0);
  });
}
