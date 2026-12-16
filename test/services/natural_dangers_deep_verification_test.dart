import 'package:test/test.dart';
import 'package:dungeon_forge/services/exploration_service.dart';
import 'package:dungeon_forge/enums/exploration_enums.dart';

void main() {
  late ExplorationService service;

  setUp(() => service = ExplorationService());

  group('Tabela 4.38 - Perigos Naturais (Guia Ermos p. 73)', () {
    const columns = {
      HexTerrain.ocean: [
        NaturalDangerType.softSand,
        NaturalDangerType.softSand,
        NaturalDangerType.quicksand,
        NaturalDangerType.suddenTide,
        NaturalDangerType.mirage,
        NaturalDangerType.tsunami,
      ],
      HexTerrain.glacier: [
        NaturalDangerType.avalanches,
        NaturalDangerType.thinIce,
        NaturalDangerType.softSnow,
        NaturalDangerType.smoothIce,
        NaturalDangerType.mirage,
        NaturalDangerType.earthquake,
      ],
      HexTerrain.swamp: [
        NaturalDangerType.flooded,
        NaturalDangerType.quicksand,
        NaturalDangerType.thornyBushes,
        NaturalDangerType.thermalSprings,
        NaturalDangerType.bog,
        NaturalDangerType.earthquake,
      ],
      HexTerrain.forest: [
        NaturalDangerType.thornyBushes,
        NaturalDangerType.thermalSprings,
        NaturalDangerType.tarPit,
        NaturalDangerType.forestFire,
        NaturalDangerType.bog,
        NaturalDangerType.earthquake,
      ],
      HexTerrain.plain: [
        NaturalDangerType.flooded,
        NaturalDangerType.thornyBushes,
        NaturalDangerType.thermalSprings,
        NaturalDangerType.fumaroles,
        NaturalDangerType.tarPit,
        NaturalDangerType.earthquake,
      ],
      HexTerrain.desert: [
        NaturalDangerType.softSand,
        NaturalDangerType.thornyBushes,
        NaturalDangerType.sandstorm,
        NaturalDangerType.sandPit,
        NaturalDangerType.mirage,
        NaturalDangerType.earthquake,
      ],
      HexTerrain.hill: [
        NaturalDangerType.flooded,
        NaturalDangerType.avalanches,
        NaturalDangerType.thornyBushes,
        NaturalDangerType.fumaroles,
        NaturalDangerType.mudVolcano,
        NaturalDangerType.earthquake,
      ],
      HexTerrain.mountain: [
        NaturalDangerType.altitude,
        NaturalDangerType.avalanches,
        NaturalDangerType.volcanicEruptions,
        NaturalDangerType.thermalSprings,
        NaturalDangerType.mudVolcano,
        NaturalDangerType.earthquake,
      ],
    };

    for (final entry in columns.entries) {
      test('coluna ${entry.key.description}', () {
        for (var roll = 1; roll <= 6; roll++) {
          final danger = service.generateNaturalDangerWithRoll(entry.key, roll);
          expect(danger.type, entry.value[roll - 1], reason: 'linha $roll');
          expect(danger.description, danger.type.description);
          expect(danger.details, isNotEmpty);
          expect(danger.effects, isNotEmpty);
        }
      });
    }

    test('o gerador aleatório só usa a coluna do terreno', () {
      for (final entry in columns.entries) {
        for (var i = 0; i < 60; i++) {
          expect(
            entry.value,
            contains(service.generateNaturalDanger(entry.key).type),
          );
        }
      }
    });
  });

  group('Apêndice B - regras dos perigos (Guia Ermos p. 77-85)', () {
    test('todo perigo custa 1 ponto de jornada extra; Altitude custa 2', () {
      for (final type in NaturalDangerType.values) {
        final danger = service.describeNaturalDanger(type);
        expect(
          danger.journeyPoints,
          type == NaturalDangerType.altitude ? 2 : 1,
          reason: type.description,
        );
        expect(danger.details, contains('Pontos de jornada: +'));
        expect(danger.occurs, isNotEmpty);
      }
    });

    test('desdobramentos são testados um a um (podem vir vários)', () {
      final all = service.describeNaturalDanger(
        NaturalDangerType.volcanicEruptions,
        optionRoll: () => 1,
      );
      expect(all.unfoldings, hasLength(7));
      final none = service.describeNaturalDanger(
        NaturalDangerType.volcanicEruptions,
        optionRoll: () => 6,
      );
      expect(none.unfoldings, isEmpty);

      final bog = service.describeNaturalDanger(
        NaturalDangerType.bog,
        optionRoll: () => 2,
      );
      // Buracos escondidos (1-2) sim, Gases naturais (1) não.
      expect(bog.unfoldings, hasLength(1));
      expect(bog.unfoldings.single, startsWith('Buracos escondidos'));
    });

    test('variações param na primeira que ocorre', () {
      final springs = service.describeNaturalDanger(
        NaturalDangerType.thermalSprings,
        optionRoll: () => 1,
      );
      expect(springs.unfoldings, [
        'Variação Ferventes: '
            '1d3 de dano por rodada com imersão parcial, 1d6 por rodada com '
            'imersão total',
      ]);

      final rolls = [3, 1]; // Sulfataras (1-2) falha, Mofetas (1) ocorre
      final fumaroles = service.describeNaturalDanger(
        NaturalDangerType.fumaroles,
        optionRoll: () => rolls.removeAt(0),
      );
      expect(fumaroles.unfoldings.single, startsWith('Variação Mofetas'));

      final tar = service.describeNaturalDanger(
        NaturalDangerType.tarPit,
        optionRoll: () => 6,
      );
      expect(tar.unfoldings, isEmpty);
    });

    test('Terremoto vira Tsunami só em Hex de oceano (1-2 em 1d6)', () {
      final ocean = service.describeNaturalDanger(
        NaturalDangerType.earthquake,
        terrain: HexTerrain.ocean,
        optionRoll: () => 1,
      );
      expect(ocean.unfoldings.last, startsWith('Tsunami'));
      final land = service.describeNaturalDanger(
        NaturalDangerType.earthquake,
        terrain: HexTerrain.plain,
        optionRoll: () => 1,
      );
      expect(land.unfoldings.any((u) => u.startsWith('Tsunami')), isFalse);
    });

    test('Avalanches em Colinas: 2d6 e soterramento parcial', () {
      final hill = service.describeNaturalDanger(
        NaturalDangerType.avalanches,
        terrain: HexTerrain.hill,
      );
      expect(hill.effects, contains('2d6'));
      final mountain = service.describeNaturalDanger(
        NaturalDangerType.avalanches,
        terrain: HexTerrain.mountain,
      );
      expect(mountain.effects, contains('10d6'));
      expect(mountain.effects, contains('morte por soterramento'));
    });

    test('contramedidas só onde o livro as dá', () {
      const withCountermeasures = {
        NaturalDangerType.altitude,
        NaturalDangerType.forestFire,
        NaturalDangerType.softSand,
        NaturalDangerType.softSnow,
        NaturalDangerType.sandstorm,
        NaturalDangerType.earthquake,
      };
      for (final type in NaturalDangerType.values) {
        final danger = service.describeNaturalDanger(type);
        expect(
          danger.countermeasures.isNotEmpty,
          withCountermeasures.contains(type),
          reason: type.description,
        );
      }
    });

    test(
      'Atoleiro, Poço de piche e Incêndio florestal têm regras próprias',
      () {
        final bog = service.describeNaturalDanger(NaturalDangerType.bog);
        expect(bog.effects, contains('metade'));
        final tar = service.describeNaturalDanger(NaturalDangerType.tarPit);
        expect(tar.effects, contains('20% por turno'));
        expect(tar.details, contains('1-5 chances em 1d6'));
        final fire = service.describeNaturalDanger(
          NaturalDangerType.forestFire,
        );
        expect(fire.effects, contains('1d4+1 rodadas'));
        expect(fire.effects, contains('2d6'));
      },
    );
  });
}
