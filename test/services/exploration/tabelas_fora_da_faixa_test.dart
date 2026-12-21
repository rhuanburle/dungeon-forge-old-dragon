import 'package:dungeon_forge/enums/exploration_enums.dart';
import 'package:dungeon_forge/services/exploration_service.dart';
import 'package:test/test.dart';

/// Uma rolagem que não existe na tabela é erro de quem chamou. Antes, o
/// `default:` de cada tabela devolvia uma linha qualquer em silêncio.
void main() {
  final s = ExplorationService();
  final foraDaTabela = throwsA(isA<RangeError>());

  test('tabelas de 1d6 não aceitam 0 nem 7', () {
    for (final roll in [0, 7]) {
      expect(() => s.generateRuinWithRolls(roll, 1), foraDaTabela);
      expect(() => s.generateRuinWithRolls(1, roll), foraDaTabela);
      expect(() => s.generateRelicWithRolls(roll, 1, 1), foraDaTabela);
      expect(() => s.generateVestigeWithRolls(roll, 1), foraDaTabela);
      expect(() => s.generateMagicalItemWithRolls(roll, 1), foraDaTabela);
      expect(() => s.lairTypeAndOccupation(roll, 1), foraDaTabela);
      expect(() => s.lairTypeAndOccupation(1, roll), foraDaTabela);
      expect(() => s.generateCaveWithRoll(roll), foraDaTabela);
      expect(() => s.generateNestWithRoll(1, roll), foraDaTabela);
      expect(
        () => s.generateCivilizationWithRolls(typeRoll: roll, columnRoll: 1),
        foraDaTabela,
      );
      expect(
        () => s.generateRiversRoadsIslandsWithRolls(
          isOcean: false,
          hasRiver: false,
          typeRoll: 1,
          directionRoll: roll,
        ),
        foraDaTabela,
      );
      expect(
        () => s.generateTribeWithRoll(HexTerrain.forest, roll),
        foraDaTabela,
      );
      expect(() => s.generateBurrowWithRoll(roll, 1, 1), foraDaTabela);
      expect(() => s.generateBurrowWithRoll(1, 1, roll), foraDaTabela);
      expect(
        () => s.generateCastleFortWithRolls(
          terrain: HexTerrain.hill,
          typeRoll: 6,
          columnRoll: 1,
          ageRoll: 1,
          conditionRoll: 1,
          occupantsRoll: 1,
          lordRoll: 1,
          garrisonRoll: 1,
          specialRoll: roll,
        ),
        foraDaTabela,
      );
      expect(
        () => s.generateTempleSanctuaryWithRolls(
          typeRoll: 1,
          sizeRoll: 1,
          ageRoll: 1,
          conditionRoll: 1,
          materialRoll: 1,
          deityRoll: 1,
          objectRoll: 3,
          occupantsRoll: 6,
          followersRoll: 1,
          leadershipRoll: roll,
        ),
        foraDaTabela,
      );
    }
  });

  test('a 4.3 vai até 6 nos Ermos selvagens e até 8 perto da civilização', () {
    explorar(bool selvagem, int roll) => s.exploreHexWithRolls(
      isWilderness: selvagem,
      explorationRoll: 1,
      discoveryRoll: roll,
    );
    expect(() => explorar(true, 7), foraDaTabela);
    expect(() => explorar(false, 9), foraDaTabela);
    expect(explorar(false, 8).hasDiscovery, isTrue);
  });
}
