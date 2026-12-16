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

    // Aplica restrições de min/max se especificadas
    if (minRooms != null && maxRooms != null) {
      // Se ambos min e max estão definidos, gera um valor aleatório dentro do range
      if (roomCount < minRooms || roomCount > maxRooms) {
        // Usa uma abordagem que funciona com qualquer range
        final range = maxRooms - minRooms + 1;
        if (range <= 6) {
          // Para ranges pequenos, usa d6 e ajusta
          roomCount = _dice.rollDice(1, 6);
          while (roomCount > range) {
            roomCount = _dice.rollDice(1, 6);
          }
          roomCount = minRooms + roomCount - 1;
        } else if (range <= 20) {
          // Para ranges médios, usa d20 e ajusta
          roomCount = _dice.rollDice(1, 20);
          while (roomCount > range) {
            roomCount = _dice.rollDice(1, 20);
          }
          roomCount = minRooms + roomCount - 1;
        } else {
          // Para ranges grandes, usa d100 e ajusta
          roomCount = _dice.rollDice(1, 100);
          while (roomCount > range) {
            roomCount = _dice.rollDice(1, 100);
          }
          roomCount = minRooms + roomCount - 1;
        }
      }
    } else if (minRooms != null && roomCount < minRooms) {
      // Se apenas min está definido, usa o valor mínimo
      roomCount = minRooms;
    } else if (maxRooms != null && roomCount > maxRooms) {
      // Se apenas max está definido, usa o valor máximo
      roomCount = maxRooms;
    }

    return roomCount;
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
