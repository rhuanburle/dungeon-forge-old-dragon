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
      // Barril é masculino: "totalmente vazio". O livro grafa
      // "alcóolica"; o texto usa a grafia correta.
      const contents = [
        'totalmente vazio',
        'com comida estragada',
        'com comida conservada',
        'com bebida alcoólica',
        'com tesouro do tipo B',
        'com um item mágico',
      ];
      for (var roll = 1; roll <= 6; roll++) {
        final relic = service.generateRelicWithRolls(6, 1, roll);
        expect(relic.type, RelicType.containers);
        expect(relic.description, contains('Barril'));
        expect(relic.condition, startsWith(contents[roll - 1]));
        expect(relic.item, 'Barril ${contents[roll - 1]}');
        expect(relic.description, 'Recipientes: ${relic.item}');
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
      var tribe = service.generateTribeWithRoll(HexTerrain.ocean, 2);
      // Com menos de 25 membros Montado e Campeão dão zero e não aparecem.
      for (var i = 0; i < 200 && tribe.members < 25; i++) {
        tribe = service.generateTribeWithRoll(HexTerrain.ocean, 2);
      }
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
      expect(result.details, contains('Tamanho: 1 andar e 1 subterrâneo'));
      expect(result.details, contains('Material: Ouro'));
      // Pirâmide é feminina.
      expect(result.description, contains('Dedicada à Lei'));
    });

    test('4.34: Caos sorteia entre Orcus, Arak-Takna e Demogorgon', () {
      for (var i = 0; i < 30; i++) {
        expect(
          temple(deity: 5).deity,
          matches(RegExp(r'^(Orcus|Arak-Takna|Demogorgon), do Caos$')),
        );
      }
      // 4.36/4.37: o nome do deus antigo sai como nome próprio.
      expect(
        temple(deity: 6).deity,
        matches(RegExp(r'^[A-Z][a-z]+, um deus antigo\n')),
      );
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
          expect(guardian.details, startsWith('Dano: morte'));
        }
      }
      expect(seen, isTrue);
    });
  });

  group('Ilhas (Guia Ermos p. 65-66)', () {
    test('4.28: "2d10 x 20 metros" é multiplicação', () {
      final faixas = {
        'Pedras estéreis': (3, 8),
        'Banco de areia': (40, 400),
        'Ilhota': (10, 100),
        'Ilha Pequena': (50, 500),
        'Ilha Média': (500, 5000),
      };
      var vistas = 0;
      for (var i = 0; i < 400; i++) {
        final r = service.generateRiversRoadsIslandsWithRolls(
          isOcean: true,
          hasRiver: false,
          typeRoll: 6,
          directionRoll: 1,
        );
        if (r.type != RiversRoadsIslandsType.island) continue;
        final tipo = RegExp(r'Tipo: (.+)').firstMatch(r.details)!.group(1)!;
        final tamanho = RegExp(
          r'Tamanho: (.+)',
        ).firstMatch(r.details)!.group(1)!;
        if (tipo == 'Ilha Grande') {
          expect(tamanho, matches(RegExp(r'^\d+ km$')));
          continue;
        }
        final m = int.parse(tamanho.split(' ').first.replaceAll('.', ''));
        final (min, max) = faixas[tipo]!;
        expect(m, inInclusiveRange(min, max), reason: '$tipo: $tamanho');
        if (tipo != 'Pedras estéreis') expect(m % 10, 0);
        vistas++;
      }
      expect(vistas, greaterThan(0));
    });

    test('4.29: um detalhamento por linha, sem rótulo repetido', () {
      for (var i = 0; i < 300; i++) {
        final r = service.generateRiversRoadsIslandsWithRolls(
          isOcean: true,
          hasRiver: false,
          typeRoll: 6,
          directionRoll: 1,
        );
        if (r.type != RiversRoadsIslandsType.island) continue;
        final rotulos = [
          for (final l in r.details.split('\n'))
            if (l.startsWith('• ') && l.contains(': '))
              l.substring(2, l.indexOf(': ')),
        ];
        expect(rotulos.toSet().length, rotulos.length, reason: r.details);
        // Guardiões vêm só com o nome (A1.1), sem "Gigante: ".
        final habitantes = RegExp(
          r'Habitantes: (.+)',
        ).firstMatch(r.details)?.group(1);
        if (habitantes != null) {
          expect(habitantes, isNot(contains(': ')));
        }
      }
    });
  });

  group('Templos: texto e guardião (Guia Ermos p. 70-72)', () {
    TempleSanctuary temple({
      int type = 1,
      int size = 1,
      int deity = 1,
      int occupants = 4,
      int leadership = 1,
    }) => service.generateTempleSanctuaryWithRolls(
      typeRoll: type,
      sizeRoll: size,
      ageRoll: 1,
      conditionRoll: 1,
      materialRoll: 1,
      deityRoll: deity,
      objectRoll: 1,
      occupantsRoll: occupants,
      followersRoll: 1,
      leadershipRoll: leadership,
    );

    test('dedicação com crase e contração', () {
      expect(temple(deity: 1).description, contains('Dedicado à Lei'));
      expect(temple(deity: 3).description, contains('Dedicado à Natureza'));
      expect(temple(deity: 4).description, contains('Dedicado ao Tempo'));
      expect(
        temple(deity: 5).description,
        matches(RegExp(r'Dedicado a (Orcus|Arak-Takna|Demogorgon), do Caos$')),
      );
    });

    test('tamanho no singular e no plural', () {
      expect(temple(size: 1).details, contains('Tamanho: 1 andar\n'));
      expect(
        temple(size: 5).details,
        contains('Tamanho: 2 andares e 2 subterrâneos'),
      );
    });

    test('"Abandonado com Guardião" sempre tem guardião (A1.1, p. 76)', () {
      for (var i = 0; i < 200; i++) {
        for (final occupants in [2, 3]) {
          final g = RegExp(
            r'Guardião: (.+)',
          ).firstMatch(temple(occupants: occupants).occupants);
          expect(g, isNotNull);
          expect(g!.group(1), isNot(startsWith('Nenhum')));
        }
        final lider = temple(occupants: 4, leadership: 6).occupants;
        expect(
          RegExp(r'Guardião: (.+)').firstMatch(lider)!.group(1),
          isNot(startsWith('Nenhum')),
        );
      }
    });
  });

  group('Castelos: texto (Guia Ermos p. 67-68)', () {
    CastleFort castle({int type = 4, int special = 1, int age = 1}) =>
        service.generateCastleFortWithRolls(
          terrain: HexTerrain.plain,
          typeRoll: type,
          columnRoll: 1,
          ageRoll: age,
          conditionRoll: 3,
          occupantsRoll: 2,
          lordRoll: 2,
          garrisonRoll: 1,
          specialRoll: special,
          otherOccupantsRoll: 1,
        );

    test('"Construído sobre masmorra de 1d4-1 andares": 0 é sem masmorra', () {
      final vistos = <String>{};
      for (var i = 0; i < 200; i++) {
        final s = castle(special: 6).special;
        expect(
          s,
          matches(
            RegExp(
              r'^(Sem masmorra por baixo|Construído sobre uma masmorra de '
              r'(1 andar|[23] andares))$',
            ),
          ),
        );
        expect(s, isNot(contains('1d4')));
        vistos.add(s);
      }
      expect(vistos, contains('Sem masmorra por baixo'));
    });

    test('Paliçada e Torre concordam no feminino', () {
      final p = castle(type: 1, age: 6, special: 6);
      expect(p.age, 'Construída em eras ancestrais');
      expect(p.condition, 'Bem conservada');
      expect(castle(type: 4, age: 6).age, 'Construído em eras ancestrais');
    });

    test('lorde com nível e rumores no singular', () {
      expect(castle().lord, matches(RegExp(r'^Ladrão de nível 1[1-4]$')));
      final rumores = <String>{};
      for (var i = 0; i < 100; i++) {
        rumores.add(castle(type: 3).rumors);
      }
      expect(rumores, contains('1 rumor'));
      expect(rumores.every((r) => !r.startsWith('Tem ')), isTrue);
    });
  });

  group('Covis: quantidades já com o nome no plural', () {
    test('4.22 Especial "jogue na tabela 4.23" dá o povo, sem número '
        '(Guia Ermos p. 56)', () {
      for (var special = 3; special <= 6; special++) {
        final camp = service.generateCampWithRolls(
          6,
          special,
          1,
          1,
          1,
          terrain: HexTerrain.forest,
        );
        expect(camp.type, isNot(matches(RegExp(r'^\d'))));
        expect(camp.type, isNot(contains('tabela')));
      }
      expect(
        service.generateCampWithRolls(6, 1, 1, 1, 1).type,
        matches(RegExp(r'^\d+ elfos$')),
      );
    });

    test('Teto retrátil e demais armadilhas mostram o dano da A1.1', () {
      for (var i = 0; i < 100; i++) {
        final g = service.generateGuardian(GuardianType.traps);
        expect(g.description, matches(RegExp(r'^[^:]+ \(.+\)$')));
        expect(g.details, startsWith('Dano: '));
      }
    });
  });

  group('Apêndice B: perigos naturais', () {
    test('Fosso de areia (p. 80): notar antes da borda e só ajuda externa', () {
      final p = service.describeNaturalDanger(NaturalDangerType.sandPit);
      expect(p.details, contains('1-3 chances em 1d6'));
      expect(p.details, contains('JPD'));
      expect(p.effects, contains('25% por turno'));
      expect(p.effects, contains('4 turnos'));
      expect(p.effects, contains('Só ajuda externa'));
      expect(p.effects, contains('1d4 turnos'));
    });

    test('Poço de piche (p. 83-84): 20% por turno, 5 turnos', () {
      final p = service.describeNaturalDanger(NaturalDangerType.tarPit);
      expect(p.details, contains('1-5 chances em 1d6'));
      expect(p.effects, contains('5 turnos'));
      expect(p.effects, contains('Só ajuda externa'));
    });

    test('Espinheiro (p. 79-80) ocorre em Colinas e impede marcha', () {
      final p = service.describeNaturalDanger(NaturalDangerType.thornyBushes);
      expect(p.occurs, contains('Colinas'));
      expect(p.effects, contains('Impossível marchar ou correr'));
    });

    test(
      'Terremoto (p. 84-85): demolições são regra, Fendas é desdobramento',
      () {
        final p = service.describeNaturalDanger(
          NaturalDangerType.earthquake,
          optionRoll: () => 1,
        );
        expect(p.effects, contains('1-5 chances em 1d6'));
        expect(p.unfoldings.join(), isNot(contains('Demolições')));
        expect(p.unfoldings.single, contains('morre'));
      },
    );

    test('Erupção vulcânica não manda "testar cada desdobramento"', () {
      final p = service.describeNaturalDanger(
        NaturalDangerType.volcanicEruptions,
      );
      expect(p.effects, isNot(contains('Teste')));
    });
  });
}
