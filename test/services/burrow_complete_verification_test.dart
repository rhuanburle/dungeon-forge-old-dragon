import 'package:test/test.dart';
import 'package:dungeon_forge/services/exploration_service.dart';

void main() {
  group('Complete Burrow Tables Verification Tests', () {
    late ExplorationService service;

    setUp(() {
      service = ExplorationService();
    });

    group('Table 4.19 - Complete Ocupantes das Tocas Tests', () {
      group('Fenda Profunda - All Occupants', () {
        test('Roll 1: Aranha Caçadora Gigante (1d2)', () {
          final burrow = service.generateBurrowWithRoll(1, 1, 1);
          expect(
            burrow.occupant,
            matches(
              RegExp(
                r'^\d+ (Aranha Caçadora Gigante|Aranhas Caçadoras Gigantes)$',
              ),
            ),
          );
          final number = int.parse(burrow.occupant.split(' ')[0]);
          expect(number, greaterThanOrEqualTo(1));
          expect(number, lessThanOrEqualTo(2));
        });

        test('Roll 2: Centopeia Gigante (2d4)', () {
          final burrow = service.generateBurrowWithRoll(1, 2, 1);
          expect(
            burrow.occupant,
            matches(RegExp(r'^\d+ (Centopeia Gigante|Centopeias Gigantes)$')),
          );
          final number = int.parse(burrow.occupant.split(' ')[0]);
          expect(number, greaterThanOrEqualTo(2));
          expect(number, lessThanOrEqualTo(8));
        });

        test('Roll 3: Escorpião Gigante (1d6)', () {
          final burrow = service.generateBurrowWithRoll(1, 3, 1);
          expect(
            burrow.occupant,
            matches(RegExp(r'^\d+ (Escorpião Gigante|Escorpiões Gigantes)$')),
          );
          final number = int.parse(burrow.occupant.split(' ')[0]);
          expect(number, greaterThanOrEqualTo(1));
          expect(number, lessThanOrEqualTo(6));
        });

        test('Roll 4: Víbora Gigante (1d4)', () {
          final burrow = service.generateBurrowWithRoll(1, 4, 1);
          expect(
            burrow.occupant,
            matches(RegExp(r'^\d+ (Víbora Gigante|Víboras Gigantes)$')),
          );
          final number = int.parse(burrow.occupant.split(' ')[0]);
          expect(number, greaterThanOrEqualTo(1));
          expect(number, lessThanOrEqualTo(4));
        });

        test('Roll 5: Aranha Negra Gigante (1d3)', () {
          final burrow = service.generateBurrowWithRoll(1, 5, 1);
          expect(
            burrow.occupant,
            matches(
              RegExp(r'^\d+ (Aranha Negra Gigante|Aranhas Negras Gigantes)$'),
            ),
          );
          final number = int.parse(burrow.occupant.split(' ')[0]);
          expect(number, greaterThanOrEqualTo(1));
          expect(number, lessThanOrEqualTo(3));
        });

        test('Roll 6: Lagarto Gigante (1d3)', () {
          final burrow = service.generateBurrowWithRoll(1, 6, 1);
          expect(
            burrow.occupant,
            matches(RegExp(r'^\d+ (Lagarto Gigante|Lagartos Gigantes)$')),
          );
          final number = int.parse(burrow.occupant.split(' ')[0]);
          expect(number, greaterThanOrEqualTo(1));
          expect(number, lessThanOrEqualTo(3));
        });
      });

      group('Fenda Rasa - All Occupants', () {
        test('Roll 1: Aranha Camufladora Gigante (1d4)', () {
          final burrow = service.generateBurrowWithRoll(2, 1, 1);
          expect(
            burrow.occupant,
            matches(
              RegExp(
                r'^\d+ (Aranha Camufladora Gigante|Aranhas Camufladoras Gigantes)$',
              ),
            ),
          );
          final number = int.parse(burrow.occupant.split(' ')[0]);
          expect(number, greaterThanOrEqualTo(1));
          expect(number, lessThanOrEqualTo(4));
        });

        test('Roll 2: Besouro de Fogo Gigante (1d4)', () {
          final burrow = service.generateBurrowWithRoll(2, 2, 1);
          expect(
            burrow.occupant,
            matches(
              RegExp(
                r'^\d+ (Besouro de Fogo Gigante|Besouros de Fogo Gigantes)$',
              ),
            ),
          );
          final number = int.parse(burrow.occupant.split(' ')[0]);
          expect(number, greaterThanOrEqualTo(1));
          expect(number, lessThanOrEqualTo(4));
        });

        test('Roll 3: Besouro Bombardeiro Gigante (1d3)', () {
          final burrow = service.generateBurrowWithRoll(2, 3, 1);
          expect(
            burrow.occupant,
            matches(
              RegExp(
                r'^\d+ (Besouro Bombardeiro Gigante|Besouros Bombardeiros Gigantes)$',
              ),
            ),
          );
          final number = int.parse(burrow.occupant.split(' ')[0]);
          expect(number, greaterThanOrEqualTo(1));
          expect(number, lessThanOrEqualTo(3));
        });

        test('Roll 4: Centopeia Gigante (2d4)', () {
          final burrow = service.generateBurrowWithRoll(2, 4, 1);
          expect(
            burrow.occupant,
            matches(RegExp(r'^\d+ (Centopeia Gigante|Centopeias Gigantes)$')),
          );
          final number = int.parse(burrow.occupant.split(' ')[0]);
          expect(number, greaterThanOrEqualTo(2));
          expect(number, lessThanOrEqualTo(8));
        });

        test('Roll 5: Sapo Gigante (2d6)', () {
          final burrow = service.generateBurrowWithRoll(2, 5, 1);
          expect(
            burrow.occupant,
            matches(RegExp(r'^\d+ (Sapo Gigante|Sapos Gigantes)$')),
          );
          final number = int.parse(burrow.occupant.split(' ')[0]);
          expect(number, greaterThanOrEqualTo(2));
          expect(number, lessThanOrEqualTo(12));
        });

        test('Roll 6: Rato Gigante (2d8)', () {
          final burrow = service.generateBurrowWithRoll(2, 6, 1);
          expect(
            burrow.occupant,
            matches(RegExp(r'^\d+ (Rato Gigante|Ratos Gigantes)$')),
          );
          final number = int.parse(burrow.occupant.split(' ')[0]);
          expect(number, greaterThanOrEqualTo(2));
          expect(number, lessThanOrEqualTo(16));
        });
      });

      group('Colmeias Gigantes - All Occupants', () {
        test('Roll 1: Formiga Gigante (1d6)', () {
          final burrow = service.generateBurrowWithRoll(3, 1, 1);
          expect(
            burrow.occupant,
            matches(RegExp(r'^\d+ (Formiga Gigante|Formigas Gigantes)$')),
          );
          final number = int.parse(burrow.occupant.split(' ')[0]);
          expect(number, greaterThanOrEqualTo(1));
          expect(number, lessThanOrEqualTo(6));
        });

        test('Roll 2: Mosca Gigante (2d4)', () {
          final burrow = service.generateBurrowWithRoll(3, 2, 1);
          expect(
            burrow.occupant,
            matches(RegExp(r'^\d+ (Mosca Gigante|Moscas Gigantes)$')),
          );
          final number = int.parse(burrow.occupant.split(' ')[0]);
          expect(number, greaterThanOrEqualTo(2));
          expect(number, lessThanOrEqualTo(8));
        });

        test('Roll 3: Vespa Gigante (2d4)', () {
          final burrow = service.generateBurrowWithRoll(3, 3, 1);
          expect(
            burrow.occupant,
            matches(RegExp(r'^\d+ (Vespa Gigante|Vespas Gigantes)$')),
          );
          final number = int.parse(burrow.occupant.split(' ')[0]);
          expect(number, greaterThanOrEqualTo(2));
          expect(number, lessThanOrEqualTo(8));
        });

        test('Roll 4: Stirge (1d4)', () {
          final burrow = service.generateBurrowWithRoll(3, 4, 1);
          expect(burrow.occupant, matches(RegExp(r'^\d+ (Stirge|Stirges)$')));
          final number = int.parse(burrow.occupant.split(' ')[0]);
          expect(number, greaterThanOrEqualTo(1));
          expect(number, lessThanOrEqualTo(4));
        });

        test('Roll 5: Abelhas Assassinas (2d4)', () {
          final burrow = service.generateBurrowWithRoll(3, 5, 1);
          expect(
            burrow.occupant,
            matches(RegExp(r'^\d+ (Abelhas Assassinas)$')),
          );
          final number = int.parse(burrow.occupant.split(' ')[0]);
          expect(number, greaterThanOrEqualTo(2));
          expect(number, lessThanOrEqualTo(8));
        });

        test('Roll 6: Aranha Negra Gigante (1d3)', () {
          final burrow = service.generateBurrowWithRoll(3, 6, 1);
          expect(
            burrow.occupant,
            matches(
              RegExp(r'^\d+ (Aranha Negra Gigante|Aranhas Negras Gigantes)$'),
            ),
          );
          final number = int.parse(burrow.occupant.split(' ')[0]);
          expect(number, greaterThanOrEqualTo(1));
          expect(number, lessThanOrEqualTo(3));
        });
      });

      group('Toca Escavada - All Occupants', () {
        test('Roll 1: Aranha Peluda Gigante (1d2)', () {
          final burrow = service.generateBurrowWithRoll(5, 1, 1);
          expect(
            burrow.occupant,
            matches(
              RegExp(r'^\d+ (Aranha Peluda Gigante|Aranhas Peludas Gigantes)$'),
            ),
          );
          final number = int.parse(burrow.occupant.split(' ')[0]);
          expect(number, greaterThanOrEqualTo(1));
          expect(number, lessThanOrEqualTo(2));
        });

        test('Roll 2: Aranha Camufladora Gigante (1d4)', () {
          final burrow = service.generateBurrowWithRoll(5, 2, 1);
          expect(
            burrow.occupant,
            matches(
              RegExp(
                r'^\d+ (Aranha Camufladora Gigante|Aranhas Camufladoras Gigantes)$',
              ),
            ),
          );
          final number = int.parse(burrow.occupant.split(' ')[0]);
          expect(number, greaterThanOrEqualTo(1));
          expect(number, lessThanOrEqualTo(4));
        });

        test('Roll 3: Centopeia Gigante (2d4)', () {
          final burrow = service.generateBurrowWithRoll(5, 3, 1);
          expect(
            burrow.occupant,
            matches(RegExp(r'^\d+ (Centopeia Gigante|Centopeias Gigantes)$')),
          );
          final number = int.parse(burrow.occupant.split(' ')[0]);
          expect(number, greaterThanOrEqualTo(2));
          expect(number, lessThanOrEqualTo(8));
        });

        test('Roll 4: Besouro Bombardeiro Gigante (1d3)', () {
          final burrow = service.generateBurrowWithRoll(5, 4, 1);
          expect(
            burrow.occupant,
            matches(
              RegExp(
                r'^\d+ (Besouro Bombardeiro Gigante|Besouros Bombardeiros Gigantes)$',
              ),
            ),
          );
          final number = int.parse(burrow.occupant.split(' ')[0]);
          expect(number, greaterThanOrEqualTo(1));
          expect(number, lessThanOrEqualTo(3));
        });

        test('Roll 5: Lagarto Gigante (1d3)', () {
          final burrow = service.generateBurrowWithRoll(5, 5, 1);
          expect(
            burrow.occupant,
            matches(RegExp(r'^\d+ (Lagarto Gigante|Lagartos Gigantes)$')),
          );
          final number = int.parse(burrow.occupant.split(' ')[0]);
          expect(number, greaterThanOrEqualTo(1));
          expect(number, lessThanOrEqualTo(3));
        });

        test('Roll 6: Rato Gigante (2d8)', () {
          final burrow = service.generateBurrowWithRoll(5, 6, 1);
          expect(
            burrow.occupant,
            matches(RegExp(r'^\d+ (Rato Gigante|Ratos Gigantes)$')),
          );
          final number = int.parse(burrow.occupant.split(' ')[0]);
          expect(number, greaterThanOrEqualTo(2));
          expect(number, lessThanOrEqualTo(16));
        });
      });

      group('Formigueiro Gigante - All Occupants', () {
        test('Roll 1: Besouro de Fogo Gigante (1d4)', () {
          final burrow = service.generateBurrowWithRoll(6, 1, 1);
          expect(
            burrow.occupant,
            matches(
              RegExp(
                r'^\d+ (Besouro de Fogo Gigante|Besouros de Fogo Gigantes)$',
              ),
            ),
          );
          final number = int.parse(burrow.occupant.split(' ')[0]);
          expect(number, greaterThanOrEqualTo(1));
          expect(number, lessThanOrEqualTo(4));
        });

        test('Roll 2: Formiga Gigante (1d6)', () {
          final burrow = service.generateBurrowWithRoll(6, 2, 1);
          expect(
            burrow.occupant,
            matches(RegExp(r'^\d+ (Formiga Gigante|Formigas Gigantes)$')),
          );
          final number = int.parse(burrow.occupant.split(' ')[0]);
          expect(number, greaterThanOrEqualTo(1));
          expect(number, lessThanOrEqualTo(6));
        });

        test('Roll 3: Escorpião Gigante (1d6)', () {
          final burrow = service.generateBurrowWithRoll(6, 3, 1);
          expect(
            burrow.occupant,
            matches(RegExp(r'^\d+ (Escorpião Gigante|Escorpiões Gigantes)$')),
          );
          final number = int.parse(burrow.occupant.split(' ')[0]);
          expect(number, greaterThanOrEqualTo(1));
          expect(number, lessThanOrEqualTo(6));
        });

        test('Roll 4: Aranha Negra Gigante (1d3)', () {
          final burrow = service.generateBurrowWithRoll(6, 4, 1);
          expect(
            burrow.occupant,
            matches(
              RegExp(r'^\d+ (Aranha Negra Gigante|Aranhas Negras Gigantes)$'),
            ),
          );
          final number = int.parse(burrow.occupant.split(' ')[0]);
          expect(number, greaterThanOrEqualTo(1));
          expect(number, lessThanOrEqualTo(3));
        });

        test('Roll 5: Aranha Peluda Gigante (1d2)', () {
          final burrow = service.generateBurrowWithRoll(6, 5, 1);
          expect(
            burrow.occupant,
            matches(
              RegExp(r'^\d+ (Aranha Peluda Gigante|Aranhas Peludas Gigantes)$'),
            ),
          );
          final number = int.parse(burrow.occupant.split(' ')[0]);
          expect(number, greaterThanOrEqualTo(1));
          expect(number, lessThanOrEqualTo(2));
        });

        test('Roll 6: Centopeia Gigante (2d4)', () {
          final burrow = service.generateBurrowWithRoll(6, 6, 1);
          expect(
            burrow.occupant,
            matches(RegExp(r'^\d+ (Centopeia Gigante|Centopeias Gigantes)$')),
          );
          final number = int.parse(burrow.occupant.split(' ')[0]);
          expect(number, greaterThanOrEqualTo(2));
          expect(number, lessThanOrEqualTo(8));
        });
      });
    });

    // Tabela 4.20 (Guia Ermos p. 58): os achados já vêm rolados nas
    // tabelas 4.6, 4.8, 4.11 e 4.12.
    group('Table 4.20 - Tesouros em Fundo de Tocas Tests', () {
      int itens(String tesouro, String rotulo) {
        final m = RegExp('$rotulo: ([^.]+)').firstMatch(tesouro);
        return m == null ? 0 : m.group(1)!.split('; ').length;
      }

      test('Roll 1: Nada encontrado', () {
        final burrow = service.generateBurrowWithRoll(1, 1, 1);
        expect(burrow.treasure, equals('Nada encontrado'));
      });

      test('Roll 2: 1d2 Relíquias', () {
        for (var i = 0; i < 30; i++) {
          final t = service.generateBurrowWithRoll(1, 1, 2).treasure;
          expect(t, matches(RegExp(r'^Relíquias?: ')));
          expect(itens(t, 'Relíquias?'), inInclusiveRange(1, 2));
          expect(t, isNot(contains('tabela')));
        }
      });

      test('Roll 3: 1d3 Relíquias', () {
        for (var i = 0; i < 30; i++) {
          final t = service.generateBurrowWithRoll(1, 1, 3).treasure;
          expect(itens(t, 'Relíquias?'), inInclusiveRange(1, 3));
        }
      });

      test('Roll 4: 1d2 Relíquias + 1d2 Objetos', () {
        for (var i = 0; i < 30; i++) {
          final t = service.generateBurrowWithRoll(1, 1, 4).treasure;
          expect(itens(t, 'Relíquias?'), inInclusiveRange(1, 2));
          expect(itens(t, 'Objetos?'), inInclusiveRange(1, 2));
        }
      });

      test('Roll 5: 1d2 Relíquias + 1d2 Objetos + 1d2 Ossadas', () {
        for (var i = 0; i < 30; i++) {
          final t = service.generateBurrowWithRoll(1, 1, 5).treasure;
          expect(itens(t, 'Relíquias?'), inInclusiveRange(1, 2));
          expect(itens(t, 'Objetos?'), inInclusiveRange(1, 2));
          expect(itens(t, 'Ossadas'), inInclusiveRange(1, 2));
        }
      });

      test('Roll 6: 1d2 Relíquias + 1 Item Mágico', () {
        for (var i = 0; i < 30; i++) {
          final t = service.generateBurrowWithRoll(1, 1, 6).treasure;
          expect(itens(t, 'Relíquias?'), inInclusiveRange(1, 2));
          expect(t, contains('Item mágico: '));
        }
      });
    });
  });
}
