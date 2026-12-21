import 'package:dungeon_forge/services/urban/status.dart';
import 'package:dungeon_forge/services/urban/urban_enums.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../utils/scripted_dice.dart';

void main() {
  // Testando Status, Urbana p. 11: 1d6 igual ou menor que o Status passa.
  test('igual ao Status é sucesso, acima é falha', () {
    final passa = testarStatus(StatusDistrito.status3, ScriptedDice([3]));
    expect(passa.sucesso, isTrue);
    expect(passa.titulo, 'Sucesso no Status');
    final falha = testarStatus(StatusDistrito.status3, ScriptedDice([4]));
    expect(falha.sucesso, isFalse);
    expect(falha.titulo, 'Falha no Status');
  });

  test('Status 5 só falha no 6; Status 1 só passa no 1', () {
    expect(
      testarStatus(StatusDistrito.status5, ScriptedDice([5])).sucesso,
      isTrue,
    );
    expect(
      testarStatus(StatusDistrito.status5, ScriptedDice([6])).sucesso,
      isFalse,
    );
    expect(
      testarStatus(StatusDistrito.status1, ScriptedDice([1])).sucesso,
      isTrue,
    );
    expect(
      testarStatus(StatusDistrito.status1, ScriptedDice([2])).sucesso,
      isFalse,
    );
  });

  test('a ficha mostra o dado e, no sucesso, o dado como medida', () {
    final dados = ScriptedDice([2]);
    final t = testarStatus(StatusDistrito.status3, dados);
    expect(dados.calls, ['1d6']);
    final campos = Map.fromEntries(t.campos());
    expect(campos['Distrito'], 'Status 3 – Distrito Comum');
    expect(campos['3 ou menos em 1d6: 2'], 'Sucesso.');
    expect(campos.keys, contains('Medida'));
    final f = Map.fromEntries(
      testarStatus(StatusDistrito.status3, ScriptedDice([6])).campos(),
    );
    expect(f['3 ou menos em 1d6: 6'], 'Falha.');
    expect(f.keys, isNot(contains('Medida')));
  });
}
