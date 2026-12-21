import '../../enums/table_enums.dart';
import '../../utils/dice_roller.dart';
import '../../utils/formula.dart';
import '../../utils/gem_resolver.dart';
import '../../utils/magic_item_resolver.dart';
import '../../utils/texto.dart';
import '../../utils/valuable_object_resolver.dart';
import 'solo_dragon_models.dart';
import 'solo_dragon_tables.dart';

export 'solo_dragon_models.dart';
export 'solo_dragon_party.dart';
export 'solo_dragon_tables.dart';

/// Regras do Solo Dragon (LB2, Apêndice V, p.157-167).
/// Páginas citadas são as impressas no livro.
class SoloDragonService {
  /// Os d6 do Solo Dragon.
  final DiceRoller _dados;
  final List<int>? _scripted;

  /// Dados das tabelas do LB1 usadas para detalhar o tesouro (gemas,
  /// objetos de valor, itens mágicos). Os mesmos de [_dados], a não ser
  /// que se passe outros.
  final DiceRoller _lb1;

  /// [dados] rola tudo; [lb1Dice], se vier, só as tabelas do LB1.
  SoloDragonService({DiceRoller? dados, DiceRoller? lb1Dice})
    : this._(dados ?? DiceRoller(), null, lb1Dice);

  /// Uma sequência só, reproduzível, para os d6 e para o LB1.
  SoloDragonService.withSeed(int seed, {DiceRoller? lb1Dice})
    : this._(DiceRoller.withSeed(seed), null, lb1Dice);

  /// Dados pré-definidos (1..6), consumidos em ordem por [rollD6]. Para testes.
  /// As tabelas do LB1 usam [lb1Dice] (ou uma semente fixa), sem consumir
  /// esta lista.
  SoloDragonService.scripted(List<int> d6Rolls, {DiceRoller? lb1Dice})
    : this._(DiceRoller.withSeed(0), List<int>.from(d6Rolls), lb1Dice);

  SoloDragonService._(DiceRoller dados, this._scripted, DiceRoller? lb1)
    : _dados = dados,
      _lb1 = lb1 ?? dados;

  int rollD6() {
    final s = _scripted;
    if (s != null) {
      if (s.isEmpty) throw StateError('Sem rolagens pré-definidas restantes');
      return s.removeAt(0);
    }
    return _dados.rollDice(1, 6);
  }

  int roll2d6() => rollD6() + rollD6();

  /// d6+d6 como dezena e unidade (11..66).
  int rollD6D6() => rollD6() * 10 + rollD6();

  /// Rola uma fórmula de d6 ou d3 ("3d6", "1d3", "1d6+1"). Todo dado sai
  /// de [rollD6]; o d3 é um d6 lido como 1-2, 3-4, 5-6.
  int rollDice(String dice) {
    final f = Formula.tentar(dice);
    if (f == null || !f.temDado || (f.lados != 6 && f.lados != 3)) {
      throw ArgumentError('Dado não suportado: $dice');
    }
    return f.totalCom(_somaDeD6(f));
  }

  int _somaDeD6(Formula f) {
    var total = 0;
    for (int i = 0; i < f.vezes; i++) {
      final d6 = rollD6();
      total += f.lados == 3 ? (d6 + 1) ~/ 2 : d6;
    }
    return total;
  }

  /// Resolve o primeiro dado escrito no texto de uma célula, como o "1d3
  /// caixões" do conteúdo 15. Devolve o texto com o número e a rolagem
  /// ('1d3: 2').
  (String, String?) resolveDiceInText(String text) {
    final achada = Formula.noTexto(text).where((a) {
      final lados = a.$2.lados;
      return lados == 6 || lados == 3;
    }).firstOrNull;
    if (achada == null) return (text, null);
    final (m, f) = achada;
    final dice = m[0]!.trim();
    final value = f.totalCom(_somaDeD6(f));
    final resolved = ajustarTexto(text.replaceRange(m.start, m.end, '$value'));
    return (resolved, '$dice: $value');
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
  ///
  /// Decisão do app: um trecho que já saiu na mesma coluna é rolado de
  /// novo. Com dois "um Rei" na coluna A, eliminar um deles deixaria o
  /// outro como resposta e o quadro se contradiria.
  List<RumorEntry> generateRumors() {
    final rumores = <RumorEntry>[];
    int semRepetir(String Function(RumorEntry) coluna) {
      var rolagem = rollD6D6();
      while (rumores.any(
        (r) => coluna(r) == coluna(SoloDragonTables.rumors[rolagem]!),
      )) {
        rolagem = rollD6D6();
      }
      return rolagem;
    }

    for (var i = 0; i < 3; i++) {
      final a = semRepetir((r) => r.createdBy);
      final b = semRepetir((r) => r.purpose);
      final c = semRepetir((r) => r.target);
      rumores.add(_rumor(a, b, c));
    }
    return rumores;
  }

  /// Um rumor = 3 rolagens d6+d6 independentes, uma para cada coluna
  /// (exemplo do livro: "46, 12 e 64", p.159).
  RumorEntry rollRumor() => _rumor(rollD6D6(), rollD6D6(), rollD6D6());

  RumorEntry _rumor(int a, int b, int c) {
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

  /// Coluna da A5.4 a usar para o próximo cômodo (LB2 p.162).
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
    String? contentDice;
    TreasureResult? treasure;
    var encounterFromTrapText = false;

    if (doorsColor.isColored) {
      contentRoll = rollD6D6();
      contentColor = contentColorFor(contentRoll);
      (content, contentDice) = resolveDiceInText(
        getEventTextForRoll(contentRoll, EventColumn.content),
      );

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
      contentDice: contentDice,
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

  /// Procurar porta secreta: 1 em 1d6 (LB1 p.74). Um elfo que procura tem
  /// 1-2 em 1d6 ([chanceIn6] = 2).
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
  /// Rola 2d6 na A5.6 e resolve o tesouro.
  TreasureResult rollTreasure() => resolveTreasure(roll2d6());

  /// O 2d6 dá o tipo (1ª coluna); depois rola-se só a(s) coluna(s) desse
  /// tipo (ver [TreasureRow]). Cada "X em 1d6" é um 1d6: com ≤ X, o tesouro
  /// está lá. PO e PP rolam a quantidade; gema, objeto de arte e item mágico
  /// são detalhados pelas tabelas do LB1 (Tabela 9.8 de gemas, Tabela 9.7
  /// de objetos de valor na coluna Obras de Arte, Tabela A1.1 de itens
  /// mágicos), um de cada, porque a A5.6 não dá quantidade.
  TreasureResult resolveTreasure(int roll) {
    final row = SoloDragonTables.treasures[roll]!;
    final checks = <TreasureCheck>[];

    for (final column in row.columnsForType) {
      final chance = row.chanceFor(column);
      if (chance == null) continue;
      final d6 = rollD6();
      final ok = d6 <= chance.chanceIn6;
      final amount = ok && chance.dice != null ? rollDice(chance.dice!) : null;
      checks.add(
        TreasureCheck(
          column: _treasureColumnNames[column]!,
          chanceIn6: chance.chanceIn6,
          roll: d6,
          success: ok,
          quantityDice: chance.dice,
          amount: amount,
          reward: ok ? _treasureReward(column, chance, amount) : '',
        ),
      );
    }

    return TreasureResult(roll: roll, type: row.type, checks: checks);
  }

  static const Map<TreasureColumn, String> _treasureColumnNames = {
    TreasureColumn.gold: 'Peças de Ouro',
    TreasureColumn.silver: 'Peças de Prata',
    TreasureColumn.gems: 'Gemas',
    TreasureColumn.art: 'Objetos de Arte',
    TreasureColumn.magic: 'Itens Mágicos',
  };

  String _treasureReward(
    TreasureColumn column,
    TreasureChance chance,
    int? amount,
  ) {
    if (chance.fixedReward != null) return chance.fixedReward!;
    switch (column) {
      case TreasureColumn.gold:
        return '$amount PO';
      case TreasureColumn.silver:
        return '$amount PP';
      case TreasureColumn.gems:
        final (:gem, :uncut, :damaged) = GemResolver.sortear(_lb1);
        final text = GemResolver.describe(gem, uncut: uncut, damaged: damaged);
        return 'Gema ${text[0].toLowerCase()}${text.substring(1)}';
      case TreasureColumn.art:
        final item = ValuableObjectResolver.itemFor(
          'Obras de Arte',
          _lb1.rollDice(2, 6),
        );
        return ValuableObjectResolver.describe(item, _lb1.rollDice(2, 6) * 100);
      case TreasureColumn.magic:
        return MagicItemResolver.resolveCategory(
          MagicItemCategory.any,
          dice: _lb1,
        );
    }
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
  // Encontro aleatório (LB1 p.72)
  // ==========================
  /// A cada 2 turnos, 1 em 1d6; com luz de tochas ou barulho, 1-2 em 1d6.
  bool rollRandomEncounterChance({required bool noisyLight}) {
    final r = rollD6();
    return noisyLight ? r <= 2 : r == 1;
  }
}

// ==========================
// Detalhes de armadilhas, das descrições do LB1 (p.148, "Coluna 11-12:
// Armadilhas"). Só as armadilhas da A5.5 que batem com uma delas.
// ==========================
String getTrapDetail(String trapText) {
  final lower = trapText.toLowerCase();

  String fmt(String title, List<String> lines) =>
      '$title\n- ${lines.join('\n- ')}';

  if (lower.contains('alarme') || lower.contains('sinet')) {
    return fmt('Alarme', [
      'Sinetas escondidas soam por toda a sala',
      'O alerta chega a 50 metros',
      'Ninguém nesse raio pode ser surpreendido pelo grupo',
    ]);
  }
  if (lower.contains('bloco') && lower.contains('cai')) {
    return fmt('Bloco que Cai', ['Causa 1d10 de dano a quem for atingido']);
  }
  // Só os dardos envenenados (resultado 34) usam a descrição do LB1;
  // "Dardo sai de fissura na parede" não menciona veneno.
  if (lower.contains('dardo') && lower.contains('venen')) {
    return fmt('Dardos Envenenados', [
      '1d6 dardos saem dos buracos nas paredes',
      'Cada um causa 1d4 de dano',
      'O efeito do veneno fica a seu critério',
    ]);
  }
  if (lower.contains('fosso') && lower.contains('estaca')) {
    return fmt('Fosso', ['Quem cai nas estacas sofre 2d6 de dano']);
  }
  if (lower.contains('fosso')) {
    return fmt('Fosso', [
      'Estacas no fundo causam 2d6 de dano a quem cai',
      'Com 1-2 em 1d6 não há estacas, e sim uma passagem para um nível '
          'abaixo',
    ]);
  }
  if (lower.contains('portal')) {
    return fmt('Portal Dimensional', [
      'Leva o grupo a uma sala aleatória da mesma masmorra',
      'O mapa feito até aqui deixa de ajudar',
    ]);
  }
  if (lower.contains('spray') ||
      lower.contains('ácido') ||
      lower.contains('acido')) {
    return fmt('Spray Ácido', [
      'Atinge todos até 6 metros da armadilha',
      'Causa 1d4 de dano ácido',
    ]);
  }
  if (lower.contains('teto') &&
      (lower.contains('retr') || lower.contains('desce'))) {
    return fmt('Teto Retrátil', [
      'O teto desce até esmagar todos na sala',
      'Só um Ladrão pode desarmar; sem isso, todos morrem em 1d8 turnos',
    ]);
  }
  return trapText;
}
