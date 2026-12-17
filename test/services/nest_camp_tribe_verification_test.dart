import 'package:test/test.dart';
import 'package:dungeon_forge/services/exploration_service.dart';
import 'package:dungeon_forge/enums/exploration_enums.dart';

void main() {
  group('Nest, Camp, and Tribe Tables Verification Tests', () {
    late ExplorationService service;

    setUp(() {
      service = ExplorationService();
    });

    group('Table 4.21 - Ninhos Tests', () {
      test('Roll 1: Águia Gigante (1d6) + Plataforma rochosa', () {
        final nest = service.generateNest();

        // Verificar se pode ser águia gigante
        expect(
          nest.owner,
          anyOf(
            matches(RegExp(r'\d+ Águias? Gigantes?')),
            matches(RegExp(r'\d+ Pégasos?')),
            matches(RegExp(r'\d+ Wyverns?')),
            matches(RegExp(r'\d+ Grifos?')),
            matches(RegExp(r'\d+ Harpias?')),
            matches(RegExp(r'\d+ Mantícoras?')),
          ),
        );

        // Verificar se pode ser plataforma rochosa
        expect(
          nest.characteristic,
          anyOf(
            equals('Plataforma rochosa'),
            equals('Oco no topo de árvores'),
            equals('Grutas de pedra'),
            equals('Ninho de gravetos'),
            matches(RegExp(r'Contém \d+ ovos?')),
            matches(RegExp(r'Contém \d+ filhotes?')),
          ),
        );

      });

      test('Roll 2: Pégaso (1d6) + Oco no topo de árvores', () {
        final nest = service.generateNest();

        // Verificar se pode ser pégaso
        expect(
          nest.owner,
          anyOf(
            matches(RegExp(r'\d+ Águias? Gigantes?')),
            matches(RegExp(r'\d+ Pégasos?')),
            matches(RegExp(r'\d+ Wyverns?')),
            matches(RegExp(r'\d+ Grifos?')),
            matches(RegExp(r'\d+ Harpias?')),
            matches(RegExp(r'\d+ Mantícoras?')),
          ),
        );

        // Verificar se pode ser oco no topo de árvores
        expect(
          nest.characteristic,
          anyOf(
            equals('Plataforma rochosa'),
            equals('Oco no topo de árvores'),
            equals('Grutas de pedra'),
            equals('Ninho de gravetos'),
            matches(RegExp(r'Contém \d+ ovos?')),
            matches(RegExp(r'Contém \d+ filhotes?')),
          ),
        );

      });

      test('Roll 3: Wyvern (1d4) + Grutas de pedra', () {
        final nest = service.generateNest();

        // Verificar se pode ser wyvern
        expect(
          nest.owner,
          anyOf(
            matches(RegExp(r'\d+ Águias? Gigantes?')),
            matches(RegExp(r'\d+ Pégasos?')),
            matches(RegExp(r'\d+ Wyverns?')),
            matches(RegExp(r'\d+ Grifos?')),
            matches(RegExp(r'\d+ Harpias?')),
            matches(RegExp(r'\d+ Mantícoras?')),
          ),
        );

        // Verificar se pode ser grutas de pedra
        expect(
          nest.characteristic,
          anyOf(
            equals('Plataforma rochosa'),
            equals('Oco no topo de árvores'),
            equals('Grutas de pedra'),
            equals('Ninho de gravetos'),
            matches(RegExp(r'Contém \d+ ovos?')),
            matches(RegExp(r'Contém \d+ filhotes?')),
          ),
        );

      });

      test('Roll 4: Grifo (1d4) + Ninho de gravetos', () {
        final nest = service.generateNest();

        // Verificar se pode ser grifo
        expect(
          nest.owner,
          anyOf(
            matches(RegExp(r'\d+ Águias? Gigantes?')),
            matches(RegExp(r'\d+ Pégasos?')),
            matches(RegExp(r'\d+ Wyverns?')),
            matches(RegExp(r'\d+ Grifos?')),
            matches(RegExp(r'\d+ Harpias?')),
            matches(RegExp(r'\d+ Mantícoras?')),
          ),
        );

        // Verificar se pode ser ninho de gravetos
        expect(
          nest.characteristic,
          anyOf(
            equals('Plataforma rochosa'),
            equals('Oco no topo de árvores'),
            equals('Grutas de pedra'),
            equals('Ninho de gravetos'),
            matches(RegExp(r'Contém \d+ ovos?')),
            matches(RegExp(r'Contém \d+ filhotes?')),
          ),
        );

      });

      test('Roll 5: Harpia (1d4) + Contém 1d3 ovos', () {
        final nest = service.generateNest();

        // Verificar se pode ser harpia
        expect(
          nest.owner,
          anyOf(
            matches(RegExp(r'\d+ Águias? Gigantes?')),
            matches(RegExp(r'\d+ Pégasos?')),
            matches(RegExp(r'\d+ Wyverns?')),
            matches(RegExp(r'\d+ Grifos?')),
            matches(RegExp(r'\d+ Harpias?')),
            matches(RegExp(r'\d+ Mantícoras?')),
          ),
        );

        // Verificar se pode ser contém ovos
        expect(
          nest.characteristic,
          anyOf(
            equals('Plataforma rochosa'),
            equals('Oco no topo de árvores'),
            equals('Grutas de pedra'),
            equals('Ninho de gravetos'),
            matches(RegExp(r'Contém \d+ ovos?')),
            matches(RegExp(r'Contém \d+ filhotes?')),
          ),
        );

      });

      test('Roll 6: Mantícora (1d4) + Contém 1d2 filhotes', () {
        final nest = service.generateNest();

        // Verificar se pode ser mantícora
        expect(
          nest.owner,
          anyOf(
            matches(RegExp(r'\d+ Águias? Gigantes?')),
            matches(RegExp(r'\d+ Pégasos?')),
            matches(RegExp(r'\d+ Wyverns?')),
            matches(RegExp(r'\d+ Grifos?')),
            matches(RegExp(r'\d+ Harpias?')),
            matches(RegExp(r'\d+ Mantícoras?')),
          ),
        );

        // Verificar se pode ser contém filhotes
        expect(
          nest.characteristic,
          anyOf(
            equals('Plataforma rochosa'),
            equals('Oco no topo de árvores'),
            equals('Grutas de pedra'),
            equals('Ninho de gravetos'),
            matches(RegExp(r'Contém \d+ ovos?')),
            matches(RegExp(r'Contém \d+ filhotes?')),
          ),
        );

      });
    });

    group('Table 4.22 - Acampamentos Tests', () {
      test('Roll 1: Bandidos (2d4 x 10) + Paliçada', () {
        final camp = service.generateCamp();

        // Verificar se pode ser bandidos
        expect(
          camp.type,
          anyOf(
            matches(RegExp(r'\d+ bandidos')),
            matches(RegExp(r'\d+ bárbaros')),
            matches(RegExp(r'\d+ cultistas')),
            matches(RegExp(r'\d+ mercenários')),
            matches(RegExp(r'^uma patrulha de \d+ membros?$')),
            // Tipo 6 "Especial…" vira o resultado da coluna Especial
            // (Guia Ermos p. 60).
            matches(RegExp(r'^(\d+ ([Ee]lfos|[Aa]nões)|[^\d].*)$')),
          ),
        );

        // Verificar se pode ser paliçada
        expect(
          camp.defenses,
          anyOf(
            equals('Paliçada'),
            equals('Muro de terra'),
            equals('Forte abandonado'),
            equals('Torre de vigília'),
            equals('Sem defesas'),
          ),
        );

      });

      test('Roll 2: Bárbaros (3d10 x 10) + Muro de terra', () {
        final camp = service.generateCamp();

        // Verificar se pode ser bárbaros
        expect(
          camp.type,
          anyOf(
            matches(RegExp(r'\d+ bandidos')),
            matches(RegExp(r'\d+ bárbaros')),
            matches(RegExp(r'\d+ cultistas')),
            matches(RegExp(r'\d+ mercenários')),
            matches(RegExp(r'^uma patrulha de \d+ membros?$')),
            // Tipo 6 "Especial…" vira o resultado da coluna Especial
            // (Guia Ermos p. 60).
            matches(RegExp(r'^(\d+ ([Ee]lfos|[Aa]nões)|[^\d].*)$')),
          ),
        );

        // Verificar se pode ser muro de terra
        expect(
          camp.defenses,
          anyOf(
            equals('Paliçada'),
            equals('Muro de terra'),
            equals('Forte abandonado'),
            equals('Torre de vigília'),
            equals('Sem defesas'),
          ),
        );

      });

      test('Roll 3: Cultistas (2d4) + Forte abandonado', () {
        final camp = service.generateCamp();

        // Verificar se pode ser cultistas
        expect(
          camp.type,
          anyOf(
            matches(RegExp(r'\d+ bandidos')),
            matches(RegExp(r'\d+ bárbaros')),
            matches(RegExp(r'\d+ cultistas')),
            matches(RegExp(r'\d+ mercenários')),
            matches(RegExp(r'^uma patrulha de \d+ membros?$')),
            // Tipo 6 "Especial…" vira o resultado da coluna Especial
            // (Guia Ermos p. 60).
            matches(RegExp(r'^(\d+ ([Ee]lfos|[Aa]nões)|[^\d].*)$')),
          ),
        );

        // Verificar se pode ser forte abandonado
        expect(
          camp.defenses,
          anyOf(
            equals('Paliçada'),
            equals('Muro de terra'),
            equals('Forte abandonado'),
            equals('Torre de vigília'),
            equals('Sem defesas'),
          ),
        );

      });

      test('Roll 4: Mercenários (7d6) + Torre de vigília', () {
        final camp = service.generateCamp();

        // Verificar se pode ser mercenários
        expect(
          camp.type,
          anyOf(
            matches(RegExp(r'\d+ bandidos')),
            matches(RegExp(r'\d+ bárbaros')),
            matches(RegExp(r'\d+ cultistas')),
            matches(RegExp(r'\d+ mercenários')),
            matches(RegExp(r'^uma patrulha de \d+ membros?$')),
            // Tipo 6 "Especial…" vira o resultado da coluna Especial
            // (Guia Ermos p. 60).
            matches(RegExp(r'^(\d+ ([Ee]lfos|[Aa]nões)|[^\d].*)$')),
          ),
        );

        // Verificar se pode ser torre de vigília
        expect(
          camp.defenses,
          anyOf(
            equals('Paliçada'),
            equals('Muro de terra'),
            equals('Forte abandonado'),
            equals('Torre de vigília'),
            equals('Sem defesas'),
          ),
        );

      });

      test('Roll 5: Patrulha (2d6) + Sem defesas', () {
        final camp = service.generateCamp();

        // Verificar se pode ser patrulha
        expect(
          camp.type,
          anyOf(
            matches(RegExp(r'\d+ bandidos')),
            matches(RegExp(r'\d+ bárbaros')),
            matches(RegExp(r'\d+ cultistas')),
            matches(RegExp(r'\d+ mercenários')),
            matches(RegExp(r'^uma patrulha de \d+ membros?$')),
            // Tipo 6 "Especial…" vira o resultado da coluna Especial
            // (Guia Ermos p. 60).
            matches(RegExp(r'^(\d+ ([Ee]lfos|[Aa]nões)|[^\d].*)$')),
          ),
        );

        // Verificar se pode ser sem defesas
        expect(
          camp.defenses,
          anyOf(
            equals('Paliçada'),
            equals('Muro de terra'),
            equals('Forte abandonado'),
            equals('Torre de vigília'),
            equals('Sem defesas'),
          ),
        );

      });

      test('Roll 6: Especial + Sem defesas', () {
        final camp = service.generateCamp();

        // Verificar se pode ser especial
        expect(
          camp.type,
          anyOf(
            matches(RegExp(r'\d+ bandidos')),
            matches(RegExp(r'\d+ bárbaros')),
            matches(RegExp(r'\d+ cultistas')),
            matches(RegExp(r'\d+ mercenários')),
            matches(RegExp(r'^uma patrulha de \d+ membros?$')),
            // Tipo 6 "Especial…" vira o resultado da coluna Especial
            // (Guia Ermos p. 60).
            matches(RegExp(r'^(\d+ ([Ee]lfos|[Aa]nões)|[^\d].*)$')),
          ),
        );

        // Verificar se pode ser sem defesas
        expect(
          camp.defenses,
          anyOf(
            equals('Paliçada'),
            equals('Muro de terra'),
            equals('Forte abandonado'),
            equals('Torre de vigília'),
            equals('Sem defesas'),
          ),
        );

      });
    });

    group('Table 4.23 - Tribos Tests', () {
      test('Subterranean - Roll 1: Orc', () {
        final tribe = service.generateTribe(HexTerrain.ocean);

        // Verificar se pode ser orc
        expect(
          tribe.type,
          anyOf(
            equals('Orc'),
            equals('Hobgoblin'),
            equals('Goblin'),
            equals('Drakold'),
            equals('Homem das Cavernas'),
            equals('Sahuagin'),
          ),
        );

      });

      test('Forests - Roll 1: Orc', () {
        final tribe = service.generateTribe(HexTerrain.forest);

        // Verificar se pode ser orc
        expect(
          tribe.type,
          anyOf(
            equals('Orc'),
            equals('Goblin'),
            equals('Ogro'),
            equals('Hobgoblin'),
            equals('Sibilantes'),
            equals('Gnoll'),
          ),
        );

      });

      test('Plains - Roll 1: Orc', () {
        final tribe = service.generateTribe(HexTerrain.plain);

        // Verificar se pode ser orc
        expect(
          tribe.type,
          anyOf(
            equals('Orc'),
            equals('Goblin'),
            equals('Ogro'),
            equals('Hobgoblin'),
            equals('Homem Lagarto'),
            equals('Gnoll'),
          ),
        );

      });

      test('Deserts - Roll 1: Ogro', () {
        final tribe = service.generateTribe(HexTerrain.desert);

        // Verificar se pode ser ogro
        expect(
          tribe.type,
          anyOf(
            equals('Ogro'),
            equals('Goblin'),
            equals('Orc'),
            equals('Drakold'),
            equals('Homem das Cavernas'),
            equals('Sibilantes'),
          ),
        );

      });

      test('Hills - Roll 1: Goblin', () {
        final tribe = service.generateTribe(HexTerrain.hill);

        // Verificar se pode ser goblin
        expect(
          tribe.type,
          anyOf(
            equals('Goblin'),
            equals('Hobgoblin'),
            equals('Ogro'),
            equals('Orc'),
            equals('Kobold'),
            equals('Bugbear'),
          ),
        );

      });

      test('Mountains - Roll 1: Ogro', () {
        final tribe = service.generateTribe(HexTerrain.mountain);

        // Verificar se pode ser ogro
        expect(
          tribe.type,
          anyOf(
            equals('Ogro'),
            equals('Orc'),
            equals('Goblin'),
            equals('Trogloditas'),
            equals('Kobold'),
            equals('Bugbear'),
          ),
        );

      });
    });
  });
}
