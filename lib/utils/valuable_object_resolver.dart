// utils/valuable_object_resolver.dart

import 'dice_roller.dart';
import 'money_format.dart';

/// Objetos de Valor pela Tabela 9.7 (OD2 Livro I – Regras Básicas, p. 157).
///
/// Joga-se 2d6 na coluna Tipo e depois 2d6 na coluna do tipo (p. 157).
/// Regras da p. 156: objetos marcados com * "acrescentam 1 a carga do
/// personagem" e "cada objeto de valor está cotado em 2d6 x 100 PO" (o
/// Mestre não revela o valor antes de uma avaliação).
class ValuableObjectResolver {
  ValuableObjectResolver._();

  static const List<String> _mercadoria = [
    'Peles de Animais Raros', // 2-3
    'Objetos de Marfim', // 4-5
    'Sacas de Especiaria', // 6-7
    'Sacas de Incenso', // 8-9
    'Tecidos Nobres', // 10-11
    'Metros de Fina Seda', // 12
  ];
  static const List<String> _loucas = [
    'Objetos de Vidro Soprado',
    'Copos de Vidro e com Prata',
    'Baixelas de Louça',
    'Baixelas de Porcelana com ouro',
    'Vaso de Porcelana',
    'Cálices de Vidro com pedraria',
  ];
  static const List<String> _utensilios = [
    'Religiosos de Cobre',
    'Talheres de Prata',
    'Candelabros de Prata',
    'Cutelaria Fina',
    'Cálices de Ouro',
    'Religiosos de Ouro',
  ];
  static const List<String> _obrasDeArte = [
    'Móveis com Marchetaria',
    'Tapeçaria Fina',
    'Livro Raro',
    'Escultura',
    'Tela Pintada',
    'Estatueta em Bronze',
  ];
  static const List<String> _joias = [
    'Cordão de Prata',
    'Brincos de Pérola',
    'Bracelete de Prata',
    'Pingente de Pedraria',
    'Camafeu de Ouro',
    'Tiara com Pedraria',
  ];

  /// Objetos marcados com * na Tabela 9.7 (somam 1 à carga).
  static const Set<String> heavy = {
    'Peles de Animais Raros',
    'Sacas de Especiaria',
    'Sacas de Incenso',
    'Tecidos Nobres',
    'Metros de Fina Seda',
    'Móveis com Marchetaria',
    'Tapeçaria Fina',
    'Escultura',
    'Tela Pintada',
    'Estatueta em Bronze',
  };

  /// Sorteia [count] objetos (2d6 tipo, 2d6 objeto, 2d6 x 100 PO de valor
  /// cada) e agrupa os iguais, ex.: "Tapeçaria Fina (700 PO, carga +1)".
  static String resolve(int count, {DiceRoller? dice}) {
    final roller = dice ?? DiceRoller();
    final groups = <String, (String, int, int)>{};
    for (int i = 0; i < count; i++) {
      final type = typeFor(roller.rollDice(2, 6));
      final item = itemFor(type, roller.rollDice(2, 6));
      final value = roller.rollDice(2, 6) * 100;
      final key = describe(item, value);
      final old = groups[key];
      groups[key] = (item, value, (old?.$3 ?? 0) + 1);
    }
    return groups.entries
        .map((e) {
          final (item, value, n) = e.value;
          if (n == 1) return e.key;
          final details = [
            '${formatPo(value.toDouble())} cada',
            if (heavy.contains(item)) 'carga +1 cada',
          ];
          return '$item, $n unidades (${details.join(', ')})';
        })
        .join(', ');
  }

  /// "1 Objeto de Valor" ou "2 Objetos de Valor".
  static String countLabel(int count) =>
      count == 1 ? '1 Objeto de Valor' : '$count Objetos de Valor';

  /// Ex.: "Livro Raro (500 PO)", "Escultura (900 PO, carga +1)".
  static String describe(String item, int valuePo) {
    final details = [
      formatPo(valuePo.toDouble()),
      if (heavy.contains(item)) 'carga +1',
    ];
    return '$item (${details.join(', ')})';
  }

  /// Coluna Tipo: 2-3 Obras de Arte, 4-5 Utensílios, 6-7 e 8-9 Mercadoria,
  /// 10-11 Louças, 12 Joias.
  static String typeFor(int roll) {
    switch (_row(roll)) {
      case 0:
        return 'Obras de Arte';
      case 1:
        return 'Utensílios';
      case 2:
      case 3:
        return 'Mercadoria';
      case 4:
        return 'Louças';
      default:
        return 'Joias';
    }
  }

  /// Objeto da coluna [type] para um resultado de 2d6.
  static String itemFor(String type, int roll) {
    final row = _row(roll);
    switch (type) {
      case 'Mercadoria':
        return _mercadoria[row];
      case 'Louças':
        return _loucas[row];
      case 'Utensílios':
        return _utensilios[row];
      case 'Obras de Arte':
        return _obrasDeArte[row];
      case 'Joias':
        return _joias[row];
    }
    throw ArgumentError('Tipo de objeto de valor desconhecido: $type');
  }

  /// 2-3 → 0, 4-5 → 1, 6-7 → 2, 8-9 → 3, 10-11 → 4, 12 → 5.
  static int _row(int roll) {
    if (roll < 2 || roll > 12) {
      throw ArgumentError('2d6 deve estar entre 2 e 12: $roll');
    }
    return roll == 12 ? 5 : (roll - 2) ~/ 2;
  }
}
