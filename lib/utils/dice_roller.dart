import 'dart:math';

import '../enums/dice_enums.dart';

// Classe que representa uma rolagem de dados
class DiceRoll {
  final DiceType type;
  final int quantity;
  final int modifier;

  const DiceRoll({required this.type, this.quantity = 1, this.modifier = 0})
    : assert(quantity > 0, 'Quantity must be at least 1'),
      assert(modifier >= 0, 'Modifier must be non-negative');

  // Calcula o valor mínimo possível
  int get min => quantity * 1 + modifier;

  // Calcula o valor máximo possível
  int get max => quantity * type.sides + modifier;

  @override
  String toString() {
    final modStr = modifier != 0 ? '${modifier >= 0 ? '+' : ''}$modifier' : '';
    return '${quantity}d${type.sides}$modStr';
  }
}

// Classe responsável por executar as rolagens
class DiceRoller {
  final Random _random;

  DiceRoller() : _random = Random();

  DiceRoller.withSeed(int seed) : _random = Random(seed);

  // Executa uma rolagem única
  int roll(DiceRoll diceRoll) {
    var total = 0;
    for (var i = 0; i < diceRoll.quantity; i++) {
      total += _random.nextInt(diceRoll.type.sides) + 1;
    }
    return total + diceRoll.modifier;
  }

  /// Rola [times] dados de [sides] lados e soma (ex.: `rollDice(2, 6)` = 2d6).
  ///
  /// É o ponto único usado pelos geradores; testes podem sobrescrever este
  /// método para injetar resultados determinísticos. Fórmulas escritas
  /// ("1d6+1x10") passam por `Formula`, que rola por aqui.
  int rollDice(int times, int sides) {
    final diceType = DiceType.values.firstWhere(
      (d) => d.sides == sides,
      orElse: () => throw ArgumentError('Unsupported dice type: d$sides'),
    );
    return roll(DiceRoll(type: diceType, quantity: times));
  }
}
