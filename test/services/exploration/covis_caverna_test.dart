import 'package:dungeon_forge/services/exploration_service.dart';
import 'package:dungeon_forge/utils/dice_roller.dart';
import 'package:test/test.dart';

/// Cavernas: Tabelas 4.16 e 4.17 (Guia Ermos p. 57-58).
void main() {
  final service = ExplorationService();
  final sementes = [
    for (var s = 1; s <= 30; s++)
      ExplorationService(dados: DiceRoller.withSeed(s)),
  ];

  group('4.16: entrada e morador', () {
    const entradas = [
      'Buraco no chão',
      'Fissura numa grande rocha',
      'Abertura em arco',
      'Abertura estreita sob rocha',
      'Por cima de um grupo de pedras',
      'No fundo de um vau',
    ];
    // Morador e o dado da quantidade de cada linha.
    final moradores = [
      (RegExp(r'^(\d+) Fungos? Pigmeus?$'), 10),
      (RegExp(r'^(\d+) Aranhas? Negras? Gigantes?$'), 6),
      (RegExp(r'^(\d+) Ursos? Pardos?$'), 2),
      (RegExp(r'^(\d+) Ursos?-Corujas?$'), 6),
      (RegExp(r'^(\d+) Ettins?$'), 4),
      (RegExp(r'^(1) Dragão$'), 1),
    ];

    for (var roll = 1; roll <= 6; roll++) {
      test('linha $roll', () {
        final (padrao, lados) = moradores[roll - 1];
        for (final s in sementes) {
          final cave = s.generateCaveWithRoll(roll);
          expect(cave.entry, entradas[roll - 1]);
          final m = padrao.firstMatch(cave.inhabitant);
          expect(m, isNotNull, reason: cave.inhabitant);
          expect(int.parse(m!.group(1)!), inInclusiveRange(1, lados));
        }
      });
    }

    test('a caverna sorteada usa uma das linhas', () {
      for (final s in sementes) {
        final cave = s.generateCave();
        expect(entradas, contains(cave.entry));
        expect(
          moradores.any((m) => m.$1.hasMatch(cave.inhabitant)),
          isTrue,
          reason: cave.inhabitant,
        );
        expect(cave.description, matches(RegExp(r'\d+ ')));
      }
    });
  });

  group('4.17: detalhando cavernas', () {
    String camara(int tipo, int conteudo, int especial) => service
        .generateCaveWithDetailedRolls(1, tipo, conteudo, especial)
        .chamberDetails!;

    test('coluna Tipo, com as medidas roladas', () {
      final tipos = [
        RegExp(r'Câmara larga \(\d+ x \d+ metros\)'),
        RegExp(r'Câmara pequena \(\d+ x \d+ metros\)'),
        RegExp(
          r'Corredor em curva para a esquerda.*1 metro de diâmetro',
          dotAll: true,
        ),
        RegExp(
          r'Corredor em curva para a direita.*1 metro de diâmetro',
          dotAll: true,
        ),
        RegExp(r'Túnel estreito \(\d+ cm de largura\)'),
        RegExp(r'Túnel baixo \(\d+ cm de altura\)'),
      ];
      for (var roll = 1; roll <= 6; roll++) {
        expect(camara(roll, 2, 1), matches(tipos[roll - 1]));
      }
    });

    test('coluna Conteúdo; 1 manda para a coluna Especial', () {
      expect(camara(1, 1, 1), contains('Fosso para baixo'));
      expect(camara(2, 2, 2), contains('Câmara vazia'));
      expect(camara(3, 3, 3), contains('Câmara vazia'));
      expect(camara(4, 4, 4), contains('Encontro no subterrâneo'));
      for (final roll in [5, 6]) {
        final c = camara(roll, roll, roll);
        expect(c, contains('Sem saída'));
        expect(c, contains('fim da caverna'));
      }
    });

    test('coluna Especial só entra com Conteúdo 1', () {
      final especiais = [
        (
          'Fosso para baixo',
          r'Fosso para baixo \(\d+ metros e \d+ metros de largura\)',
        ),
        (
          'Túnel para cima',
          r'Túnel para cima \(\d+ metros e \d+ metros? de diâmetro\)',
        ),
        ('Relíquias', r'Relíquias: '),
        ('Riacho subterrâneo', r'Riacho subterrâneo \(\d+ metros de largura\)'),
        (
          'Lago subterrâneo',
          r'Lago subterrâneo \(\d+ metros de profundidade\)',
        ),
        (
          'Encruzilhada',
          r'Encruzilhada para (1 nova direção|\d+ novas direções)',
        ),
      ];
      for (var roll = 1; roll <= 6; roll++) {
        final (nome, padrao) = especiais[roll - 1];
        expect(camara(roll, 1, roll), matches(RegExp(padrao)));
        if (roll > 1) expect(camara(roll, roll, roll), isNot(contains(nome)));
      }
      // A relíquia já vem sorteada, sem mandar o mestre para outra tabela.
      expect(camara(3, 1, 3), isNot(contains('tabela')));
    });

    test('abre câmaras até toda direção terminar em Sem saída', () {
      for (final s in sementes) {
        final cave = s.generateCave();
        expect(cave.chambers, isNotEmpty);
        final deadEnds = cave.chambers
            .where((c) => c.contains('Sem saída'))
            .length;
        final newDirections = cave.chambers.fold<int>(0, (sum, c) {
          final m = RegExp(r'Encruzilhada para (\d+) nova').firstMatch(c);
          return sum + (m == null ? 0 : int.parse(m.group(1)!));
        });
        if (cave.chambers.last.startsWith('• Ainda há')) {
          expect(cave.chambers.length, 21);
        } else {
          expect(deadEnds, 1 + newDirections);
        }
      }
    });

    test('nenhum dado fica por rolar', () {
      for (final s in sementes) {
        expect(
          s.generateCave().chamberDetails,
          isNot(matches(RegExp(r'\d+d\d+'))),
        );
      }
    });
  });
}
