// tables/base_table.dart

import '../enums/table_enums.dart';

/// Classe base abstrata para todas as tabelas do sistema
///
/// Esta classe define o padrão para implementação de tabelas,
/// garantindo consistência e facilitando a manutenção.
abstract class BaseTable<T> {
  /// Nome da tabela (ex: "Tabela 9.1 - Geração de Masmorras")
  String get tableName;

  /// Descrição da tabela
  String get description;

  /// Número de colunas na tabela
  int get columnCount;

  /// Lista de dados para cada coluna
  List<List<T>> get columns;

  /// Obtém o resultado de uma coluna específica baseado no roll
  ///
  /// [columnIndex] - Índice da coluna (1-based)
  /// [roll] - Resultado do roll (2-12 para 2d6)
  ///
  /// Retorna o valor correspondente à coluna e roll
  T getColumnValue(int columnIndex, int roll) {
    if (columnIndex < 1 || columnIndex > columnCount) {
      throw ArgumentError('Índice da coluna deve estar entre 1 e $columnCount');
    }

    if (roll < 2 || roll > 12) {
      throw ArgumentError('Roll deve estar entre 2 e 12');
    }

    final column = columns[columnIndex - 1];
    return column[roll - 2];
  }

  /// Obtém todos os valores possíveis de uma coluna
  ///
  /// [columnIndex] - Índice da coluna (1-based)
  List<T> getColumnValues(int columnIndex) {
    if (columnIndex < 1 || columnIndex > columnCount) {
      throw ArgumentError('Índice da coluna deve estar entre 1 e $columnCount');
    }

    return columns[columnIndex - 1];
  }

  /// Obtém informações sobre a tabela
  String getTableInfo() {
    return '''
Tabela: $tableName
Descrição: $description
Colunas: $columnCount
Roll: 2d6 (2-12)
''';
  }
}

/// Interface para tabelas que possuem métodos específicos por coluna
abstract class TableWithColumnMethods<T> extends BaseTable<T> {
  /// Obtém o resultado da coluna 1 baseado no roll
  T getColumn1(int roll) => getColumnValue(1, roll);

  /// Obtém o resultado da coluna 2 baseado no roll
  T getColumn2(int roll) => getColumnValue(2, roll);

  /// Obtém o resultado da coluna 3 baseado no roll
  T getColumn3(int roll) => getColumnValue(3, roll);

  /// Obtém o resultado da coluna 4 baseado no roll
  T getColumn4(int roll) => getColumnValue(4, roll);

  /// Obtém o resultado da coluna 5 baseado no roll
  T getColumn5(int roll) => getColumnValue(5, roll);

  /// Obtém o resultado da coluna 6 baseado no roll
  T getColumn6(int roll) => getColumnValue(6, roll);

  /// Obtém o resultado da coluna 7 baseado no roll
  T getColumn7(int roll) => getColumnValue(7, roll);

  /// Obtém o resultado da coluna 8 baseado no roll
  T getColumn8(int roll) => getColumnValue(8, roll);

  /// Obtém o resultado da coluna 9 baseado no roll
  T getColumn9(int roll) => getColumnValue(9, roll);

  /// Obtém o resultado da coluna 10 baseado no roll
  T getColumn10(int roll) => getColumnValue(10, roll);

  /// Obtém o resultado da coluna 11 baseado no roll
  T getColumn11(int roll) => getColumnValue(11, roll);

  /// Obtém o resultado da coluna 12 baseado no roll
  T getColumn12(int roll) => getColumnValue(12, roll);

  /// Obtém o resultado da coluna 13 baseado no roll
  T getColumn13(int roll) => getColumnValue(13, roll);

  /// Obtém o resultado da coluna 14 baseado no roll
  T getColumn14(int roll) => getColumnValue(14, roll);

  /// Obtém o resultado da coluna 15 baseado no roll
  T getColumn15(int roll) => getColumnValue(15, roll);
}

/// Classe base para tabelas de monstros (tabelas A13 do Guia Ermos).
///
/// As linhas vão de [minRoll] a [maxRoll]. O índice da lista é
/// `roll - minRoll`.
abstract class MonsterTable<T> extends BaseTable<T> {
  /// Nível de dificuldade da tabela (define o dado padrão).
  DifficultyLevel get difficultyLevel;

  /// Tipo de terreno da tabela (para subtabelas sem terreno: o mais próximo).
  TerrainType get terrainType;

  /// Fonte no livro, por exemplo "Guia de Campanha: Ermos, p. 87".
  String get source;

  /// Número de lados do dado usado
  int get diceSides => difficultyLevel.diceSides;

  /// Range mínimo do dado
  int get minRoll => 1;

  /// Range máximo do dado
  int get maxRoll => diceSides;

  /// Notação do dado, por exemplo "1d12" ou "2d6".
  String get diceNotation => '1d$diceSides';

  @override
  T getColumnValue(int columnIndex, int roll) {
    if (columnIndex < 1 || columnIndex > columnCount) {
      throw ArgumentError('Índice da coluna deve estar entre 1 e $columnCount');
    }

    if (roll < minRoll || roll > maxRoll) {
      throw ArgumentError('Roll deve estar entre $minRoll e $maxRoll');
    }

    final column = columns[columnIndex - 1];
    return column[roll - minRoll];
  }

  @override
  String getTableInfo() {
    return '''
Tabela: $tableName
Descrição: $description
Fonte: $source
Terreno: ${terrainType.description}
Dificuldade: ${difficultyLevel.description} ($diceNotation)
Colunas: $columnCount
Roll: $diceNotation ($minRoll-$maxRoll)
''';
  }
}

/// Uma célula de tabela de encontros: um monstro (com a quantidade impressa
/// entre parênteses no livro) ou uma instrução "Jogue na Tabela ...".
///
/// Regra do Guia Ermos (p. 86, "Número de Encontro"): o número entre
/// parênteses é a quantidade de monstros; sem número, o encontro é solitário.
class EncounterEntry {
  /// Monstro da célula (nulo quando a célula manda rolar outra tabela).
  final MonsterType? monster;

  /// Subtabela a rolar (nulo quando a célula é um monstro).
  final TableReference? reference;

  /// Expressão da quantidade, como "2d4" ou "1d3". Nulo = sem número.
  final String? quantity;

  /// Cabeças da Hidra, como "5", "5+1d3" ou "8+1d4" (Tabela A13.5).
  final String? heads;

  const EncounterEntry(MonsterType this.monster, [this.quantity])
    : reference = null,
      heads = null;

  const EncounterEntry.roll(TableReference this.reference)
    : monster = null,
      quantity = null,
      heads = null;

  const EncounterEntry.hydra(String this.heads)
    : monster = MonsterType.hydra,
      reference = null,
      quantity = null;

  /// Indica se a célula manda rolar em outra tabela.
  bool get isReference => reference != null;

  /// Sem número ao lado do monstro = encontro solitário (Guia Ermos p. 86).
  bool get isSolitary => monster != null && quantity == null;

  /// Texto da célula como impresso no livro.
  String get label {
    if (reference != null) return reference!.description;
    if (heads != null) return '${monster!.description} ($heads cabeças)';
    if (quantity != null) return '${monster!.description} ($quantity)';
    return monster!.description;
  }

  @override
  bool operator ==(Object other) =>
      other is EncounterEntry &&
      other.monster == monster &&
      other.reference == reference &&
      other.quantity == quantity &&
      other.heads == heads;

  @override
  int get hashCode => Object.hash(monster, reference, quantity, heads);

  @override
  String toString() => label;
}

/// Tabela de encontros com três colunas por nível do grupo
/// (1º-2º, 3º-5º e 6º ou maior).
abstract class LeveledEncounterTable extends MonsterTable<EncounterEntry> {
  @override
  int get columnCount => 3;

  /// Obtém o resultado para iniciantes (1º a 2º Nível)
  EncounterEntry getBeginners(int roll) => getColumnValue(1, roll);

  /// Obtém o resultado para heroicos (3º a 5º Nível)
  EncounterEntry getHeroic(int roll) => getColumnValue(2, roll);

  /// Obtém o resultado para avançado (6º Nível ou Maior)
  EncounterEntry getAdvanced(int roll) => getColumnValue(3, roll);

  /// Obtém o resultado baseado no nível do grupo
  EncounterEntry getByPartyLevel(PartyLevel partyLevel, int roll) {
    switch (partyLevel) {
      case PartyLevel.beginners:
        return getBeginners(roll);
      case PartyLevel.heroic:
        return getHeroic(roll);
      case PartyLevel.advanced:
        return getAdvanced(roll);
    }
  }
}

/// Tabela de terreno (A13.1 a A13.8 e A13.9): 12 linhas, o dado depende da
/// dificuldade escolhida (1d6, 1d10 ou 1d12, Guia Ermos p. 86).
abstract class TerrainEncounterTable extends LeveledEncounterTable {
  @override
  DifficultyLevel get difficultyLevel => DifficultyLevel.challenging;
}
