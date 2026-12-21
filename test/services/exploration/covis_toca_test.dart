import 'package:dungeon_forge/services/exploration_service.dart';
import 'package:dungeon_forge/utils/dice_roller.dart';
import 'package:test/test.dart';

/// Tocas: Tabelas 4.18 a 4.20 (Guia Ermos p. 58-59).
void main() {
  final sementes = [
    for (var s = 1; s <= 30; s++)
      ExplorationService(dados: DiceRoller.withSeed(s)),
  ];

  test('4.18: entrada, com as medidas roladas', () {
    final entradas = [
      r'Fenda Profunda no solo com \d+ metros de diâmetro e \d+ metros de profundidade',
      r'Fenda Rasa no solo com \d+ metros de diâmetro e \d+ metros de profundidade',
      r'Colmeia Gigante em fenda na rocha com \d+ células hexagonais',
      r'Colmeia Gigante em túnel escavado com \d+ células hexagonais',
      r'Toca Escavada na terra com \d+ metros de diâmetro e \d+ metros de profundidade',
      r'Formigueiro Gigante com \d+ metros de altura',
    ];
    for (final s in sementes) {
      for (var roll = 1; roll <= 6; roll++) {
        expect(
          s.generateBurrowWithRoll(roll, 1, 1).entry,
          matches(RegExp(entradas[roll - 1])),
        );
      }
    }
  });

  group('4.19: ocupantes, uma coluna por entrada', () {
    // Nomes aceitos (singular|plural) e a faixa da quantidade.
    const colunas = {
      // Fenda Profunda
      1: [
        ('Aranha Caçadora Gigante|Aranhas Caçadoras Gigantes', 1, 2),
        ('Centopeia Gigante|Centopeias Gigantes', 2, 8),
        ('Escorpião Gigante|Escorpiões Gigantes', 1, 6),
        ('Víbora Gigante|Víboras Gigantes', 1, 4),
        ('Aranha Negra Gigante|Aranhas Negras Gigantes', 1, 3),
        ('Lagarto Gigante|Lagartos Gigantes', 1, 3),
      ],
      // Fenda Rasa
      2: [
        ('Aranha Camufladora Gigante|Aranhas Camufladoras Gigantes', 1, 4),
        ('Besouro de Fogo Gigante|Besouros de Fogo Gigantes', 1, 4),
        ('Besouro Bombardeiro Gigante|Besouros Bombardeiros Gigantes', 1, 3),
        ('Centopeia Gigante|Centopeias Gigantes', 2, 8),
        ('Sapo Gigante|Sapos Gigantes', 2, 12),
        ('Rato Gigante|Ratos Gigantes', 2, 16),
      ],
      // Colmeias Gigantes
      3: [
        ('Formiga Gigante|Formigas Gigantes', 1, 6),
        ('Mosca Gigante|Moscas Gigantes', 2, 8),
        ('Vespa Gigante|Vespas Gigantes', 2, 8),
        ('Stirge|Stirges', 1, 4),
        ('Abelhas Assassinas', 2, 8),
        ('Aranha Negra Gigante|Aranhas Negras Gigantes', 1, 3),
      ],
      // Toca Escavada
      5: [
        ('Aranha Peluda Gigante|Aranhas Peludas Gigantes', 1, 2),
        ('Aranha Camufladora Gigante|Aranhas Camufladoras Gigantes', 1, 4),
        ('Centopeia Gigante|Centopeias Gigantes', 2, 8),
        ('Besouro Bombardeiro Gigante|Besouros Bombardeiros Gigantes', 1, 3),
        ('Lagarto Gigante|Lagartos Gigantes', 1, 3),
        ('Rato Gigante|Ratos Gigantes', 2, 16),
      ],
      // Formigueiro Gigante
      6: [
        ('Besouro de Fogo Gigante|Besouros de Fogo Gigantes', 1, 4),
        ('Formiga Gigante|Formigas Gigantes', 1, 6),
        ('Escorpião Gigante|Escorpiões Gigantes', 1, 6),
        ('Aranha Negra Gigante|Aranhas Negras Gigantes', 1, 3),
        ('Aranha Peluda Gigante|Aranhas Peludas Gigantes', 1, 2),
        ('Centopeia Gigante|Centopeias Gigantes', 2, 8),
      ],
    };

    for (final MapEntry(key: entrada, value: linhas) in colunas.entries) {
      test('entrada $entrada', () {
        for (final s in sementes) {
          for (var roll = 1; roll <= 6; roll++) {
            final (nomes, minimo, maximo) = linhas[roll - 1];
            final ocupante = s
                .generateBurrowWithRoll(entrada, roll, 1)
                .occupant;
            final m = RegExp('^(\\d+) ($nomes)\$').firstMatch(ocupante);
            expect(m, isNotNull, reason: ocupante);
            expect(int.parse(m!.group(1)!), inInclusiveRange(minimo, maximo));
          }
        }
      });
    }

    test('as duas colmeias (entradas 3 e 4) usam a mesma coluna', () {
      for (var roll = 1; roll <= 6; roll++) {
        final (nomes, _, _) = colunas[3]![roll - 1];
        expect(
          sementes.first.generateBurrowWithRoll(4, roll, 1).occupant,
          matches(RegExp('^\\d+ ($nomes)\$')),
        );
      }
    });
  });

  group('4.20: tesouros no fundo da toca', () {
    int itens(String tesouro, String rotulo) {
      final m = RegExp('$rotulo: ([^.]+)').firstMatch(tesouro);
      return m == null ? 0 : m.group(1)!.split('; ').length;
    }

    String tesouro(ExplorationService s, int roll) =>
        s.generateBurrowWithRoll(1, 1, roll).treasure;

    test('1: nada', () {
      expect(tesouro(sementes.first, 1), 'Nada encontrado');
    });

    test('2 a 6: relíquias, objetos, ossadas e item mágico já sorteados', () {
      for (final s in sementes) {
        final dois = tesouro(s, 2);
        expect(dois, matches(RegExp(r'^Relíquias?: ')));
        expect(itens(dois, 'Relíquias?'), inInclusiveRange(1, 2));
        expect(dois, isNot(contains('tabela')));

        expect(itens(tesouro(s, 3), 'Relíquias?'), inInclusiveRange(1, 3));

        final quatro = tesouro(s, 4);
        expect(itens(quatro, 'Relíquias?'), inInclusiveRange(1, 2));
        expect(itens(quatro, 'Objetos?'), inInclusiveRange(1, 2));

        final cinco = tesouro(s, 5);
        expect(itens(cinco, 'Relíquias?'), inInclusiveRange(1, 2));
        expect(itens(cinco, 'Objetos?'), inInclusiveRange(1, 2));
        expect(itens(cinco, 'Ossadas'), inInclusiveRange(1, 2));

        final seis = tesouro(s, 6);
        expect(itens(seis, 'Relíquias?'), inInclusiveRange(1, 2));
        expect(seis, contains('Item mágico: '));
      }
    });
  });
}
