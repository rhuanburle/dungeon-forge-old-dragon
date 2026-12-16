// services/room_size_calculator.dart

import '../utils/dice_roller.dart';

/// Serviço responsável por calcular o número de salas baseado nas fórmulas da tabela
///
/// Coluna 9 da Tabela 9.1 (LB1 p. 143): Grande 3d6+4, Média 2d6+4,
/// Pequena 1d6+4, Pequena 1d6+6, Média 2d6+6, Grande 3d6+6.
class RoomSizeCalculator {
  final DiceRoller _dice;

  RoomSizeCalculator({DiceRoller? dice}) : _dice = dice ?? DiceRoller();

  /// Calcula o número de salas baseado na fórmula da tabela
  int calculateRoomCount(
    String sizeFormula, {
    int? customRoomCount,
    int? minRooms,
    int? maxRooms,
  }) {
    // Se foi especificado um número customizado, usa ele
    if (customRoomCount != null && customRoomCount > 0) {
      return customRoomCount;
    }

    // Calcula baseado na fórmula da tabela
    int roomCount = _parseSizeFormula(sizeFormula);

    // Aplica restrições de min/max se especificadas. Mínimo maior que o
    // máximo é tratado como faixa invertida (os dois são trocados).
    if (minRooms != null && maxRooms != null) {
      final low = minRooms < maxRooms ? minRooms : maxRooms;
      final high = minRooms < maxRooms ? maxRooms : minRooms;
      if (roomCount < low || roomCount > high) {
        // Fora da faixa: sorteia um valor uniforme dentro dela.
        roomCount = low + _uniform(high - low + 1) - 1;
      }
    } else if (minRooms != null && roomCount < minRooms) {
      roomCount = minRooms;
    } else if (maxRooms != null && roomCount > maxRooms) {
      roomCount = maxRooms;
    }

    return roomCount;
  }

  /// Número de 1 a [size] com chance igual, usando os dados disponíveis
  /// (d2 a d100). Faixas maiores que 100 combinam duas jogadas de d100.
  int _uniform(int size) {
    if (size <= 1) return 1;
    const dice = [2, 3, 4, 6, 8, 10, 12, 20, 100];
    for (final sides in dice) {
      if (sides >= size) {
        var value = _dice.rollDice(1, sides);
        while (value > size) {
          value = _dice.rollDice(1, sides);
        }
        return value;
      }
    }
    // Acima de 100: casas de d100 (0-9999), aceitando só até [size].
    while (true) {
      final value = (_dice.rollDice(1, 100) - 1) * 100 + _dice.rollDice(1, 100);
      if (value <= size) return value;
    }
  }

  /// Rola a fórmula da Coluna 9 (ex.: "2d6 + 4 salas" → 2d6+4).
  int _parseSizeFormula(String formula) {
    final match = RegExp(
      r'(\d+)d(\d+)\s*\+\s*(\d+)',
    ).firstMatch(formula.toLowerCase());
    if (match == null) {
      throw ArgumentError('Fórmula de salas não reconhecida: $formula');
    }
    final diceCount = int.parse(match.group(1)!);
    final diceSides = int.parse(match.group(2)!);
    final bonus = int.parse(match.group(3)!);
    return _dice.rollDice(diceCount, diceSides) + bonus;
  }
}
