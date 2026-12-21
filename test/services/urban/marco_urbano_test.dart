import 'package:dungeon_forge/services/urban/marco_urbano.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../utils/scripted_dice.dart';

Map<String, String> _campos(dynamic f) =>
    Map.fromEntries(f.campos() as List<MapEntry<String, String>>);

void main() {
  test('localidades numeradas para o 1d10 (Urbana p. 82–87)', () {
    expect(LocalidadeDoMarco.values, hasLength(10));
    expect(LocalidadeDoMarco.doDado(1), LocalidadeDoMarco.igreja);
    expect(LocalidadeDoMarco.doDado(7), LocalidadeDoMarco.guilda);
    expect(LocalidadeDoMarco.doDado(10), LocalidadeDoMarco.arredor);
  });

  test('sem ocorrência a trilha sobe; com ocorrência volta a 1 (p. 83)', () {
    // Dia 1: trilha 1, 1d6 4 > 1: sem incidente, trilha 2.
    // Dia 2: 1d6 2 ≤ 2: 2d6 7, Caravana Atrasada; trilha volta a 1.
    final e = EstadiaNoMarco(ScriptedDice([4, 2, 7]));
    final d1 = e.fimDoDia();
    expect(d1.titulo, 'Fim do dia 1: sem incidentes');
    expect(e.trilha, 2);
    expect(e.dia, 2);
    final d2 = e.fimDoDia();
    expect(d2.titulo, 'Fim do dia 2: caravana atrasada');
    expect(e.caravanaAtrasada, isTrue);
    expect(e.trilha, 1);
    expect(_campos(d2)['Ocorrência, 2d6: 7'], contains('dobro'));
  });

  test('a trilha não passa de 6, e no 6 a ocorrência é certa', () {
    final e = EstadiaNoMarco(ScriptedDice([6, 6, 6, 6, 6, 6, 12, 2]));
    for (var i = 0; i < 5; i++) {
      e.fimDoDia();
    }
    expect(e.trilha, 6);
    // 1d6 6 ≤ 6: 2d6 12, ataque de 2d4 = 2 bandidos.
    expect(e.fimDoDia().titulo, 'Fim do dia 6: ataque');
    expect(e.trilha, 1);
  });

  test('clima estranho sobe a trilha e manda às especiais (p. 83)', () {
    // 1d6 1: 2d6 3 clima estranho, trilha 1 → 2. Depois 1d6 1: especiais
    // 2d6 2, nada acontece: a trilha fica em 2.
    final e = EstadiaNoMarco(ScriptedDice([1, 3, 1, 2]));
    e.fimDoDia();
    expect(e.trilha, 2);
    expect(e.climaEstranho, isTrue);
    final d = e.fimDoDia();
    expect(d.titulo, 'Fim do dia 2: nada acontece');
    expect(e.trilha, 2);
  });

  test('o clima estranho manda às especiais só a ocorrência seguinte', () {
    final e = EstadiaNoMarco(ScriptedDice([1, 3, 1, 2]));
    e
      ..fimDoDia()
      ..fimDoDia();
    expect(e.climaEstranho, isFalse);
  });

  test('9–10 joga nas especiais; incêndio destrói 1d3 localidades', () {
    // 1d6 1: 2d6 9 → especiais 2d6 9: Medo.
    final e = EstadiaNoMarco(ScriptedDice([1, 9, 9]));
    expect(e.fimDoDia().titulo, 'Fim do dia 1: medo');
    // 1d6 1: 2d6 5, incêndio; 1d3 2: 1d10 6 e 6 de novo, então 3.
    final f = EstadiaNoMarco(ScriptedDice([1, 5, 2, 6, 6, 3]));
    final fim = f.fimDoDia();
    expect(f.destruidas, {LocalidadeDoMarco.taverna, LocalidadeDoMarco.torre});
    expect(_campos(fim)['Ocorrência, 2d6: 5'], contains('Taverna'));
  });

  test('ataque de 2d4 bandidos e incêndio completo encerra a estadia', () {
    final e = EstadiaNoMarco(ScriptedDice([1, 11, 5]));
    final a = e.fimDoDia();
    expect(_campos(a)['Ocorrência, 2d6: 11'], contains('5 bandidos'));
    final f = EstadiaNoMarco(ScriptedDice([1, 3, 1, 12]));
    f.fimDoDia();
    f.fimDoDia();
    expect(f.encerrada, isTrue);
  });

  test('eventos do Arredor, 2d6 por acampado (p. 87)', () {
    // 2: barraca em chamas com 1–3 em 1d6 (2: pegou fogo); 3: roubo;
    // 4: 2d4 6 bandidos; 7: nada.
    final dados = ScriptedDice([2, 2, 3, 4, 6, 7]);
    final a = EstadiaNoMarco(dados).arredor(4);
    expect(dados.remaining, 0);
    final c = _campos(a);
    expect(c['Acampado 1, 2d6: 2'], contains('JP'));
    expect(c['Acampado 2, 2d6: 3'], contains('metade'));
    expect(c['Acampado 3, 2d6: 4'], contains('6 bandidos'));
    expect(c['Acampado 4, 2d6: 7'], 'Nada acontece.');
  });

  test('bebedeira: 1d4+2 × 10 PO, ajudantes 1d6 e briga 1 em 1d6 (p. 86)', () {
    final dados = ScriptedDice([2, 5, 1]);
    final b = EstadiaNoMarco(dados).bebedeira();
    final c = _campos(b);
    expect(c['Gasto, 1d4+2 × 10'], contains('40 PO'));
    expect(c['Ajudantes, 1d6'], contains('5'));
    expect(c['Briga, 1 em 1d6: 1'], contains('Briga de taverna'));
  });

  test('treinar e farrear custam 100 PO por nível e dão o mesmo em XP', () {
    expect(custoDoTreino(3), 300);
  });
}
