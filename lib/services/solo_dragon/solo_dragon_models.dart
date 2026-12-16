// Modelos do Solo Dragon (LB2, Apêndice V, p.157-167).

/// Colunas do quadro de rumores: A = criada por..., B = para..., C = um(a)...
enum ColumnId { a, b, c }

extension ColumnIdLabel on ColumnId {
  String get label => const ['A', 'B', 'C'][index];

  String get title =>
      const ['a masmorra foi criada por...', 'para...', 'um(a)...'][index];
}

/// Uma linha do quadro de rumores. Cada coluna vem de uma rolagem d6+d6
/// própria na tabela A5.2 (LB2 p.159), guardada em [rollA], [rollB], [rollC].
class RumorEntry {
  final String createdBy;
  final String purpose;
  final String target;
  final int? rollA;
  final int? rollB;
  final int? rollC;

  const RumorEntry({
    required this.createdBy,
    required this.purpose,
    required this.target,
    this.rollA,
    this.rollB,
    this.rollC,
  });

  String textFor(ColumnId column) => switch (column) {
    ColumnId.a => createdBy,
    ColumnId.b => purpose,
    ColumnId.c => target,
  };

  @override
  String toString() => '$createdBy | $purpose | $target';
}

/// Um trecho do quadro de rumores (ex.: A1, C3). [row] é 0-based.
class RumorCell {
  final ColumnId column;
  final int row;
  const RumorCell(this.column, this.row);

  String get label => '${column.label}${row + 1}';

  @override
  bool operator ==(Object other) =>
      other is RumorCell && other.column == column && other.row == row;

  @override
  int get hashCode => Object.hash(column, row);

  @override
  String toString() => label;
}

/// Quadro de rumores 3x3 (LB2 p.159-167).
class RumorBoard {
  final List<RumorEntry> rumors; // exatamente 3 rumores
  final List<bool> eliminatedA;
  final List<bool> eliminatedB;
  final List<bool> eliminatedC;

  /// Ordem de migração (LB2 p.166): A1>A2>A3>B1>B2>B3>C1>C2>C3>A1>...
  static const List<RumorCell> migrationOrder = [
    RumorCell(ColumnId.a, 0),
    RumorCell(ColumnId.a, 1),
    RumorCell(ColumnId.a, 2),
    RumorCell(ColumnId.b, 0),
    RumorCell(ColumnId.b, 1),
    RumorCell(ColumnId.b, 2),
    RumorCell(ColumnId.c, 0),
    RumorCell(ColumnId.c, 1),
    RumorCell(ColumnId.c, 2),
  ];

  RumorBoard._(
    this.rumors,
    this.eliminatedA,
    this.eliminatedB,
    this.eliminatedC,
  );

  factory RumorBoard.fromRumors(List<RumorEntry> rumors) {
    assert(rumors.length == 3);
    return RumorBoard._(
      List<RumorEntry>.from(rumors),
      List<bool>.filled(3, false),
      List<bool>.filled(3, false),
      List<bool>.filled(3, false),
    );
  }

  List<bool> _col(ColumnId column) => switch (column) {
    ColumnId.a => eliminatedA,
    ColumnId.b => eliminatedB,
    ColumnId.c => eliminatedC,
  };

  /// Elimina a linha inteira (A5.3, resultado 2 ou 12, LB2 p.161).
  /// Não migra; trechos que já são descoberta não são eliminados.
  List<RumorCell> eliminateRow(int rowIndex) {
    final removed = <RumorCell>[];
    for (final column in ColumnId.values) {
      if (!isEliminated(column, rowIndex) && remainingCount(column) > 1) {
        _col(column)[rowIndex] = true;
        removed.add(RumorCell(column, rowIndex));
      }
    }
    return removed;
  }

  /// Elimina o trecho sorteado num Teste de Investigação (LB2 p.166-167).
  /// Se ele já foi descartado ou é uma descoberta, migra para o próximo
  /// trecho disponível na ordem A1>A2>...>C3>A1. Retorna o trecho
  /// efetivamente eliminado, ou null se não houver nenhum disponível.
  RumorCell? eliminate(ColumnId column, int rowIndex) {
    final start = migrationOrder.indexOf(RumorCell(column, rowIndex));
    for (int i = 0; i < migrationOrder.length; i++) {
      final cell = migrationOrder[(start + i) % migrationOrder.length];
      if (isAvailable(cell)) {
        _col(cell.column)[cell.row] = true;
        return cell;
      }
    }
    return null;
  }

  /// Um trecho está disponível se não foi eliminado e não é descoberta.
  bool isAvailable(RumorCell cell) =>
      !isEliminated(cell.column, cell.row) && remainingCount(cell.column) > 1;

  bool isEliminated(ColumnId column, int row) => _col(column)[row];

  int remainingCount(ColumnId column) => _col(column).where((e) => !e).length;

  /// Descoberta: único trecho restante na coluna (LB2 p.167).
  bool hasDiscovery(ColumnId column) => remainingCount(column) == 1;
  bool get hasDiscoveryA => hasDiscovery(ColumnId.a);
  bool get hasDiscoveryB => hasDiscovery(ColumnId.b);
  bool get hasDiscoveryC => hasDiscovery(ColumnId.c);

  /// Desvendando: um único trecho em cada uma das 3 colunas (LB2 p.167).
  bool get isFinalMysteryRevealed =>
      hasDiscoveryA && hasDiscoveryB && hasDiscoveryC;

  String? remaining(ColumnId column) {
    for (int i = 0; i < 3; i++) {
      if (!isEliminated(column, i)) return rumors[i].textFor(column);
    }
    return null;
  }

  String? get remainingA => remaining(ColumnId.a);
  String? get remainingB => remaining(ColumnId.b);
  String? get remainingC => remaining(ColumnId.c);

  String textAt(RumorCell cell) => rumors[cell.row].textFor(cell.column);

  RumorEntry getRumorAt(int rowIndex) => rumors[rowIndex];
}

/// Cor de fundo das células da tabela A5.5 (LB2 p.163-165).
enum CellColor { white, gray, yellow, blue }

extension CellColorX on CellColor {
  bool get isColored => this != CellColor.white;
}

enum RoomContext {
  enteringDungeon,
  leavingChamber,
  leavingCorridor,
  leavingStairs,
}

/// Colunas da tabela de eventos A5.5
enum EventColumn { doors, content, trap, encounter }

class RoomEvents {
  final String doors;
  final String content;
  final String trap;
  final String encounter;

  const RoomEvents({
    required this.doors,
    required this.content,
    required this.trap,
    required this.encounter,
  });

  String textFor(EventColumn column) => switch (column) {
    EventColumn.doors => doors,
    EventColumn.content => content,
    EventColumn.trap => trap,
    EventColumn.encounter => encounter,
  };
}

class DungeonTypeEntrance {
  final String type;
  final String entrance;
  const DungeonTypeEntrance(this.type, this.entrance);
}

class DungeonSetup {
  final String type;
  final String entrance;
  final int typeRoll;
  final RumorBoard rumorBoard;

  /// Com 2 ou 12 na A5.3, rolagem 1d6 que escolheu a linha eliminada.
  final int? entranceEliminationRoll;

  /// Linha (0-based) eliminada na entrada, se houver.
  final int? entranceEliminatedRow;

  const DungeonSetup({
    required this.type,
    required this.entrance,
    required this.typeRoll,
    required this.rumorBoard,
    this.entranceEliminationRoll,
    this.entranceEliminatedRow,
  });
}

class OracleResult {
  final int roll;
  final String answer;
  const OracleResult(this.roll, this.answer);
}

/// Resultado de um Teste de Investigação (LB2 p.166).
class InvestigationResult {
  final bool found;
  final String? description;

  /// 1d6 do teste (pista com 1-2).
  final int? testRoll;

  /// 1d6 da coluna (1-2 A, 3-4 B, 5-6 C) e 1d6 da linha (1-2, 3-4, 5-6).
  final int? columnRoll;
  final int? rowRoll;

  /// Trecho sorteado pelos dados.
  final RumorCell? target;

  /// Trecho efetivamente eliminado (após migração), se houve.
  final RumorCell? eliminated;

  /// Texto do trecho eliminado (a pista).
  final String? eliminatedText;

  const InvestigationResult({
    required this.found,
    this.description,
    this.testRoll,
    this.columnRoll,
    this.rowRoll,
    this.target,
    this.eliminated,
    this.eliminatedText,
  });

  /// O trecho sorteado já estava descartado ou era descoberta.
  bool get migrated =>
      target != null && eliminated != null && target != eliminated;
}

/// Teste para encontrar porta secreta: 1 em 1d6 (LB1 p.73),
/// pedido pelas células azuis da A5.5 (LB2 p.165).
class SecretDoorSearchResult {
  final int roll;
  final int chanceIn6;
  final bool found;
  const SecretDoorSearchResult({
    required this.roll,
    required this.chanceIn6,
    required this.found,
  });
}

/// Uma coluna da A5.6 checada: "X em 1d6 para ...".
class TreasureCheck {
  final String column; // 'Peças de Ouro', 'Gemas', ...
  final int chanceIn6;
  final int roll; // 1d6 da chance
  final bool success;
  final String? quantityDice; // ex.: '3d6' (PO/PP)
  final int? amount; // quantidade rolada (PO/PP)
  final String reward; // texto legível, ex.: 'PO: 4', '1 poção', 'Gemas'

  const TreasureCheck({
    required this.column,
    required this.chanceIn6,
    required this.roll,
    required this.success,
    required this.reward,
    this.quantityDice,
    this.amount,
  });
}

/// Resultado da tabela A5.6 Tesouros em Cômodos (LB2 p.165).
class TreasureResult {
  final int roll; // 2d6
  final String type; // coluna "Tipos de Tesouro"
  final List<TreasureCheck> checks;

  const TreasureResult({
    required this.roll,
    required this.type,
    required this.checks,
  });

  List<TreasureCheck> get found => checks.where((c) => c.success).toList();

  int get gold => _amount('Peças de Ouro');
  int get silver => _amount('Peças de Prata');

  int _amount(String column) => checks
      .where((c) => c.success && c.column == column)
      .fold(0, (sum, c) => sum + (c.amount ?? 0));

  bool get isEmpty => found.isEmpty;

  /// Ex.: "PO: 4, PP: 11, Gemas" ou "Nada encontrado".
  String get summary =>
      isEmpty ? 'Nada encontrado' : found.map((c) => c.reward).join(', ');
}

class SoloRoom {
  final String type;
  final String doors;
  final String content;
  final String trap;
  final String encounter;

  /// Resumo legível do tesouro (vazio se não houve rolagem na A5.6).
  final String treasure;
  final TreasureResult? treasureResult;

  // Rolagens
  final int roomTypeRoll; // 2..12
  final int doorsRoll; // 11..66
  final int? contentRoll;
  final int? trapRoll;
  final int? encounterRoll;
  final int? treasureRoll; // 2..12 (A5.6)

  // Cores das células sorteadas (A5.5)
  final CellColor doorsColor;
  final CellColor? contentColor;
  final CellColor? trapColor;

  // Sinalizadores
  final bool contentTriggeredFromDoors;
  final bool trapTriggeredFromContent;
  final bool encounterTriggeredFromTrap;
  final bool treasureTriggeredFromContent;

  /// A armadilha sorteada foi "Encontro! Jogue na coluna ao lado!".
  final bool encounterFromTrapText;

  /// Conteúdo em célula azul: pode haver porta secreta (LB2 p.165).
  final bool secretDoorPossible;

  final InvestigationResult? investigation;
  final SecretDoorSearchResult? secretDoorSearch;

  const SoloRoom({
    required this.type,
    required this.doors,
    required this.content,
    required this.trap,
    required this.encounter,
    required this.treasure,
    required this.roomTypeRoll,
    required this.doorsRoll,
    this.treasureResult,
    this.contentRoll,
    this.trapRoll,
    this.encounterRoll,
    this.treasureRoll,
    this.doorsColor = CellColor.white,
    this.contentColor,
    this.trapColor,
    required this.contentTriggeredFromDoors,
    required this.trapTriggeredFromContent,
    required this.encounterTriggeredFromTrap,
    required this.treasureTriggeredFromContent,
    this.encounterFromTrapText = false,
    this.secretDoorPossible = false,
    this.investigation,
    this.secretDoorSearch,
  });

  /// Qualquer tipo de Câmara (padrão, estreita, grande) exige Teste de
  /// Investigação (LB2 p.166).
  bool get isChamber => type.toLowerCase().contains('câmara');

  bool get hasEncounter => encounterTriggeredFromTrap && encounter.isNotEmpty;

  SoloRoom copyWith({
    InvestigationResult? investigation,
    SecretDoorSearchResult? secretDoorSearch,
  }) {
    return SoloRoom(
      type: type,
      doors: doors,
      content: content,
      trap: trap,
      encounter: encounter,
      treasure: treasure,
      treasureResult: treasureResult,
      roomTypeRoll: roomTypeRoll,
      doorsRoll: doorsRoll,
      contentRoll: contentRoll,
      trapRoll: trapRoll,
      encounterRoll: encounterRoll,
      treasureRoll: treasureRoll,
      doorsColor: doorsColor,
      contentColor: contentColor,
      trapColor: trapColor,
      contentTriggeredFromDoors: contentTriggeredFromDoors,
      trapTriggeredFromContent: trapTriggeredFromContent,
      encounterTriggeredFromTrap: encounterTriggeredFromTrap,
      treasureTriggeredFromContent: treasureTriggeredFromContent,
      encounterFromTrapText: encounterFromTrapText,
      secretDoorPossible: secretDoorPossible,
      investigation: investigation ?? this.investigation,
      secretDoorSearch: secretDoorSearch ?? this.secretDoorSearch,
    );
  }

  SoloRoom withInvestigation(InvestigationResult investigation) =>
      copyWith(investigation: investigation);
}

/// Câmara Final (A5.7)
class FinalChamberResult {
  final int aRoll;
  final String aText;
  final String subTable; // 'B' | 'C' | 'D'
  final int subRoll;
  final String subText;

  const FinalChamberResult({
    required this.aRoll,
    required this.aText,
    required this.subTable,
    required this.subRoll,
    required this.subText,
  });
}

/// Opcional: encontro 1d20 (fonte fora do LB2; ver auditoria).
class OptionalEncounterResult {
  final int roll;
  final String name;
  final bool isLeader;
  const OptionalEncounterResult({
    required this.roll,
    required this.name,
    required this.isLeader,
  });
}
