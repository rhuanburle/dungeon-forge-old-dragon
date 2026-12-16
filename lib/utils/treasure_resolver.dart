// utils/treasure_resolver.dart

import '../enums/table_enums.dart';
import 'dice_roller.dart';
import 'gem_resolver.dart';
import 'magic_item_resolver.dart';
import 'valuable_object_resolver.dart';

/// Resolve fórmulas de tesouro dos livros em valores concretos.
///
/// Ex.: "1d6 x 1.000 PP + 1d6 x 200 PO + 1d6 Gemas" →
/// "3000 PP + 800 PO + 2 Gemas: Decorativa (10 PO), Joia (1.000 PO)".
/// Entende PP, PO, Gemas (Tabela 9.8), Objetos de Valor (Tabela 9.7) e as
/// descrições da Coluna 15 da Tabela 9.2 ("1 Qualquer", "2 Qualquer"...).
class TreasureResolver {
  TreasureResolver._();

  static final RegExp _dicePattern = RegExp(
    r'^(\d+)d(\d+)(?:\s*[×x*]\s*([\d.]+))?\s*(PP|PO|Gemas|Objetos de Valor)$',
    caseSensitive: false,
  );

  static String resolve(String template, {DiceRoller? dice}) {
    final roller = dice ?? DiceRoller();
    template = template.trim();
    if (template.isEmpty ||
        template == '—' ||
        template.toLowerCase().startsWith('nenhum')) {
      return 'Nenhum';
    }

    final results = <String>[];
    for (final rawPart in template.split('+')) {
      final part = rawPart.trim();
      if (part.isEmpty) continue;
      results.add(_resolvePart(part, roller));
    }
    return results.join(' + ');
  }

  static String _resolvePart(String part, DiceRoller roller) {
    for (final item in MagicItem.values) {
      if (item.description.toLowerCase() == part.toLowerCase()) {
        return resolveMagicItem(item, dice: roller);
      }
    }

    final match = _dicePattern.firstMatch(part);
    if (match == null) return part;

    final times = int.parse(match.group(1)!);
    final sides = int.parse(match.group(2)!);
    final multiplier = match.group(3);
    final unit = match.group(4)!;

    var value = roller.rollDice(times, sides);
    if (multiplier != null) {
      // "1.000" usa ponto como separador de milhar.
      value *= int.parse(multiplier.replaceAll('.', ''));
    }

    switch (unit.toLowerCase()) {
      case 'gemas':
        return '$value Gemas: ${GemResolver.resolve(value, dice: roller)}';
      case 'objetos de valor':
        return '$value Objetos de Valor: '
            '${ValuableObjectResolver.resolve(value, dice: roller)}';
      default:
        return '$value ${unit.toUpperCase()}';
    }
  }

  /// Sorteia os itens de um resultado da Coluna 15 (Tabela 9.2).
  static String resolveMagicItem(MagicItem item, {DiceRoller? dice}) =>
      MagicItemResolver.resolve(item, dice: dice).join(', ');

  /// Tesouro pela Tabela 9.3 – Tesouros Aleatórios de Masmorras
  /// (OD2 Livro I – Regras Básicas, p. 149).
  ///
  /// Formato: "PO: … + PP: … + Gemas: … + Objetos de Valor: … +
  /// Itens Mágicos: …".
  static String resolveByLevel(TreasureLevel level, {DiceRoller? dice}) {
    final roller = dice ?? DiceRoller();
    final row = _levelRows[level]!;

    final gold = _chance(roller, row.goldChance)
        ? '${roller.rollDice(1, 6) * row.goldMultiplier} PO'
        : 'Nenhum PO';
    final silver =
        '${roller.rollDice(row.silverDice, 6) * row.silverMultiplier} PP';

    final gems = _chance(roller, row.gemsChance)
        ? _gems(roller.rollDice(1, row.gemsSides), roller)
        : 'Nenhuma Gema';

    String objects = 'Nenhum Objeto de Valor';
    if (_chance(roller, row.objectsChance)) {
      final count = row.objectsSides == 1
          ? 1
          : roller.rollDice(1, row.objectsSides);
      final label = count == 1 ? 'Objeto de Valor' : 'Objetos de Valor';
      objects =
          '$count $label: ${ValuableObjectResolver.resolve(count, dice: roller)}';
    }

    String magic = 'Nenhum Item Mágico';
    if (row.magicChance > 0 && _chance(roller, row.magicChance)) {
      magic = MagicItemResolver.resolveCategory(
        MagicItemCategory.any,
        dice: roller,
      );
    }

    return [
      'PO: $gold',
      'PP: $silver',
      'Gemas: $gems',
      'Objetos de Valor: $objects',
      'Itens Mágicos: $magic',
    ].join(' + ');
  }

  static String _gems(int count, DiceRoller roller) =>
      '$count Gemas: ${GemResolver.resolve(count, dice: roller)}';

  /// "X em 1d6": verdadeiro se 1d6 ≤ [inSix]. 6 = sempre (sem jogada).
  static bool _chance(DiceRoller roller, int inSix) {
    if (inSix >= 6) return true;
    if (inSix <= 0) return false;
    return roller.rollDice(1, 6) <= inSix;
  }

  // Tabela 9.3 (LB1 p. 149), uma linha por faixa de nível.
  static const Map<TreasureLevel, _LevelRow> _levelRows = {
    // 1º: PO 1-3 em 1d6, 1d6x10 | PP 1d6x100 | Gemas 1 em 1d6, 1d3 |
    //     Objetos 1 em 1d6, 1 | Itens –
    TreasureLevel.level1: _LevelRow(3, 10, 1, 100, 1, 3, 1, 1, 0),
    // 2º-3º: PO 1-3 em 1d6, 1d6x10 | PP 2d6x100 | Gemas 1 em 1d6, 1d4 |
    //        Objetos 1 em 1d6, 1d2 | Itens –
    TreasureLevel.level2to3: _LevelRow(3, 10, 2, 100, 1, 4, 1, 2, 0),
    // 4º-5º: PO 1d6x200 | PP 1d6x1.000 | Gemas 1 em 1d6, 1d6 |
    //        Objetos 1 em 1d6, 1d4 | Itens 1 em 1d6
    TreasureLevel.level4to5: _LevelRow(6, 200, 1, 1000, 1, 6, 1, 4, 1),
    // 6º-7º: PO 1d6x500 | PP 1d6x2.000 | Gemas 1-2 em 1d6, 1d6 |
    //        Objetos 1 em 1d6, 1d6 | Itens 1 em 1d6
    TreasureLevel.level6to7: _LevelRow(6, 500, 1, 2000, 2, 6, 1, 6, 1),
    // 8º-9º: PO 1d6x1.000 | PP 1d6x3.000 | Gemas 1-2 em 1d6, 1d10 |
    //        Objetos 1-2 em 1d6, 1d10 | Itens 1 em 1d6
    TreasureLevel.level8to9: _LevelRow(6, 1000, 1, 3000, 2, 10, 2, 10, 1),
    // 10º+: PO 1d6x2.000 | PP 1d6x5.000 | Gemas 1-3 em 1d6, 1d12 |
    //       Objetos 1-2 em 1d6, 1d12 | Itens 1 em 1d6
    TreasureLevel.level10plus: _LevelRow(6, 2000, 1, 5000, 3, 12, 2, 12, 1),
  };
}

class _LevelRow {
  /// Chances "X em 1d6" (6 = sempre; 0 = nunca).
  final int goldChance;
  final int goldMultiplier;
  final int silverDice;
  final int silverMultiplier;
  final int gemsChance;
  final int gemsSides;
  final int objectsChance;

  /// Lados do dado de quantidade; 1 = quantidade fixa 1.
  final int objectsSides;
  final int magicChance;

  const _LevelRow(
    this.goldChance,
    this.goldMultiplier,
    this.silverDice,
    this.silverMultiplier,
    this.gemsChance,
    this.gemsSides,
    this.objectsChance,
    this.objectsSides,
    this.magicChance,
  );
}
