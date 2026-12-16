import 'package:flutter_test/flutter_test.dart';

import 'package:dungeon_forge/services/solo_dragon/solo_dragon_service.dart';

RumorBoard _board() => RumorBoard.fromRumors(const [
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

SoloRoom _roomOfType(String type) => SoloRoom(
  type: type,
  doors: '',
  content: '',
  trap: '',
  encounter: '',
  treasure: '',
  roomTypeRoll: 7,
  doorsRoll: 13,
  contentTriggeredFromDoors: false,
  trapTriggeredFromContent: false,
  encounterTriggeredFromTrap: false,
  treasureTriggeredFromContent: false,
);

void main() {
  group('@test solo dragon investigation (LB2 p.166)', () {
    test('investigation has 1-2 in 1d6 chance', () {
      final service = SoloDragonService.withSeed(42);
      int hits = 0;
      for (int i = 0; i < 6000; i++) {
        if (service.rollInvestigationFound()) hits++;
      }
      final ratio = hits / 6000.0;
      expect(ratio, greaterThan(0.25));
      expect(ratio, lessThan(0.42));
    });

    test(
      'column and row dice: 1-2/3-4/5-6 → A/B/C and 1/2/3 (LB2 p.161, p.166)',
      () {
        expect([1, 2, 3, 4, 5, 6].map(SoloDragonService.columnForD6), [
          ColumnId.a,
          ColumnId.a,
          ColumnId.b,
          ColumnId.b,
          ColumnId.c,
          ColumnId.c,
        ]);
        expect([1, 2, 3, 4, 5, 6].map(SoloDragonService.rowForD6), [
          0,
          0,
          1,
          1,
          2,
          2,
        ]);
      },
    );

    test('test roll 3-6 finds nothing and eliminates nothing', () {
      final board = _board();
      final r = SoloDragonService.scripted([3]).investigate(board);
      expect(r.found, isFalse);
      expect(r.eliminated, isNull);
      for (final c in ColumnId.values) {
        expect(board.remainingCount(c), 3);
      }
    });

    test('clue is the section rolled when available', () {
      final r = SoloDragonService.scripted([1, 5, 4]).investigate(_board());
      expect(r.target, const RumorCell(ColumnId.c, 1));
      expect(r.eliminated, const RumorCell(ColumnId.c, 1));
      expect(r.eliminatedText, 'armadura');
      expect(r.migrated, isFalse);
    });

    // Exemplo do livro (LB2 p.166): coluna 5 (C), linha 4 (2ª); C2 já tinha
    // sido descartado, então o eliminado é C3 (líder religioso).
    test('book example: C2 already gone → clue is C3 "líder religioso"', () {
      final board = _board()..eliminateRow(1);
      final r = SoloDragonService.scripted([2, 5, 4]).investigate(board);
      expect(r.target, const RumorCell(ColumnId.c, 1));
      expect(r.eliminated, const RumorCell(ColumnId.c, 2));
      expect(r.migrated, isTrue);
      expect(r.eliminatedText, 'líder religioso');
    });

    // LB2 p.166: "Ao adentrar em um cômodo do tipo Câmara, não importando
    // qual tipo seja".
    test('every kind of Câmara is investigated, case-insensitive', () {
      expect(SoloDragonService.isChamber('Câmara padrão'), isTrue);
      expect(SoloDragonService.isChamber('Câmara estreita'), isTrue);
      expect(
        SoloDragonService.isChamber('Grande câmara com pilastras e estátuas'),
        isTrue,
      );
      expect(SoloDragonService.isChamber('Corredor reto'), isFalse);
      expect(SoloDragonService.isChamber('Escada que sobe'), isFalse);
    });

    test('investigateRoom: chambers once, other rooms never', () {
      final board = _board();
      final svc = SoloDragonService.scripted([1, 1, 1]);
      final big = _roomOfType('Grande câmara com pilastras e estátuas');
      final done = svc.investigateRoom(big, board);
      expect(done!.investigation!.eliminated, const RumorCell(ColumnId.a, 0));
      expect(svc.investigateRoom(done, board), isNull); // já investigada
      expect(svc.investigateRoom(_roomOfType('Corredor reto'), board), isNull);
    });
  });
}
