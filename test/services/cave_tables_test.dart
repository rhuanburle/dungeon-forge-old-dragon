import 'package:test/test.dart';
import 'package:dungeon_forge/services/exploration_service.dart';
import 'package:dungeon_forge/models/exploration.dart';

void main() {
  group('Cave Tables Tests', () {
    late ExplorationService service;

    setUp(() {
      service = ExplorationService();
    });

    group('Table 4.16 - Cavernas', () {
      test('should generate cave with correct entry types', () {
        final cave = service.generateCave();

        expect(
          cave.entry,
          anyOf(
            'Buraco no chão',
            'Fissura numa grande rocha',
            'Abertura em arco',
            'Abertura estreita sob rocha',
            'Por cima de um grupo de pedras',
            'No fundo de um vau',
          ),
        );

        print('Cave Entry: ${cave.entry}');
      });

      test('should generate cave with correct inhabitant types', () {
        final cave = service.generateCave();

        expect(
          cave.inhabitant,
          anyOf(
            matches(RegExp(r'^\d+ Fungos? Pigmeus?$')),
            matches(RegExp(r'^\d+ Aranhas? Negras? Gigantes?$')),
            matches(RegExp(r'^\d+ Ursos? Pardos?$')),
            matches(RegExp(r'^\d+ Ursos?-Corujas?$')),
            matches(RegExp(r'^\d+ Ettins?$')),
            matches(RegExp(r'^\d+ (Dragão|Dragões)$')),
          ),
        );

        print('Cave Inhabitant: ${cave.inhabitant}');
      });

      test('should follow table 4.16 structure correctly', () {
        // Testar múltiplas vezes para verificar a estrutura
        for (int i = 0; i < 10; i++) {
          final cave = service.generateCave();

          expect(cave.entry, isNotEmpty);
          expect(cave.inhabitant, isNotEmpty);
          expect(cave.description, isNotEmpty);

          // Verificar se a descrição contém os números resolvidos
          expect(cave.description, matches(RegExp(r'\d+ ')));
        }

        print('✅ All cave structures follow table 4.16 correctly!');
      });
    });

    group('Table 4.17 - Detalhando Cavernas', () {
      test('should generate chamber details for cave', () {
        final cave = service.generateCave();

        expect(cave.chamberDetails, isNotNull);
        expect(cave.chamberDetails!, isNotEmpty);

        print('Chamber Details:');
        print(cave.chamberDetails);
      });

      test('should have correct chamber types', () {
        final cave = service.generateCave();
        final chamberDetails = cave.chamberDetails!;

        expect(
          chamberDetails,
          anyOf(
            contains('Câmara larga'),
            contains('Câmara pequena'),
            contains('Corredor em curva para a esquerda'),
            contains('Corredor em curva para a direita'),
            contains('Túnel estreito'),
            contains('Túnel baixo'),
          ),
        );
      });

      test('should have correct chamber contents', () {
        final cave = service.generateCave();
        final chamberDetails = cave.chamberDetails!;

        // Verificar se contém pelo menos um dos conteúdos válidos
        final hasValidContent =
            chamberDetails.contains('Câmara vazia') ||
            chamberDetails.contains('Encontro no subterrâneo') ||
            chamberDetails.contains('Sem saída') ||
            chamberDetails.contains('Fosso para baixo') ||
            chamberDetails.contains('Túnel para cima') ||
            chamberDetails.contains('Relíquias') ||
            chamberDetails.contains('Riacho subterrâneo') ||
            chamberDetails.contains('Lago subterrâneo') ||
            chamberDetails.contains('Encruzilhada');

        expect(hasValidContent, isTrue);
      });

      // Guia Ermos p. 58: a coluna Especial vem do Conteúdo 1.
      test('should have correct chamber specials', () {
        for (var roll = 1; roll <= 6; roll++) {
          final cave = service.generateCaveWithDetailedRolls(1, 1, 1, roll);
          final chamberDetails = cave.chamberDetails!;

          expect(
            chamberDetails,
            anyOf(
              contains('Fosso para baixo'),
              contains('Túnel para cima'),
              contains('Relíquias'),
              contains('Riacho subterrâneo'),
              contains('Lago subterrâneo'),
              contains('Encruzilhada'),
            ),
          );
        }
      });

      // Guia Ermos p. 56: "vá abrindo novas câmaras até todas as direções
      // estarem fechadas por um resultado Sem Saída".
      test('opens chambers until every direction ends in Sem saída', () {
        for (var i = 0; i < 50; i++) {
          final cave = service.generateCave();
          expect(cave.chambers, isNotEmpty);
          final deadEnds = cave.chambers
              .where((c) => c.contains('Sem saída'))
              .length;
          final newDirections = cave.chambers.fold<int>(0, (sum, c) {
            final m = RegExp(r'Encruzilhada para (\d+) nova').firstMatch(c);
            return sum + (m == null ? 0 : int.parse(m.group(1)!));
          });
          final stillOpen = cave.chambers.last.startsWith('• Ainda há');
          if (!stillOpen) {
            expect(deadEnds, equals(1 + newDirections));
          } else {
            expect(cave.chambers.length, 21);
          }
        }
      });

      test('should resolve all dice rolls in chamber details', () {
        final cave = service.generateCave();
        final chamberDetails = cave.chamberDetails!;

        // Verificar se não há strings de rolagem não resolvidas
        expect(chamberDetails, isNot(matches(RegExp(r'\d+d\d+'))));

        print('✅ All dice rolls resolved in chamber details!');
      });
    });

    group('Integration Test', () {
      test('should generate complete cave with chamber details', () {
        final cave = service.generateCave();

        expect(cave, isA<Cave>());
        expect(cave.entry, isNotEmpty);
        expect(cave.inhabitant, isNotEmpty);
        expect(cave.description, isNotEmpty);
        expect(cave.chamberDetails, isNotNull);
        expect(cave.chamberDetails!, isNotEmpty);

        print('Complete Cave:');
        print('Entry: ${cave.entry}');
        print('Inhabitant: ${cave.inhabitant}');
        print('Description: ${cave.description}');
        print('Chamber Details:');
        print(cave.chamberDetails!);
      });
    });
  });
}
