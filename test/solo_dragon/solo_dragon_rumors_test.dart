import 'package:flutter_test/flutter_test.dart';

import 'package:dungeon_forge/services/solo_dragon/solo_dragon_service.dart';

RumorBoard _freshBoard() => RumorBoard.fromRumors(const [
  RumorEntry(
    createdBy: 'um antigo vilão',
    purpose: 'esconder',
    target: 'opositor',
  ),
  RumorEntry(createdBy: 'cultista', purpose: 'liberar', target: 'armadura'),
  RumorEntry(
    createdBy: 'sacerdote',
    purpose: 'afastar',
    target: 'líder religioso',
  ),
]);

/// Dados de 3 rumores sem trecho repetido: linha 1 toda 11, linha 2 toda
/// 22 e linha 3 toda 33.
const _rumoresDistintos = [
  ...[1, 1, 1, 1, 1, 1],
  ...[2, 2, 2, 2, 2, 2],
  ...[3, 3, 3, 3, 3, 3],
];

void main() {
  group('@test solo dragon rumors', () {
    test('generate three rumors formatted as A5.2 rows', () {
      final service = SoloDragonService.withSeed(123);
      final rumors = service.generateRumors();
      expect(rumors.length, 3);
      for (final r in rumors) {
        expect(r.createdBy, isNotEmpty);
        expect(r.purpose, isNotEmpty);
        expect(r.target, isNotEmpty);
      }
    });

    // LB2 p.159: "obtém os resultados 46, 12 e 64 ... um Antigo Vilão para
    // Esconder ..." — cada coluna vem de uma rolagem d6+d6 própria.
    test('each rumor uses one d6+d6 roll per column (LB2 p.159)', () {
      final service = SoloDragonService.scripted([4, 6, 1, 2, 6, 4]);
      final r = service.rollRumor();
      expect(r.rollA, 46);
      expect(r.rollB, 12);
      expect(r.rollC, 64);
      expect(r.createdBy, 'um Antigo Vilão'); // A de 46
      expect(r.purpose, 'Esconder'); // B de 12
      expect(r.target, 'confraria.'); // C de 64
    });

    test('generateRumors consumes 9 rolls of d6+d6 (18 dados)', () {
      final service = SoloDragonService.scripted(_rumoresDistintos);
      service.generateRumors();
      expect(() => service.rollD6(), throwsStateError);
    });

    test('trecho repetido na mesma coluna é rolado de novo', () {
      // Linha 1: 11, 11, 11. Linha 2: A sai 11 de novo e é rolada outra
      // vez (22); B e C saem 22. Linha 3: 33.
      final service = SoloDragonService.scripted([
        ...[1, 1, 1, 1, 1, 1],
        ...[1, 1, 2, 2, 2, 2, 2, 2],
        ...[3, 3, 3, 3, 3, 3],
      ]);
      final rumores = service.generateRumors();
      expect(() => service.rollD6(), throwsStateError);
      expect(rumores.map((r) => r.rollA), [11, 22, 33]);
      for (final coluna in ColumnId.values) {
        expect(rumores.map((r) => r.textFor(coluna)).toSet(), hasLength(3));
      }
    });

    test('nenhum quadro sorteado repete trecho numa coluna', () {
      final service = SoloDragonService.withSeed(7);
      for (var i = 0; i < 300; i++) {
        final rumores = service.generateRumors();
        for (final coluna in ColumnId.values) {
          expect(rumores.map((r) => r.textFor(coluna)).toSet(), hasLength(3));
        }
      }
    });

    // LB2 p.161, A5.3: resultado 2 ou 12 → 1d6 elimina uma linha.
    test('A5.3 result 2 eliminates the row chosen by 1d6 (LB2 p.161)', () {
      final dice = [
        ..._rumoresDistintos, // rumores
        1, 1, // 2d6 = 2
        3, // 1d6 → 2ª linha
      ];
      final setup = SoloDragonService.scripted(
        dice,
      ).generateDungeonSetupWithRumors();
      expect(setup.typeRoll, 2);
      expect(setup.type, 'Construída');
      expect(setup.entrance, 'No subsolo da fortaleza');
      expect(setup.entranceEliminatedRow, 1);
      for (final c in ColumnId.values) {
        expect(setup.rumorBoard.isEliminated(c, 1), isTrue);
        expect(setup.rumorBoard.isEliminated(c, 0), isFalse);
        expect(setup.rumorBoard.isEliminated(c, 2), isFalse);
      }
    });

    test('A5.3 result 7 eliminates nothing', () {
      final dice = [..._rumoresDistintos, 3, 4];
      final setup = SoloDragonService.scripted(
        dice,
      ).generateDungeonSetupWithRumors();
      expect(setup.typeRoll, 7);
      expect(setup.entrance, 'Escolha Livremente');
      expect(setup.entranceEliminatedRow, isNull);
    });

    test('rumor board starts with nothing eliminated', () {
      final board = _freshBoard();
      for (int i = 0; i < 3; i++) {
        for (final c in ColumnId.values) {
          expect(board.isEliminated(c, i), false);
        }
      }
    });

    // LB2 p.167, "Fazendo uma Descoberta": o único trecho restante numa coluna
    // não pode mais ser eliminado; se for sorteado, migra para o próximo
    // trecho disponível na ordem A1>A2>A3>B1>B2>B3>C1>C2>C3>A1 (p.166).
    test(
      'elimination follows migration rules A1>A2>A3>B1>B2>B3>C1>C2>C3>A1',
      () {
        final board = _freshBoard();

        expect(board.eliminate(ColumnId.a, 0), const RumorCell(ColumnId.a, 0));
        expect(board.eliminate(ColumnId.a, 1), const RumorCell(ColumnId.a, 1));
        expect(board.hasDiscoveryA, isTrue);

        // A3 é descoberta: migra para B1
        expect(board.eliminate(ColumnId.a, 2), const RumorCell(ColumnId.b, 0));
        expect(board.isEliminated(ColumnId.a, 2), isFalse);
        expect(board.isEliminated(ColumnId.b, 0), isTrue);

        // A1 de novo: A1 e A2 eliminados, A3 descoberta, B1 eliminado → B2
        expect(board.eliminate(ColumnId.a, 0), const RumorCell(ColumnId.b, 1));
      },
    );

    // Exemplo do livro (LB2 p.166): C2 já descartado; o sorteio C2 elimina C3.
    test(
      'book example: C2 already eliminated → C3 is eliminated (LB2 p.166)',
      () {
        final board = _freshBoard();
        board.eliminateRow(
          1,
        ); // exemplo da p.162: 2ª linha eliminada na entrada
        final cell = board.eliminate(ColumnId.c, 1);
        expect(cell, const RumorCell(ColumnId.c, 2));
        expect(board.textAt(cell!), 'líder religioso');
        expect(board.hasDiscoveryC, isTrue);
        expect(board.remainingC, 'opositor');
      },
    );

    test('C3 migrates to A1 (LB2 p.166: "Um resultado C3 migra para A1")', () {
      final board = _freshBoard();
      board.eliminate(ColumnId.c, 2);
      expect(board.eliminate(ColumnId.c, 2), const RumorCell(ColumnId.a, 0));
    });

    test('discovery drawn again migrates to next available (LB2 p.167)', () {
      final board = _freshBoard();
      board.eliminateRow(1);
      board.eliminate(ColumnId.c, 2); // C1 vira descoberta
      expect(board.eliminate(ColumnId.c, 0), const RumorCell(ColumnId.a, 0));
    });

    test(
      'mystery revealed when every column has a single section (LB2 p.167)',
      () {
        final board = _freshBoard();
        board.eliminateRow(1);
        expect(board.isFinalMysteryRevealed, isFalse);
        board.eliminate(ColumnId.a, 2);
        board.eliminate(ColumnId.b, 0);
        board.eliminate(ColumnId.c, 2);
        expect(board.isFinalMysteryRevealed, isTrue);
        expect(board.remainingA, 'um antigo vilão');
        expect(board.remainingB, 'afastar');
        expect(board.remainingC, 'opositor');
        // Nada mais pode ser eliminado
        expect(board.eliminate(ColumnId.a, 0), isNull);
      },
    );
  });
}
