import 'package:test/test.dart';
import 'package:dungeon_forge/services/exploration_service.dart';
import 'package:dungeon_forge/models/exploration.dart';
import 'package:dungeon_forge/enums/exploration_enums.dart';

void main() {
  group('Lair Automation Tests', () {
    late ExplorationService service;

    setUp(() {
      service = ExplorationService();
    });

    group('Lair Generation Automation', () {
      test('should generate lair automatically with resolved dice rolls', () {
        final lair = service.generateLair(terrain: HexTerrain.forest);

        expect(lair, isA<Lair>());
        expect(lair.type, isA<LairType>());
        expect(lair.occupation, isA<LairOccupation>());
        expect(lair.description, isNotEmpty);
        expect(lair.details, isNotEmpty);
        expect(lair.occupant, isNotEmpty);
      });
    });

    group('Dungeon Generation Automation', () {
      test(
        'should generate dungeon automatically with resolved dice rolls',
        () {
          final dungeon = service.generateDungeon();

          expect(dungeon, isA<MasmorraDoCovil>());
          expect(dungeon.entry, isNotEmpty);
          expect(dungeon.floors, isA<int>());
          expect(dungeon.rooms, isA<int>());
          expect(dungeon.guardian, isNotEmpty);
          expect(dungeon.description, isNotEmpty);

          // Verificar se as rolagens foram resolvidas
          expect(dungeon.floors, greaterThan(0));
          expect(dungeon.rooms, greaterThan(0));
        },
      );
    });

    group('Cave Generation Automation', () {
      test('should generate cave automatically with resolved dice rolls', () {
        final cave = service.generateCave();

        expect(cave, isA<Cave>());
        expect(cave.entry, isNotEmpty);
        expect(cave.inhabitant, isNotEmpty);
        expect(cave.description, isNotEmpty);

        // Verificar se as rolagens foram resolvidas (números no início)
        expect(cave.inhabitant, matches(RegExp(r'^\d+ ')));
      });
    });

    group('Burrow Generation Automation', () {
      test('should generate burrow automatically with resolved dice rolls', () {
        final burrow = service.generateBurrow();

        expect(burrow, isA<Burrow>());
        expect(burrow.entry, isNotEmpty);
        expect(burrow.occupant, isNotEmpty);
        expect(burrow.treasure, isNotEmpty);
        expect(burrow.description, isNotEmpty);

        // Rolagens resolvidas: "2 Aranhas Peludas Gigantes"
        expect(burrow.occupant, matches(RegExp(r'^\d+ \S')));
        expect(burrow.occupant, isNot(matches(RegExp(r'\dd\d'))));
      });
    });

    group('Nest Generation Automation', () {
      test('should generate nest automatically', () {
        final nest = service.generateNest();

        expect(nest, isA<Nest>());
        expect(nest.owner, isNotEmpty);
        expect(nest.characteristic, isNotEmpty);
        expect(nest.description, isNotEmpty);
      });
    });

    group('Camp Generation Automation', () {
      test('should generate camp automatically with resolved dice rolls', () {
        final camp = service.generateCamp();

        expect(camp, isA<Camp>());
        expect(camp.type, isNotEmpty);
        expect(camp.special, isNotEmpty);
        expect(camp.tents, isNotEmpty);
        expect(camp.watch, isNotEmpty);
        expect(camp.defenses, isNotEmpty);
        expect(camp.description, isNotEmpty);
      });
    });

    group('Tribe Generation Automation', () {
      test('should generate tribe automatically with resolved dice rolls', () {
        final tribe = service.generateTribe(HexTerrain.forest);

        expect(tribe, isA<Tribe>());
        expect(tribe.type, isNotEmpty);
        expect(tribe.members, isA<int>());
        expect(tribe.soldiers, isA<int>());
        expect(tribe.leaders, isA<int>());
        expect(tribe.religious, isA<int>());
        expect(tribe.special, isA<int>());
        expect(tribe.description, isNotEmpty);

        // Verificar se os números são válidos
        expect(tribe.members, greaterThan(0));
        expect(tribe.soldiers, greaterThanOrEqualTo(0));
        expect(tribe.leaders, greaterThanOrEqualTo(0));
        expect(tribe.religious, greaterThanOrEqualTo(0));
        expect(tribe.special, greaterThanOrEqualTo(0));
      });
    });

    group('Multiple Generation Test', () {
      test('should generate multiple lairs without conflicts', () {
        // Gerar múltiplos covis para verificar se não há conflitos
        for (int i = 0; i < 10; i++) {
          final lair = service.generateLair(terrain: HexTerrain.forest);
          final dungeon = service.generateDungeon();
          final cave = service.generateCave();
          final burrow = service.generateBurrow();
          final nest = service.generateNest();
          final camp = service.generateCamp();
          final tribe = service.generateTribe(HexTerrain.mountain);

          expect(lair, isA<Lair>());
          expect(dungeon, isA<MasmorraDoCovil>());
          expect(cave, isA<Cave>());
          expect(burrow, isA<Burrow>());
          expect(nest, isA<Nest>());
          expect(camp, isA<Camp>());
          expect(tribe, isA<Tribe>());
        }
      });
    });

    group('Dice Roll Resolution Test', () {
      test('should resolve all dice rolls in lair descriptions', () {
        final lair = service.generateLair(terrain: HexTerrain.forest);

        // Rolagens a resolver não podem sobrar, mas chances do livro como
        // "2 em 1d6" (tabela 4.13, Guia Ermos p. 55) são texto de regra.
        final unresolved = RegExp(r'(?<!em )\b\d+d\d+');
        expect(lair.description, isNot(matches(unresolved)));
        expect(lair.occupant, isNot(matches(unresolved)));

        if (lair.type == LairType.dungeons) {
          final dungeon = service.generateDungeon();
          expect(dungeon.description, isNot(matches(unresolved)));
        }
      });
    });
  });
}
