import 'package:test/test.dart';
import 'package:dungeon_forge/services/exploration_service.dart';
import 'package:dungeon_forge/enums/exploration_enums.dart';
import 'package:dungeon_forge/models/exploration.dart';

void main() {
  late ExplorationService service;

  setUp(() => service = ExplorationService());

  group('Descobertas ancestrais', () {
    test('4.6 + 4.7: recipientes usam a coluna Recipientes '
        '(Guia Ermos p. 52)', () {
      const contents = [
        'totalmente vazio',
        'com comida estragada',
        'com comida conservada',
        'com bebida alcóolica',
        'com tesouro do tipo B',
        'com item mágico',
      ];
      for (var roll = 1; roll <= 6; roll++) {
        final relic = service.generateRelicWithRolls(6, 1, roll);
        expect(relic.type, RelicType.containers);
        expect(relic.description, contains('Barril'));
        expect(relic.condition, startsWith(contents[roll - 1]));
      }
    });

    test('4.6 + 4.7: armas e armaduras usam a coluna Armas e Armaduras', () {
      final weapon = service.generateRelicWithRolls(5, 5, 4);
      expect(weapon.description, 'Armas: Espada longa de prata');
      final armor = service.generateRelicWithRolls(4, 1, 5);
      expect(armor.description, 'Armaduras: Escudo de mitral');
    });

    test('4.6: ferramentas não usam a 4.7', () {
      final tool = service.generateRelicWithRolls(1, 3, 6);
      expect(tool.description, 'Ferramentas: Picareta');
    });

    test('4.9: Antigos 5 = Cestos de palha, 6 = Cerâmica '
        '(Guia Ermos p. 53)', () {
      expect(service.generateVestigeWithRolls(3, 5).detail, 'Cestos de palha');
      expect(service.generateVestigeWithRolls(3, 6).detail, 'Cerâmica');
    });

    test('4.12: cada tipo tem sua coluna, não só Armas (Guia Ermos p. 54)', () {
      expect(
        service.generateMagicalItemWithRolls(1, 2).power,
        'Espada Longa +1',
      );
      expect(service.generateMagicalItemWithRolls(2, 6).power, 'Escudo +1');
      expect(service.generateMagicalItemWithRolls(3, 2).power, 'Poção de Cura');
      expect(
        service.generateMagicalItemWithRolls(4, 5).power,
        'Anel da Invisibilidade',
      );
      expect(
        service.generateMagicalItemWithRolls(5, 6).power,
        'Bastão do Cancelamento',
      );
      expect(service.generateMagicalItemWithRolls(6, 3).power, 'Manto Élfico');
      // "Jogue 2 vezes nesta tabela"
      expect(service.generateMagicalItemWithRolls(4, 6).power, contains(' e '));
    });
  });

  group('Covis', () {
    test('tribo usa a coluna do terreno da 4.23 (Guia Ermos p. 61)', () {
      final lair = service.generateLairWithRolls(
        6,
        1,
        terrain: HexTerrain.ocean,
      );
      expect(lair.type, LairType.tribes);
      expect(lair.details, contains('Oceano'));
      expect(
        lair.details,
        anyOf(
          contains('Orc'),
          contains('Hobgoblin'),
          contains('Goblin'),
          contains('Drakold'),
          contains('Homem das Cavernas'),
          contains('Sahuagin'),
        ),
      );
    });

    test('Hobgoblins: especiais por nome (Guia Ermos p. 61)', () {
      final tribe = service.generateTribeWithRoll(HexTerrain.ocean, 2);
      expect(tribe.type, 'Hobgoblin');
      expect(tribe.specialDescription, contains('Batedor: '));
      expect(tribe.specialDescription, contains('Montado: '));
      expect(tribe.specialDescription, contains('Campeão: '));
    });

    test('masmorra: 4.15 dá tipo, conteúdo e ocorrência por sala '
        '(Guia Ermos p. 56-57)', () {
      for (var i = 0; i < 20; i++) {
        final dungeon = service.generateDungeon();
        final lines = dungeon.roomDetails!.split('\n');
        expect(lines, hasLength(dungeon.rooms));
        for (final line in lines) {
          expect(
            line,
            matches(
              RegExp(
                r'^Nível \d+, Sala \d+: .+; conteúdo: '
                r'.+; ocorrência: .+$',
              ),
            ),
          );
        }
      }
    });

    test('ninho: dono e característica rolam separados (Guia Ermos p. 60)', () {
      final nest = service.generateNestWithRoll(1, 6);
      expect(
        nest.characteristic,
        isNot(service.generateNestWithRoll(1).characteristic),
      );
    });
  });

  group('Templos e Santuários (Guia Ermos p. 70-72)', () {
    TempleSanctuary temple({
      int type = 1,
      int size = 1,
      int deity = 1,
      int object = 3,
      int occupants = 4,
      int followers = 1,
      int leadership = 1,
    }) => service.generateTempleSanctuaryWithRolls(
      typeRoll: type,
      sizeRoll: size,
      ageRoll: 1,
      conditionRoll: 1,
      materialRoll: 6,
      deityRoll: deity,
      objectRoll: object,
      occupantsRoll: occupants,
      followersRoll: followers,
      leadershipRoll: leadership,
    );

    test('4.33: uma rolagem por coluna', () {
      final result = temple(type: 2, size: 4);
      expect(result.type, TempleSanctuaryType.pyramid);
      expect(result.details, contains('Tamanho: 1 andar + 1 subterrâneo'));
      expect(result.details, contains('Material: Ouro'));
    });

    test('4.34: Caos sorteia entre Orcus, Arak-Takna e Demogorgon', () {
      for (var i = 0; i < 30; i++) {
        expect(
          temple(deity: 5).deity,
          matches(RegExp(r'^Caos: (Orcus|Arak-Takna|Demogorgon)$')),
        );
      }
      expect(temple(deity: 6).deity, startsWith('Deus antigo'));
    });

    test('4.35: abandonados não têm seguidores nem liderança', () {
      for (var occupants = 1; occupants <= 3; occupants++) {
        final result = temple(occupants: occupants, leadership: 5);
        expect(result.occupants, contains('Seguidores: Nenhum'));
        expect(result.occupants, contains('Liderança: Nenhuma'));
        if (occupants > 1) {
          expect(result.occupants, contains('Guardião'));
        }
      }
    });

    test('4.35: seguidores 1d6, 2d6, 3d6, 5d6, 7d6 e 10d6 x 10', () {
      const dice = [1, 2, 3, 5, 7, 10];
      for (var roll = 1; roll <= 6; roll++) {
        for (var i = 0; i < 20; i++) {
          final text = temple(followers: roll).occupants;
          final n = int.parse(
            RegExp(r'Seguidores: (\d+)').firstMatch(text)!.group(1)!,
          );
          expect(n % 10, 0);
          expect(n ~/ 10, inInclusiveRange(dice[roll - 1], dice[roll - 1] * 6));
        }
      }
    });

    test('4.35: liderança Clérigo 10+2d6 na linha 5', () {
      for (var i = 0; i < 20; i++) {
        final text = temple(leadership: 5).occupants;
        final level = int.parse(
          RegExp(r'Clérigo de nível (\d+)').firstMatch(text)!.group(1)!,
        );
        expect(level, inInclusiveRange(12, 22));
      }
    });

    test('4.36: aspectos por coluna e "Jogue na coluna..." no 6', () {
      expect(service.getAncientDeityAspect('Ordem', 5), 'Conhecimento');
      expect(service.getAncientDeityAspect('Neutro', 4), 'Sexo');
      expect(service.getAncientDeityAspect('Caos', 4), 'Peste');
      const neutral = ['Magia', 'Música', 'Morte', 'Sexo', 'Sorte'];
      const chaos = ['Incêndio', 'Tempestade', 'Morte', 'Peste', 'Dor'];
      const order = [
        'Fertilidade',
        'Colheita',
        'Morte',
        'Misericórdia',
        'Conhecimento',
      ];
      for (var i = 0; i < 50; i++) {
        expect([
          ...neutral,
          ...chaos,
          ...order,
        ], contains(service.getAncientDeityAspect('Ordem', 6)));
      }
    });

    test('4.36: deus antigo com 2 aspectos lista dois', () {
      for (var i = 0; i < 40; i++) {
        final deity = temple(deity: 6).deity;
        final aspects = RegExp(r'Aspectos: (.+)').firstMatch(deity)!.group(1)!;
        final twoAspects = deity.contains('2 aspectos');
        expect(aspects.split(', '), hasLength(twoAspects ? 2 : 1));
      }
    });
  });

  group('Guardiões (Guia Ermos p. 76)', () {
    test('Teto retrátil causa morte', () {
      var seen = false;
      for (var i = 0; i < 300; i++) {
        final guardian = service.generateGuardian(GuardianType.traps);
        if (guardian.description.contains('Teto retrátil')) {
          seen = true;
          expect(guardian.details, startsWith('Dano: Morte'));
        }
      }
      expect(seen, isTrue);
    });
  });
}
