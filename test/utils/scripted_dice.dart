// test/utils/scripted_dice.dart

import 'package:dungeon_forge/utils/dice_roller.dart';

/// Dado com resultados pré-definidos para testes determinísticos.
///
/// Cada chamada a [rollDice] consome o próximo valor de [values] (o total
/// já somado, ex.: 7 para uma jogada de 2d6) e registra a jogada em [calls].
/// Sem valores, é erro; a não ser que [depois] role o resto.
class ScriptedDice extends DiceRoller {
  final List<int> values;
  final List<String> calls = [];
  final DiceRoller? depois;
  int _next = 0;

  ScriptedDice(this.values, {this.depois});

  /// Quantos valores ainda não foram consumidos.
  int get remaining => values.length - _next;

  @override
  int rollDice(int times, int sides) {
    if (_next >= values.length) {
      final resto = depois;
      if (resto != null) return resto.rollDice(times, sides);
      throw StateError('ScriptedDice sem valores para ${times}d$sides');
    }
    final value = values[_next++];
    if (value < times || value > times * sides) {
      throw StateError('$value impossível em ${times}d$sides');
    }
    calls.add('${times}d$sides');
    return value;
  }
}
