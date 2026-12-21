import '../enums/exploration_enums.dart';
import '../models/exploration.dart';
import '../utils/dice_roller.dart';
import 'exploration/comum.dart';
import 'exploration/guardioes.dart';
import 'exploration/castelos_fortes.dart';
import 'exploration/perigos_naturais.dart';
import 'exploration/civilizacao.dart';
import 'exploration/ancestral.dart';
import 'exploration/templos_santuarios.dart';
import 'exploration/rios_estradas_ilhas.dart';
import 'exploration/covis.dart';

/// Serviço responsável pela geração de descobertas de exploração dos Ermos
class ExplorationService {
  /// Dados de todas as rolagens. Com [DiceRoller.withSeed] a mesma semente
  /// repete os resultados; nos testes, um DiceRoller falso fixa cada dado.
  /// Todas as seções usam os mesmos dados, na ordem em que são chamadas.
  factory ExplorationService({DiceRoller? dados}) {
    final d = dados ?? DiceRoller();
    final guardioes = GeradorDeGuardioes(d);
    final castelos = GeradorDeCastelos(d);
    final perigos = GeradorDePerigos(d);
    final civilizacoes = GeradorDeCivilizacoes(d);
    final ancestrais = GeradorDeAncestrais(d, guardioes);
    final templos = GeradorDeTemplos(d, castelos, guardioes);
    final riosEstradasIlhas = GeradorDeRiosEstradasIlhas(
      d,
      guardioes,
      ancestrais,
    );
    final covis = GeradorDeCovis(d, guardioes, ancestrais);
    return ExplorationService._(
      d,
      guardioes,
      castelos,
      perigos,
      civilizacoes,
      ancestrais,
      templos,
      riosEstradasIlhas,
      covis,
    );
  }

  ExplorationService._(
    this._dados,
    this.guardioes,
    this.castelos,
    this.perigos,
    this.civilizacoes,
    this.ancestrais,
    this.templos,
    this.riosEstradasIlhas,
    this.covis,
  );

  final DiceRoller _dados;
  DiceRoller get dados => _dados;
  final GeradorDeGuardioes guardioes;
  final GeradorDeCastelos castelos;
  final GeradorDePerigos perigos;
  final GeradorDeCivilizacoes civilizacoes;
  final GeradorDeAncestrais ancestrais;
  final GeradorDeTemplos templos;
  final GeradorDeRiosEstradasIlhas riosEstradasIlhas;
  final GeradorDeCovis covis;

  /// Teste de Explorar (Guia Ermos p. 46 e 49): sempre 1 chance em 1d6 de
  /// descobrir algo no Hex. O tipo da descoberta sai da tabela 4.3, com 1d6
  /// em áreas totalmente selvagens ou 1d8 onde há presença de civilização.
  ExplorationResult exploreHex({required bool isWilderness}) {
    final roll = _dados.rollDice(1, 6);
    return exploreHexWithRolls(
      isWilderness: isWilderness,
      explorationRoll: roll,
      discoveryRoll: _dados.rollDice(1, isWilderness ? 6 : 8),
    );
  }

  /// Versão determinística do Teste de Explorar (para testes).
  ExplorationResult exploreHexWithRolls({
    required bool isWilderness,
    required int explorationRoll,
    required int discoveryRoll,
  }) {
    if (explorationRoll != 1) {
      return const ExplorationResult(
        hasDiscovery: false,
        description: 'Nada foi descoberto nesta exploração.',
      );
    }

    final discoveryType = _getDiscoveryType(discoveryRoll, isWilderness);
    return ExplorationResult(
      hasDiscovery: true,
      discoveryType: discoveryType,
      description: _getDiscoveryDescription(discoveryType),
    );
  }

  /// Explora hex com tipo de descoberta específico (seleção manual)
  ExplorationResult exploreHexWithType(DiscoveryType discoveryType) {
    final description = _getDiscoveryDescription(discoveryType);

    return ExplorationResult(
      hasDiscovery: true,
      discoveryType: discoveryType,
      description: description,
    );
  }

  // Métodos auxiliares para determinar tipos baseados em rolagens
  DiscoveryType _getDiscoveryType(int roll, bool isWilderness) {
    if (isWilderness) {
      // 1d6 para áreas selvagens (1-6)
      switch (roll) {
        case 1:
          return DiscoveryType.ancestralDiscoveries;
        case 2:
          return DiscoveryType.lairs;
        case 3:
          return DiscoveryType.riversRoadsIslands;
        case 4:
          return DiscoveryType.castlesForts;
        case 5:
          return DiscoveryType.templesSanctuaries;
        case 6:
          return DiscoveryType.naturalDangers;
        default:
          throw foraDaTabela(roll, 6);
      }
    } else {
      // 1d8 para áreas civilizadas (1-8)
      switch (roll) {
        case 1:
          return DiscoveryType.ancestralDiscoveries;
        case 2:
          return DiscoveryType.lairs;
        case 3:
          return DiscoveryType.riversRoadsIslands;
        case 4:
          return DiscoveryType.castlesForts;
        case 5:
          return DiscoveryType.templesSanctuaries;
        case 6:
          return DiscoveryType.naturalDangers;
        case 7:
        case 8:
          return DiscoveryType.civilization;
        default:
          throw foraDaTabela(roll, 8);
      }
    }
  }

  String _getDiscoveryDescription(DiscoveryType type) {
    return 'Descoberta: ${type.description}';
  }

  // Repasse para [GeradorDeGuardioes].
  Guardian generateGuardian(GuardianType type) =>
      guardioes.generateGuardian(type);
  Guardian generateRandomGuardian() => guardioes.generateRandomGuardian();

  // Repasse para [GeradorDeCastelos].
  CastleFort generateCastleFort({required HexTerrain terrain}) =>
      castelos.generateCastleFort(terrain: terrain);
  CastleFort generateCastleFortWithRolls({
    required HexTerrain terrain,
    required int typeRoll,
    required int columnRoll,
    required int ageRoll,
    required int conditionRoll,
    required int occupantsRoll,
    required int lordRoll,
    required int garrisonRoll,
    required int specialRoll,
    int otherOccupantsRoll = 1,
  }) => castelos.generateCastleFortWithRolls(
    terrain: terrain,
    typeRoll: typeRoll,
    columnRoll: columnRoll,
    ageRoll: ageRoll,
    conditionRoll: conditionRoll,
    occupantsRoll: occupantsRoll,
    lordRoll: lordRoll,
    garrisonRoll: garrisonRoll,
    specialRoll: specialRoll,
    otherOccupantsRoll: otherOccupantsRoll,
  );

  // Repasse para [GeradorDePerigos].
  NaturalDanger generateNaturalDanger(HexTerrain terrain) =>
      perigos.generateNaturalDanger(terrain);
  NaturalDanger generateNaturalDangerWithRoll(HexTerrain terrain, int roll) =>
      perigos.generateNaturalDangerWithRoll(terrain, roll);
  NaturalDanger describeNaturalDanger(
    NaturalDangerType type, {
    HexTerrain? terrain,
    int Function()? optionRoll,
  }) => perigos.describeNaturalDanger(
    type,
    terrain: terrain,
    optionRoll: optionRoll,
  );

  // Repasse para [GeradorDeCivilizacoes].
  Civilization generateCivilization() => civilizacoes.generateCivilization();
  Civilization generateCivilizationWithRolls({
    required int typeRoll,
    required int columnRoll,
  }) => civilizacoes.generateCivilizationWithRolls(
    typeRoll: typeRoll,
    columnRoll: columnRoll,
  );
  Settlement generateSettlement() => civilizacoes.generateSettlement();

  // Repasse para [GeradorDeAncestrais].
  AncestralDiscovery generateAncestralDiscovery() =>
      ancestrais.generateAncestralDiscovery();
  Ruin generateRuin() => ancestrais.generateRuin();
  Ruin generateRuinWithRolls(int typeRoll, int columnRoll) =>
      ancestrais.generateRuinWithRolls(typeRoll, columnRoll);
  Relic generateRelic() => ancestrais.generateRelic();
  Relic generateRelicWithRolls(
    int typeRoll,
    int itemRoll,
    int complementRoll,
  ) => ancestrais.generateRelicWithRolls(typeRoll, itemRoll, complementRoll);
  ObjetoAncestral generateObject() => ancestrais.generateObject();
  Vestige generateVestige() => ancestrais.generateVestige();
  Vestige generateVestigeWithRolls(int typeRoll, int detailRoll) =>
      ancestrais.generateVestigeWithRolls(typeRoll, detailRoll);
  Ossuary generateOssuary() => ancestrais.generateOssuary();
  MagicalItem generateMagicalItem() => ancestrais.generateMagicalItem();
  MagicalItem generateMagicalItemWithRolls(int typeRoll, int itemRoll) =>
      ancestrais.generateMagicalItemWithRolls(typeRoll, itemRoll);

  // Repasse para [GeradorDeTemplos].
  TempleSanctuary generateTempleSanctuary() =>
      templos.generateTempleSanctuary();
  TempleSanctuary generateTempleSanctuaryWithRolls({
    required int typeRoll,
    required int sizeRoll,
    required int ageRoll,
    required int conditionRoll,
    required int materialRoll,
    required int deityRoll,
    required int objectRoll,
    required int occupantsRoll,
    required int followersRoll,
    required int leadershipRoll,
  }) => templos.generateTempleSanctuaryWithRolls(
    typeRoll: typeRoll,
    sizeRoll: sizeRoll,
    ageRoll: ageRoll,
    conditionRoll: conditionRoll,
    materialRoll: materialRoll,
    deityRoll: deityRoll,
    objectRoll: objectRoll,
    occupantsRoll: occupantsRoll,
    followersRoll: followersRoll,
    leadershipRoll: leadershipRoll,
  );
  String templeDedication(TempleSanctuary temple) =>
      templos.templeDedication(temple);
  String getAncientDeityAspect(String column, int roll) =>
      templos.getAncientDeityAspect(column, roll);

  // Repasse para [GeradorDeRiosEstradasIlhas].
  RiversRoadsIslands generateRiversRoadsIslands({
    required bool isOcean,
    required bool hasRiver,
    HexTerrain? terrain,
  }) => riosEstradasIlhas.generateRiversRoadsIslands(
    isOcean: isOcean,
    hasRiver: hasRiver,
    terrain: terrain,
  );
  RiversRoadsIslands generateRiversRoadsIslandsWithRolls({
    required bool isOcean,
    required bool hasRiver,
    required int typeRoll,
    required int directionRoll,
  }) => riosEstradasIlhas.generateRiversRoadsIslandsWithRolls(
    isOcean: isOcean,
    hasRiver: hasRiver,
    typeRoll: typeRoll,
    directionRoll: directionRoll,
  );
  ({String text, bool ended}) continueCourse(
    RiversRoadsIslandsType type, {
    int Function()? roll,
  }) => riosEstradasIlhas.continueCourse(type, roll: roll);

  // Repasse para [GeradorDeCovis].
  Lair generateLair({required HexTerrain terrain}) =>
      covis.generateLair(terrain: terrain);
  (LairType, LairOccupation) lairTypeAndOccupation(
    int typeRoll,
    int occupationRoll,
  ) => covis.lairTypeAndOccupation(typeRoll, occupationRoll);
  Lair generateLairWithRolls(
    int typeRoll,
    int occupationRoll, {
    required HexTerrain terrain,
  }) => covis.generateLairWithRolls(typeRoll, occupationRoll, terrain: terrain);
  MasmorraDoCovil generateDungeon() => covis.generateDungeon();
  Cave generateCave() => covis.generateCave();
  Cave generateCaveWithRoll(int entryRoll, [int? inhabitantRoll]) =>
      covis.generateCaveWithRoll(entryRoll, inhabitantRoll);
  Cave generateCaveWithDetailedRolls(
    int entryRoll,
    int chamberTypeRoll,
    int contentRoll,
    int specialRoll,
  ) => covis.generateCaveWithDetailedRolls(
    entryRoll,
    chamberTypeRoll,
    contentRoll,
    specialRoll,
  );
  Burrow generateBurrow() => covis.generateBurrow();
  Burrow generateBurrowWithRoll(
    int entryRoll,
    int occupantRoll,
    int treasureRoll,
  ) => covis.generateBurrowWithRoll(entryRoll, occupantRoll, treasureRoll);
  Nest generateNest() => covis.generateNest();
  Nest generateNestWithRoll(int ownerRoll, [int? characteristicRoll]) =>
      covis.generateNestWithRoll(ownerRoll, characteristicRoll);
  Camp generateCamp({HexTerrain? terrain}) =>
      covis.generateCamp(terrain: terrain);
  Camp generateCampWithRolls(
    int typeRoll,
    int specialRoll,
    int tentsRoll,
    int watchRoll,
    int defensesRoll, {
    HexTerrain? terrain,
  }) => covis.generateCampWithRolls(
    typeRoll,
    specialRoll,
    tentsRoll,
    watchRoll,
    defensesRoll,
    terrain: terrain,
  );
  Tribe generateTribe(HexTerrain terrain) => covis.generateTribe(terrain);
  Tribe generateTribeWithRoll(HexTerrain terrain, int roll) =>
      covis.generateTribeWithRoll(terrain, roll);
  static String tribePeoplePlural(String type) =>
      GeradorDeCovis.tribePeoplePlural(type);
}
