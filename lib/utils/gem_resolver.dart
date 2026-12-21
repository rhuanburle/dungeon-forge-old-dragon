// utils/gem_resolver.dart

import 'dice_roller.dart';
import 'money_format.dart';

/// Gemas pela Tabela 9.8 (OD2 Livro I – Regras Básicas, p. 157), 2d6:
/// 2-3 Preciosa 500 PO; 4-5 Ornamental 50 PO; 6-7 e 8-9 Decorativa 10 PO;
/// 10-11 Semipreciosa 100 PO; 12 Joia 1.000 PO.
///
/// Estado da gema (mesma página):
/// - 1-2 em 1d6: a gema está bruta, sem lapidação, e perde 25% do valor.
/// - 1 em 1d6: a gema está danificada e vale 50%.
/// As duas jogadas são independentes; se ambas acontecem, os descontos se
/// acumulam (75% × 50%).
class GemResolver {
  GemResolver._();

  /// Sorteia [count] gemas (2d6 categoria, 1d6 lapidação, 1d6 dano cada) e
  /// agrupa as iguais, ex.: "2 Decorativas (10 PO cada), Preciosa bruta
  /// (375 PO)".
  static String resolve(int count, {DiceRoller? dice}) {
    final roller = dice ?? DiceRoller();
    final groups = <String, _GemGroup>{};
    for (int i = 0; i < count; i++) {
      final (:gem, :uncut, :damaged) = sortear(roller);
      final key = describe(gem, uncut: uncut, damaged: damaged);
      groups.putIfAbsent(key, () => _GemGroup(gem, uncut, damaged)).count++;
    }
    return groups.values.map((g) => g.text).join(', ');
  }

  /// Uma gema: 2d6 na Tabela 9.8, 1d6 para bruta (1-2) e 1d6 para
  /// danificada (1), nessa ordem.
  static ({GemData gem, bool uncut, bool damaged}) sortear(DiceRoller roller) {
    final gem = gemFor(roller.rollDice(2, 6));
    final uncut = roller.rollDice(1, 6) <= 2;
    final damaged = roller.rollDice(1, 6) == 1;
    return (gem: gem, uncut: uncut, damaged: damaged);
  }

  /// "1 Gema" ou "3 Gemas".
  static String countLabel(int count) => count == 1 ? '1 Gema' : '$count Gemas';

  /// Linha da Tabela 9.8 para um resultado de 2d6.
  static GemData gemFor(int roll) {
    if (roll < 2 || roll > 12) {
      throw ArgumentError('2d6 deve estar entre 2 e 12: $roll');
    }
    if (roll <= 3) return const GemData('Preciosa', 500);
    if (roll <= 5) return const GemData('Ornamental', 50);
    if (roll <= 9) return const GemData('Decorativa', 10);
    if (roll <= 11) return const GemData('Semipreciosa', 100);
    return const GemData('Joia', 1000);
  }

  /// Valor em PO considerando bruta (−25%) e danificada (50%).
  static double valueOf(
    GemData gem, {
    bool uncut = false,
    bool damaged = false,
  }) {
    var value = gem.baseValue.toDouble();
    if (uncut) value *= 0.75;
    if (damaged) value *= 0.5;
    return value;
  }

  /// Ex.: "Preciosa (500 PO)", "Joia bruta e danificada (375 PO)".
  static String describe(
    GemData gem, {
    bool uncut = false,
    bool damaged = false,
  }) {
    final states = [if (uncut) 'bruta', if (damaged) 'danificada'];
    final name = states.isEmpty
        ? gem.category
        : '${gem.category} ${states.join(' e ')}';
    final value = valueOf(gem, uncut: uncut, damaged: damaged);
    return '$name (${formatPo(value)})';
  }
}

/// Dados de uma gema (Tabela 9.8)
class GemData {
  final String category;

  /// Valor de mercado da gema lapidada e intacta, em PO.
  final int baseValue;

  const GemData(this.category, this.baseValue);

  /// Valor formatado, ex.: "1.000 PO".
  String get value => formatPo(baseValue.toDouble());

  @override
  String toString() => '$category ($value)';
}

class _GemGroup {
  final GemData gem;
  final bool uncut;
  final bool damaged;
  int count = 0;

  _GemGroup(this.gem, this.uncut, this.damaged);

  static const Map<String, String> _plurals = {
    'Preciosa': 'Preciosas',
    'Ornamental': 'Ornamentais',
    'Decorativa': 'Decorativas',
    'Semipreciosa': 'Semipreciosas',
    'Joia': 'Joias',
  };

  String get text {
    if (count == 1) {
      return GemResolver.describe(gem, uncut: uncut, damaged: damaged);
    }
    final states = [if (uncut) 'brutas', if (damaged) 'danificadas'];
    final category = _plurals[gem.category] ?? gem.category;
    final name = states.isEmpty ? category : '$category ${states.join(' e ')}';
    final value = GemResolver.valueOf(gem, uncut: uncut, damaged: damaged);
    return '$count $name (${formatPo(value)} cada)';
  }
}
