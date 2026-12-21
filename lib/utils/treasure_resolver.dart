// utils/treasure_resolver.dart

import '../enums/table_enums.dart';
import 'dice_roller.dart';
import 'formula.dart';
import 'gem_resolver.dart';
import 'magic_item_resolver.dart';
import 'money_format.dart';
import 'valuable_object_resolver.dart';

/// Resolve fórmulas de tesouro dos livros em valores concretos.
///
/// Ex.: "1d6 x 1.000 PP + 1d6 x 200 PO + 1d6 Gemas" →
/// "3.000 PP + 800 PO + 2 Gemas: Decorativa (10 PO), Joia (1.000 PO)".
/// Entende PP, PO, Gemas (Tabela 9.8), Objetos de Valor (Tabela 9.7) e as
/// descrições da Coluna 15 da Tabela 9.2 ("1 Qualquer", "2 Qualquer"...).
/// Com `livroII`, os itens mágicos saem das Tabelas 8.2 a 8.11 do LB2.
class TreasureResolver {
  TreasureResolver._();

  /// Quantidade (fórmula de dados) seguida do que é: "1d6 × 1.000 PO".
  static final RegExp _unidade = RegExp(
    r'^(.+?)\s*(PP|PO|Gemas|Objetos de Valor)$',
    caseSensitive: false,
  );

  static String resolve(
    String template, {
    DiceRoller? dice,
    bool livroII = false,
  }) {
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
      results.add(_resolvePart(part, roller, livroII));
    }
    return results.join(' + ');
  }

  static String _resolvePart(String part, DiceRoller roller, bool livroII) {
    for (final item in MagicItem.values) {
      if (item.description.toLowerCase() == part.toLowerCase()) {
        return resolveMagicItem(item, dice: roller, livroII: livroII);
      }
    }

    final match = _unidade.firstMatch(part);
    final formula = match == null ? null : Formula.tentar(match.group(1)!);
    if (formula == null || !formula.temDado) return part;

    final unit = match!.group(2)!;
    final value = formula.rolar(roller);

    switch (unit.toLowerCase()) {
      case 'gemas':
        return _gems(value, roller);
      case 'objetos de valor':
        return _objects(value, roller);
      default:
        return formatMoedas(value, unit.toUpperCase());
    }
  }

  /// Sorteia os itens de um resultado da Coluna 15 (Tabela 9.2).
  static String resolveMagicItem(
    MagicItem item, {
    DiceRoller? dice,
    bool livroII = false,
  }) =>
      MagicItemResolver.resolve(item, dice: dice, livroII: livroII).join(', ');

  /// Tesouro pela Tabela 9.3 – Tesouros Aleatórios de Masmorras
  /// (OD2 Livro I – Regras Básicas, p. 149).
  ///
  /// Lista só o que saiu, ex.: "40 PO + 300 PP + 1 Gema: Decorativa
  /// (10 PO) + Item mágico: Poção de Cura". As peças de prata não têm
  /// chance na tabela, então sempre aparecem.
  static String resolveByLevel(
    TreasureLevel level, {
    DiceRoller? dice,
    bool livroII = false,
  }) {
    final roller = dice ?? DiceRoller();
    final row = _levelRows[level]!;
    final parts = <String>[];

    if (_chance(roller, row.goldChance)) {
      parts.add(formatMoedas(roller.rollDice(1, 6) * row.goldMultiplier, 'PO'));
    }
    parts.add(
      formatMoedas(
        roller.rollDice(row.silverDice, 6) * row.silverMultiplier,
        'PP',
      ),
    );

    if (_chance(roller, row.gemsChance)) {
      parts.add(_gems(roller.rollDice(1, row.gemsSides), roller));
    }

    if (_chance(roller, row.objectsChance)) {
      final count = row.objectsSides == 1
          ? 1
          : roller.rollDice(1, row.objectsSides);
      parts.add(_objects(count, roller));
    }

    if (row.magicChance > 0 && _chance(roller, row.magicChance)) {
      final item = MagicItemResolver.resolveCategory(
        MagicItemCategory.any,
        dice: roller,
        livroII: livroII,
      );
      parts.add('Item mágico: $item');
    }

    return parts.join(' + ');
  }

  static String _gems(int count, DiceRoller roller) =>
      '${GemResolver.countLabel(count)}: '
      '${GemResolver.resolve(count, dice: roller)}';

  static String _objects(int count, DiceRoller roller) =>
      '${ValuableObjectResolver.countLabel(count)}: '
      '${ValuableObjectResolver.resolve(count, dice: roller)}';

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
