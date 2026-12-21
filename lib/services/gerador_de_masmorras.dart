import '../models/dungeon.dart';
import '../models/room.dart';
import '../models/dto/dungeon_generation_dto.dart';
import '../mappers/dungeon_mapper.dart';
import '../enums/table_enums.dart';
import 'dungeon_data_service.dart';
import 'room_generation_service.dart';
import 'room_size_calculator.dart';
import '../utils/dice_roller.dart';

/// Gerador de masmorras: junta os dados da masmorra, as salas e o tamanho
/// de cada sala, cada parte num serviço próprio.
class GeradorDeMasmorras {
  final DungeonDataService _dungeonDataService;
  final RoomGenerationService _roomGenerationService;
  final RoomSizeCalculator _roomSizeCalculator;
  final DiceRoller _dice;

  /// [dice] é repassado aos serviços padrão (use `DiceRoller.withSeed` para
  /// gerar masmorras reproduzíveis).
  GeradorDeMasmorras({
    DungeonDataService? dungeonDataService,
    RoomGenerationService? roomGenerationService,
    RoomSizeCalculator? roomSizeCalculator,
    DiceRoller? dice,
  }) : _dice = dice ?? DiceRoller(),
       _dungeonDataService =
           dungeonDataService ?? DungeonDataService(dice: dice),
       _roomGenerationService =
           roomGenerationService ?? RoomGenerationService(dice: dice),
       _roomSizeCalculator =
           roomSizeCalculator ?? RoomSizeCalculator(dice: dice);

  /// Gera uma masmorra completa. [itensMagicosDoLivroII] troca a A1.1 do
  /// LB1 pelas Tabelas 8.2 a 8.11 do LB2 nos itens mágicos das salas.
  Dungeon generate({
    required int level,
    required String theme,
    int? customRoomCount,
    int? minRooms,
    int? maxRooms,
    TerrainType? terrainType,
    DifficultyLevel? difficultyLevel,
    PartyLevel? partyLevel,
    bool useEncounterTables = false,
    TreasureLevel? treasureLevel,
    bool useTreasureByLevel = false,
    bool itensMagicosDoLivroII = false,
  }) {
    // Gera os dados da masmorra usando a Tabela 9.1
    final dungeonData = _dungeonDataService.generateDungeonData(
      level: level,
      terrainType: terrainType,
      difficultyLevel: difficultyLevel,
      partyLevel: partyLevel,
      useEncounterTables: useEncounterTables,
    );

    // Determina o número de salas
    final roomsCount = _roomSizeCalculator.calculateRoomCount(
      dungeonData.sizeFormula,
      customRoomCount: customRoomCount,
      minRooms: minRooms,
      maxRooms: maxRooms,
    );

    // Auto-configura o nível de tesouro baseado no PartyLevel se useTreasureByLevel é true
    TreasureLevel? finalTreasureLevel = treasureLevel;
    if (useTreasureByLevel && treasureLevel == null && partyLevel != null) {
      finalTreasureLevel = mapPartyLevelToTreasureLevel(partyLevel);
    }

    // "Novo Monstro" da Coluna 10: com as tabelas de encontro ligadas, sai
    // delas (mesmo terreno e nível dos ocupantes).
    String Function()? newMonster;
    if (useEncounterTables &&
        terrainType != null &&
        difficultyLevel != null &&
        partyLevel != null) {
      newMonster = () => _dungeonDataService
          .rollEncounterMonster(
            terrainType: terrainType,
            difficultyLevel: difficultyLevel,
            partyLevel: partyLevel,
          )
          .label;
    }

    // Gera as salas
    final rooms = _generateRooms(
      roomsCount,
      level,
      dungeonData,
      finalTreasureLevel,
      useTreasureByLevel,
      newMonster,
      itensMagicosDoLivroII,
    );

    // Converte para o modelo final
    return DungeonMapper.fromDto(dungeonData, rooms);
  }

  /// Gera as salas da masmorra
  List<Room> _generateRooms(
    int roomsCount,
    int level,
    DungeonGenerationDto dungeonData,
    TreasureLevel? treasureLevel,
    bool useTreasureByLevel,
    String Function()? newMonster,
    bool itensMagicosDoLivroII,
  ) {
    final rooms = <Room>[];

    for (int i = 0; i < roomsCount; i++) {
      final roomDto = _roomGenerationService.generateRoom(dungeonData, i);
      final room = DungeonMapper.fromRoomDto(
        roomDto,
        i + 1,
        dungeonData,
        treasureLevel: treasureLevel,
        useTreasureByLevel: useTreasureByLevel,
        dice: _dice,
        newMonster: newMonster,
        itensDoLivroII: itensMagicosDoLivroII,
      );
      rooms.add(room);
    }

    return rooms;
  }

  /// Faixa da Tabela 9.3 mais próxima do nível do grupo das tabelas de
  /// encontro (só quando o nível do tesouro não foi escolhido): 1º-2º → 1º,
  /// 3º-5º → 4º-5º, 6º ou mais → 6º-7º.
  static TreasureLevel mapPartyLevelToTreasureLevel(PartyLevel partyLevel) {
    switch (partyLevel) {
      case PartyLevel.beginners:
        return TreasureLevel.level1;
      case PartyLevel.heroic:
        return TreasureLevel.level4to5;
      case PartyLevel.advanced:
        return TreasureLevel.level6to7;
    }
  }
}
