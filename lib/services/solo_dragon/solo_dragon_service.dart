import 'dart:math';

import 'solo_dragon_models.dart';
import 'solo_dragon_tables.dart';

export 'solo_dragon_models.dart';
export 'solo_dragon_party.dart';
export 'solo_dragon_tables.dart';

/// Regras do Solo Dragon (LB2, Apêndice V, p.157-167).
/// Páginas citadas são as impressas no livro.
class SoloDragonService {
  final Random _random;
  final List<int>? _scripted;

  SoloDragonService() : _random = Random(), _scripted = null;
  SoloDragonService.withSeed(int seed)
    : _random = Random(seed),
      _scripted = null;

  /// Dados pré-definidos (1..6), consumidos em ordem por [rollD6]. Para testes.
  SoloDragonService.scripted(List<int> d6Rolls)
    : _random = Random(0),
      _scripted = List<int>.from(d6Rolls);

  int rollD6() {
    final s = _scripted;
    if (s != null) {
      if (s.isEmpty) throw StateError('Sem rolagens pré-definidas restantes');
      return s.removeAt(0);
    }
    return _random.nextInt(6) + 1;
  }

  int roll2d6() => rollD6() + rollD6();

  /// d6+d6 como dezena e unidade (11..66).
  int rollD6D6() => rollD6() * 10 + rollD6();

  int rollDice(String dice) {
    final m = RegExp(r'^(\d+)d6$').firstMatch(dice);
    if (m == null) throw ArgumentError('Dado não suportado: $dice');
    var total = 0;
    for (int i = 0; i < int.parse(m.group(1)!); i++) {
      total += rollD6();
    }
    return total;
  }

  /// Todos os resultados de d6+d6 (11..66) em ordem crescente.
  List<int> allEventRolls() => [
    for (int t = 1; t <= 6; t++)
      for (int u = 1; u <= 6; u++) t * 10 + u,
  ];

  String getEventTextForRoll(int roll, EventColumn column) =>
      SoloDragonTables.events[roll]?.textFor(column) ?? '';

  // ==========================
  // A5.1 Oráculo (p.158)
  // ==========================
  static String oracleAnswerFor(int roll) {
    final answer = SoloDragonTables.oracle[roll];
    if (answer == null) {
      throw ArgumentError('Oracle roll must be between 1 and 6');
    }
    return answer;
  }

  OracleResult rollOracle() {
    final roll = rollD6();
    return OracleResult(roll, oracleAnswerFor(roll));
  }

  // ==========================
  // A5.2 Rumores (p.159-160)
  // ==========================
  List<RumorEntry> generateRumors() => List.generate(3, (_) => rollRumor());

  /// Um rumor = 3 rolagens d6+d6 independentes, uma para cada coluna
  /// (exemplo do livro: "46, 12 e 64", p.159).
  RumorEntry rollRumor() {
    final a = rollD6D6();
    final b = rollD6D6();
    final c = rollD6D6();
    return RumorEntry(
      createdBy: SoloDragonTables.rumors[a]!.createdBy,
      purpose: SoloDragonTables.rumors[b]!.purpose,
      target: SoloDragonTables.rumors[c]!.target,
      rollA: a,
      rollB: b,
      rollC: c,
    );
  }

  /// 1d6 → coluna: 1-2 A, 3-4 B, 5-6 C (p.161 e p.166).
  static ColumnId columnForD6(int roll) => roll <= 2
      ? ColumnId.a
      : roll <= 4
      ? ColumnId.b
      : ColumnId.c;

  /// 1d6 → linha (0-based): 1-2 → 1ª, 3-4 → 2ª, 5-6 → 3ª (p.161 e p.166).
  static int rowForD6(int roll) => roll <= 2
      ? 0
      : roll <= 4
      ? 1
      : 2;

  // ==========================
  // A5.3 Tipos & Entrada (p.161)
  // ==========================
  DungeonSetup generateDungeonSetupWithRumors() {
    final board = RumorBoard.fromRumors(generateRumors());
    final typeRoll = roll2d6();
    final setup = SoloDragonTables.dungeonTypeEntrance[typeRoll]!;

    int? eliminationRoll;
    int? eliminatedRow;
    // Com 2 ou 12, joga-se 1d6 e elimina-se uma linha de rumores.
    if (typeRoll == 2 || typeRoll == 12) {
      eliminationRoll = rollD6();
      eliminatedRow = rowForD6(eliminationRoll);
      board.eliminateRow(eliminatedRow);
    }

    return DungeonSetup(
      type: setup.type,
      entrance: setup.entrance,
      rumorBoard: board,
      typeRoll: typeRoll,
      entranceEliminationRoll: eliminationRoll,
      entranceEliminatedRow: eliminatedRow,
    );
  }

  // ==========================
  // A5.4 Cômodos (p.162)
  // ==========================
  static bool isChamber(String roomType) =>
      roomType.toLowerCase().contains('câmara');

  /// Coluna da A5.4 a usar para o próximo cômodo.
  static RoomContext nextRoomContext(SoloRoom? lastRoom) {
    if (lastRoom == null) return RoomContext.enteringDungeon;
    final t = lastRoom.type.toLowerCase();
    if (t.contains('câmara')) return RoomContext.leavingChamber;
    if (t.contains('corredor')) return RoomContext.leavingCorridor;
    if (t.contains('escada')) return RoomContext.leavingStairs;
    return RoomContext.leavingChamber;
  }

  String roomTypeFor(RoomContext context, int roll) =>
      SoloDragonTables.roomTypes[context]![roll]!;

  // ==========================
  // A5.5 Eventos (p.163-165)
  // ==========================
  static CellColor doorsColorFor(int roll) =>
      SoloDragonTables.grayDoors.contains(roll)
      ? CellColor.gray
      : CellColor.white;

  static CellColor contentColorFor(int roll) {
    if (SoloDragonTables.grayContent.contains(roll)) return CellColor.gray;
    if (SoloDragonTables.yellowContent.contains(roll)) return CellColor.yellow;
    if (SoloDragonTables.blueContent.contains(roll)) return CellColor.blue;
    return CellColor.white;
  }

  static CellColor trapColorFor(int roll) =>
      SoloDragonTables.grayTraps.contains(roll)
      ? CellColor.gray
      : CellColor.white;

  /// Gera um cômodo: tipo (A5.4) e eventos (A5.5) com encadeamento por cor
  /// (p.165). Célula colorida → rola a coluna seguinte. Amarelo → tesouro
  /// (A5.6). Azul → pode haver porta secreta. Armadilha "Encontro! Jogue na
  /// coluna ao lado!" → rola na coluna Encontros.
  SoloRoom generateRoom(RoomContext context) {
    final roomTypeRoll = roll2d6();
    final roomType = roomTypeFor(context, roomTypeRoll);

    final doorsRoll = rollD6D6();
    final doorsColor = doorsColorFor(doorsRoll);

    int? contentRoll, trapRoll, encounterRoll;
    CellColor? contentColor, trapColor;
    String content = '', trap = '', encounter = '';
    TreasureResult? treasure;
    var encounterFromTrapText = false;

    if (doorsColor.isColored) {
      contentRoll = rollD6D6();
      contentColor = contentColorFor(contentRoll);
      content = getEventTextForRoll(contentRoll, EventColumn.content);

      if (contentColor == CellColor.yellow) treasure = rollTreasure();

      if (contentColor.isColored) {
        trapRoll = rollD6D6();
        trapColor = trapColorFor(trapRoll);
        trap = getEventTextForRoll(trapRoll, EventColumn.trap);
        encounterFromTrapText = trap == SoloDragonTables.encounterTrapText;

        if (trapColor.isColored || encounterFromTrapText) {
          encounterRoll = rollD6D6();
          encounter = getEventTextForRoll(encounterRoll, EventColumn.encounter);
        }
      }
    }

    return SoloRoom(
      type: roomType,
      doors: getEventTextForRoll(doorsRoll, EventColumn.doors),
      content: content,
      trap: trap,
      encounter: encounter,
      treasure: treasure?.summary ?? '',
      treasureResult: treasure,
      roomTypeRoll: roomTypeRoll,
      doorsRoll: doorsRoll,
      contentRoll: contentRoll,
      trapRoll: trapRoll,
      encounterRoll: encounterRoll,
      treasureRoll: treasure?.roll,
      doorsColor: doorsColor,
      contentColor: contentColor,
      trapColor: trapColor,
      contentTriggeredFromDoors: contentRoll != null,
      trapTriggeredFromContent: trapRoll != null,
      encounterTriggeredFromTrap: encounterRoll != null,
      treasureTriggeredFromContent: treasure != null,
      encounterFromTrapText: encounterFromTrapText,
      secretDoorPossible: contentColor == CellColor.blue,
    );
  }

  /// Procurar porta secreta: 1 em 1d6 (LB1 p.73). Use [chanceIn6] maior para
  /// bônus de raça/classe.
  SecretDoorSearchResult searchSecretDoor({int chanceIn6 = 1}) {
    final roll = rollD6();
    return SecretDoorSearchResult(
      roll: roll,
      chanceIn6: chanceIn6,
      found: roll <= chanceIn6,
    );
  }

  /// Faz a busca na sala e devolve a sala atualizada. Só vale para salas com
  /// conteúdo em célula azul; nas demais devolve a sala sem mudança.
  SoloRoom searchSecretDoorInRoom(SoloRoom room, {int chanceIn6 = 1}) {
    if (!room.secretDoorPossible || room.secretDoorSearch != null) return room;
    return room.copyWith(
      secretDoorSearch: searchSecretDoor(chanceIn6: chanceIn6),
    );
  }

  // ==========================
  // A5.6 Tesouros (p.165)
  // ==========================
  /// Rola 2d6 na A5.6 e resolve cada coluna "X em 1d6 para ...": rola 1d6 e,
  /// se sair ≤ X, ganha o item (PO/PP com a quantidade rolada).
  TreasureResult rollTreasure() => resolveTreasure(roll2d6());

  TreasureResult resolveTreasure(int roll) {
    final row = SoloDragonTables.treasures[roll]!;
    final checks = <TreasureCheck>[];

    void check(
      String column,
      TreasureChance? chance,
      String Function(int?) reward,
    ) {
      if (chance == null) return;
      final d6 = rollD6();
      final ok = d6 <= chance.chanceIn6;
      final amount = ok && chance.dice != null ? rollDice(chance.dice!) : null;
      checks.add(
        TreasureCheck(
          column: column,
          chanceIn6: chance.chanceIn6,
          roll: d6,
          success: ok,
          quantityDice: chance.dice,
          amount: amount,
          reward: chance.fixedReward ?? reward(amount),
        ),
      );
    }

    check('Peças de Ouro', row.gold, (n) => 'PO: ${n ?? 0}');
    check('Peças de Prata', row.silver, (n) => 'PP: ${n ?? 0}');
    check('Gemas', row.gems, (_) => 'Gemas');
    check('Objetos de Arte', row.art, (_) => 'Objetos de arte');
    check('Itens Mágicos', row.magic, (_) => 'Item mágico');

    return TreasureResult(roll: roll, type: row.type, checks: checks);
  }

  // ==========================
  // Investigação (p.166-167)
  // ==========================
  /// Chance de 1-2 em 1d6.
  bool rollInvestigationFound() => rollD6() <= 2;

  /// Teste de Investigação: 1-2 em 1d6 acha uma pista; então 1d6 para a
  /// coluna e 1d6 para a linha, e o trecho é eliminado com migração.
  InvestigationResult investigate(RumorBoard board) {
    final testRoll = rollD6();
    if (testRoll > 2) {
      return InvestigationResult(
        found: false,
        testRoll: testRoll,
        description: 'Nada encontrado',
      );
    }
    final columnRoll = rollD6();
    final rowRoll = rollD6();
    final target = RumorCell(columnForD6(columnRoll), rowForD6(rowRoll));
    final eliminated = board.eliminate(target.column, target.row);
    final text = eliminated == null ? null : board.textAt(eliminated);
    return InvestigationResult(
      found: true,
      testRoll: testRoll,
      columnRoll: columnRoll,
      rowRoll: rowRoll,
      target: target,
      eliminated: eliminated,
      eliminatedText: text,
      description: eliminated == null
          ? 'Pista encontrada, mas não há trecho a eliminar'
          : 'Pista: ${eliminated.label} eliminado ($text)',
    );
  }

  /// Investiga um cômodo. Só Câmaras (de qualquer tipo) são investigadas, e
  /// uma vez só; nos demais casos devolve null.
  SoloRoom? investigateRoom(SoloRoom room, RumorBoard board) {
    if (!room.isChamber || room.investigation != null) return null;
    return room.withInvestigation(investigate(board));
  }

  // ==========================
  // A5.7 Câmara Final (p.166-167)
  // ==========================
  FinalChamberResult getFinalChamberForRolls(int aRoll, int subRoll) {
    final (aText, sub) = SoloDragonTables.finalA[aRoll]!;
    final subMap = switch (sub) {
      'B' => SoloDragonTables.finalB,
      'C' => SoloDragonTables.finalC,
      _ => SoloDragonTables.finalD,
    };
    return FinalChamberResult(
      aRoll: aRoll,
      aText: aText,
      subTable: sub,
      subRoll: subRoll,
      subText: subMap[subRoll] ?? '',
    );
  }

  /// 1d6 na Subtabela A e 1d6 na subtabela indicada.
  FinalChamberResult rollFinalChamber() {
    final aRoll = rollD6();
    final subRoll = rollD6();
    return getFinalChamberForRolls(aRoll, subRoll);
  }

  // ==========================
  // Opcional (fora do LB2; fonte: "Suplemento Solo Dragon Dungeon",
  // não verificada). Só o encontro 1 em 1d6 a cada 2 turnos vem do LB1 p.71.
  // ==========================
  OptionalEncounterResult rollOptionalEncounter1d20() {
    final r = _random.nextInt(20) + 1;
    var leader = false;
    var base = r;
    if (r == 19 || r == 20) {
      leader = true;
      base = _random.nextInt(18) + 1;
    }
    final name = _optionalEncounter1d20[base] ?? 'Criatura';
    return OptionalEncounterResult(roll: r, name: name, isLeader: leader);
  }

  String rollTravelEventD6() => _travelEvents[rollD6()] ?? '';
  String rollCityEventD6() => _cityEvents[rollD6()] ?? '';

  bool shouldCheckRandomEncounter(int turnCount) => turnCount % 2 == 0;
  bool rollRandomEncounterChance({required bool noisyLight}) {
    final r = rollD6();
    return noisyLight ? r <= 2 : r == 1;
  }
}

// ==========================
// Detalhes de armadilhas: descrições do LB1 (Tabela 9.2, colunas 11-12).
// ==========================
String getTrapDetail(String trapText) {
  final lower = trapText.toLowerCase();

  String fmt(String title, List<String> lines) =>
      '$title\n- ${lines.join('\n- ')}';

  if (lower.contains('alarme') || lower.contains('sinet')) {
    return fmt('Alarme', [
      'Sinetas ocultas por toda a sala soam ao serem ativadas',
      'Alcance do alerta: ~50 m',
      'Efeito: ninguém nessa área pode ser surpreendido',
    ]);
  }
  if (lower.contains('bloco') && lower.contains('cai')) {
    return fmt('Bloco que Cai', [
      'Dano: 1d10 em alvos atingidos',
      'Origem: teto',
    ]);
  }
  // Só os dardos envenenados (resultado 34) usam a descrição do LB1;
  // "Dardo sai de fissura na parede" não menciona veneno.
  if (lower.contains('dardo') && lower.contains('venen')) {
    return fmt('Dardos Envenenados', [
      'Quantidade: 1d6 dardos por disparo',
      'Dano: 1d4 por dardo',
      'Efeito do veneno definido por você',
    ]);
  }
  if (lower.contains('desmoronament')) {
    return fmt('Desmoronamento', [
      'Efeito: interrompe o caminho atual',
      'Remoção: 3d6+10 turnos para liberar a passagem',
      'Alternativa: retornar e tentar outra rota',
    ]);
  }
  if (lower.contains('fosso')) {
    return fmt('Fosso', [
      'Dano: 2d6 ao cair sobre estacas',
      'Variante: 1-2 em 1d6 não há estacas; há passagem para nível inferior',
    ]);
  }
  if (lower.contains('guilhotina')) {
    return fmt('Guilhotina Oculta', [
      'Dano: 1d8',
      'Gatilho: fio/placa de pressão',
    ]);
  }
  if ((lower.contains('poço') || lower.contains('poco')) &&
      (lower.contains('água') || lower.contains('agua'))) {
    return fmt('Poço de Água', [
      'Efeito: fonte no centro da sala',
      'Pode ser inofensiva, profana, benta ou envenenada',
    ]);
  }
  if (lower.contains('porta secreta')) {
    return fmt('Porta Secreta', [
      'Só revele se os personagens a descobrirem',
      'Caso contrário, trate a sala como vazia',
    ]);
  }
  if (lower.contains('portal')) {
    return fmt('Portal Dimensional', [
      'Efeito: teleporta a salas aleatórias da mesma masmorra',
      'Impacto: dificulta mapeamento',
    ]);
  }
  if (lower.contains('spray') ||
      lower.contains('ácido') ||
      lower.contains('acido')) {
    return fmt('Spray Ácido', [
      'Alcance: até 6 m da armadilha',
      'Dano: 1d4 ácido',
    ]);
  }
  if (lower.contains('teto') &&
      (lower.contains('retr') || lower.contains('desce'))) {
    return fmt('Teto Retrátil', [
      'Efeito: teto desce até esmagar todos na sala',
      'Contramedida: Desarmar Armadilhas por um Ladrão em até 1d8 turnos',
    ]);
  }
  return trapText;
}

const Map<int, String> _optionalEncounter1d20 = {
  1: 'BUGBEAR',
  2: 'CUBO GELATINOSO',
  3: 'DRAGÃO VERMELHO',
  4: 'ESQUELETO',
  5: 'FUNGO PIGMEU',
  6: 'GHOUL',
  7: 'GIGANTE DA COLINA',
  8: 'GOBLINS',
  9: 'HOBGOBLIN',
  10: 'HOMEM LAGARTO',
  11: 'KOBOLDS',
  12: 'OGRO',
  13: 'ORC',
  14: 'RATO GIGANTE',
  15: 'SOMBRA',
  16: 'TROLL',
  17: 'URSO-CORUJA',
  18: 'ZUMBIS',
};

const Map<int, String> _travelEvents = {
  1: 'Encontro (role na Tabela 6).',
  2: 'Obstáculo no Caminho: +1 dia de viagem; consuma 1 ração.',
  3: 'Tempestade ou Clima Hostil: -1 PV.',
  4: 'Pegadas frescas: teste de Sabedoria para evitar surpresa na próxima batalha.',
  5: 'Viagem tranquila.',
  6: 'Encontram abrigo seguro: Cura 1d4 PV.',
};

const Map<int, String> _cityEvents = {
  1: 'Nova caravana: 10% de desconto na compra de itens.',
  2: 'Aumento de impostos: preços sobem 25% nesta estadia.',
  3: 'Festa/feira: chance de NPC amigável que oferece ajuda.',
  4: 'Bando de ladrões: 1d6 em 1-2 perde 1d6x10 PO; 3-6 nada acontece.',
  5: 'Recompensa por criatura específica: se surgir na próxima masmorra, vale o dobro do tesouro.',
  6: 'Pequena epidemia: cura custa o dobro.',
};
