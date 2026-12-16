import 'package:flutter_test/flutter_test.dart';

import 'package:dungeon_forge/services/solo_dragon/solo_dragon_service.dart';

// Dados: tipo (2d6), portas (d6,d6), conteúdo (d6,d6), [tesouro], armadilha
// (d6,d6), encontro (d6,d6).
SoloRoom _room(
  List<int> dice, [
  RoomContext ctx = RoomContext.enteringDungeon,
]) {
  final svc = SoloDragonService.scripted(dice);
  final room = svc.generateRoom(ctx);
  expect(() => svc.rollD6(), throwsStateError, reason: 'sobrou dado');
  return room;
}

void main() {
  group('@test solo dragon room generation', () {
    test('random rooms always have type and doors', () {
      final service = SoloDragonService.withSeed(42);
      for (int i = 0; i < 200; i++) {
        final room = service.generateRoom(RoomContext.enteringDungeon);
        expect(room.type, isNotEmpty);
        expect(room.doors, isNotEmpty);
        // Conteúdo só é rolado se a porta for célula colorida (LB2 p.165)
        expect(room.content.isEmpty, room.doorsColor == CellColor.white);
      }
    });

    // LB2 p.162, A5.4, "Saindo de um corredor...", 4 = Escada que sobe
    test('A5.4 leaving corridor, result 4 = "Escada que sobe" (LB2 p.162)', () {
      final room = _room([2, 2, 1, 3], RoomContext.leavingCorridor);
      expect(room.roomTypeRoll, 4);
      expect(room.type, 'Escada que sobe');
    });

    // LB2 p.165: porta em célula branca não rola Conteúdo.
    test('white door cell stops the chain (LB2 p.165)', () {
      final room = _room([3, 4, 1, 3]); // porta 13 (branca)
      expect(room.doorsColor, CellColor.white);
      expect(room.contentTriggeredFromDoors, isFalse);
      expect(room.content, isEmpty);
    });

    // LB2 p.163: armadilha 32 é célula cinza → rola Encontros.
    test('gray trap 32 rolls the encounter column (LB2 p.163)', () {
      final room = _room([3, 4, 1, 1, 1, 3, 3, 2, 1, 1]);
      expect(room.doorsRoll, 11);
      expect(room.contentRoll, 13);
      expect(room.trapRoll, 32);
      expect(room.trap, 'A sala começa a ser inundada de areia');
      expect(room.trapColor, CellColor.gray);
      expect(room.encounterTriggeredFromTrap, isTrue);
      expect(room.encounter, 'Bandidos');
    });

    // LB2 p.165: célula azul → pode haver porta secreta e rola a Armadilha.
    test('blue content cell flags secret door and rolls trap (LB2 p.165)', () {
      final room = _room([
        3,
        4,
        1,
        1,
        3,
        3,
        1,
        2,
      ]); // conteúdo 33 azul, armadilha 12
      expect(room.content, '4 Pilastras organizadas simetricamente');
      expect(room.contentColor, CellColor.blue);
      expect(room.secretDoorPossible, isTrue);
      expect(room.trapTriggeredFromContent, isTrue);
      expect(room.trap, 'Armadilha de urso aprisiona o pé');
      expect(room.encounterTriggeredFromTrap, isFalse);
      expect(room.treasureTriggeredFromContent, isFalse);
    });

    // LB2 p.163-164: "Encontro! Jogue na coluna ao lado!" → rola Encontros.
    test(
      'trap "Encontro! Jogue na coluna ao lado!" rolls encounter (LB2 p.163)',
      () {
        final room = _room([3, 4, 1, 1, 1, 3, 2, 1, 1, 2]);
        expect(room.trap, 'Encontro! Jogue na coluna ao lado!');
        expect(room.trapColor, CellColor.white);
        expect(room.encounterFromTrapText, isTrue);
        expect(room.encounterRoll, 12);
        expect(room.encounter, 'Bugbear');
        expect(room.hasEncounter, isTrue);
      },
    );

    // Exemplo do livro (LB2 p.165): porta 11 (cinza) → conteúdo 15 (amarelo)
    // → tesouro na A5.6, nada encontrado → armadilha 24 (branca) → fim.
    test(
      'book example: door 11 → crypt 15 → treasure → trap 24 (LB2 p.165)',
      () {
        final room = _room([
          3, 4, // tipo 7
          1, 1, // porta 11
          1, 5, // conteúdo 15
          3, // 1d3 caixões: 3 no d6 → 2
          3, 4, // tesouro 2d6 = 7 (sem colunas a checar)
          2, 4, // armadilha 24
        ]);
        expect(room.doors, '1 Porta de madeira apodrecida');
        expect(room.content, 'Uma cripta com 2 caixões de pedra');
        expect(room.contentDice, '1d3: 2');
        expect(room.contentColor, CellColor.yellow);
        expect(room.treasureTriggeredFromContent, isTrue);
        expect(room.treasureRoll, 7);
        expect(room.treasure, 'Nada encontrado');
        expect(room.trap, 'Uma lâmina ceifadora para cortar cabeças');
        expect(room.encounterTriggeredFromTrap, isFalse);
      },
    );

    test('yellow content with treasure found gives readable result', () {
      final room = _room([
        3, 4, 1, 1, 1, 5, // tipo, porta 11, conteúdo 15
        1, // 1d3 caixões: 1 no d6 → 1
        3, 3, // tesouro 6: Peças de Ouro → só a coluna PO
        1, 4, // PO: chance 1 em 1d6 → 1 (sim), 1d6 → 4
        2, 4, // armadilha 24
      ]);
      expect(room.content, 'Uma cripta com 1 caixão de pedra');
      expect(room.treasureResult!.type, 'Peças de Ouro');
      expect(room.treasure, '4 PO');
    });

    test(
      'nextRoomContext uses the A5.4 column of the last room (LB2 p.162)',
      () {
        SoloRoom r(String type) => SoloRoom(
          type: type,
          doors: '',
          content: '',
          trap: '',
          encounter: '',
          treasure: '',
          roomTypeRoll: 7,
          doorsRoll: 11,
          contentTriggeredFromDoors: false,
          trapTriggeredFromContent: false,
          encounterTriggeredFromTrap: false,
          treasureTriggeredFromContent: false,
        );
        expect(
          SoloDragonService.nextRoomContext(null),
          RoomContext.enteringDungeon,
        );
        expect(
          SoloDragonService.nextRoomContext(
            r('Grande câmara com pilastras e estátuas'),
          ),
          RoomContext.leavingChamber,
        );
        expect(
          SoloDragonService.nextRoomContext(r('Corredor largo')),
          RoomContext.leavingCorridor,
        );
        expect(
          SoloDragonService.nextRoomContext(r('Escada que desce')),
          RoomContext.leavingStairs,
        );
      },
    );
  });

  group('@test solo dragon secret doors', () {
    // LB1 p.74: encontrar porta secreta = 1 em 1d6; elfo procurando, 1-2
    test('secret door search is 1 in 1d6, 1-2 for an elf (LB1 p.74)', () {
      expect(SoloDragonService.scripted([1]).searchSecretDoor().found, isTrue);
      expect(SoloDragonService.scripted([2]).searchSecretDoor().found, isFalse);
      expect(
        SoloDragonService.scripted([2]).searchSecretDoor(chanceIn6: 2).found,
        isTrue,
      );
    });

    test(
      'searchSecretDoorInRoom only works on blue-content rooms (LB2 p.165)',
      () {
        final blue = _room([3, 4, 1, 1, 3, 3, 1, 2]);
        final searched = SoloDragonService.scripted([
          1,
        ]).searchSecretDoorInRoom(blue);
        expect(searched.secretDoorSearch!.found, isTrue);

        final white = _room([3, 4, 1, 3]);
        final same = SoloDragonService.scripted(
          [],
        ).searchSecretDoorInRoom(white);
        expect(same.secretDoorSearch, isNull);
      },
    );
  });

  group('@test solo dragon treasure (A5.6, LB2 p.165)', () {
    // Leitura literal da p.165: o 2d6 dá o tipo na 1ª coluna e só a coluna
    // correspondente é rolada.
    test('row 2 (Itens Mágicos) rolls only the magic column', () {
      final t = SoloDragonService.scripted([2]).resolveTreasure(2);
      expect(t.type, 'Itens Mágicos');
      expect(t.checks.map((c) => c.column), ['Itens Mágicos']);
      expect(t.checks.single.chanceIn6, 2);
      expect(t.checks.single.success, isTrue);
      expect(t.summary, isNotEmpty);
      expect(t.summary, isNot(contains('Item mágico')));
    });

    test('row 4 (Gemas) rolls the gem column and values the gem (LB1)', () {
      final t = SoloDragonService.scripted([1]).resolveTreasure(4);
      expect(t.type, 'Gemas');
      expect(t.checks.single.column, 'Gemas');
      expect(t.summary, startsWith('Gema '));
      expect(t.summary, contains('PO)'));
    });

    test('row 3 (Objetos de Arte) gives an art object with value', () {
      final t = SoloDragonService.scripted([2]).resolveTreasure(3);
      expect(t.checks.single.column, 'Objetos de Arte');
      expect(t.summary, contains(' PO'));
    });

    test('row 5 rolls gold and silver with quantities', () {
      final t = SoloDragonService.scripted([
        2, 5, // PO: 2 ≤ 2 → 1d6 = 5
        1, 3, // PP: 1 ≤ 2 → 1d6 = 3
      ]).resolveTreasure(5);
      expect(t.type, 'Peças de Ouro + Peças de Prata');
      expect(t.gold, 5);
      expect(t.silver, 3);
      expect(t.summary, '5 PO, 3 PP');
    });

    test('row 6 fails its 1 in 1d6', () {
      final t = SoloDragonService.scripted([4]).resolveTreasure(6);
      expect(t.isEmpty, isTrue);
      expect(t.summary, 'Nada encontrado');
    });

    test('row 7 has no chances: nothing found', () {
      final t = SoloDragonService.scripted([]).resolveTreasure(7);
      expect(t.type, 'Peças de Ouro');
      expect(t.checks, isEmpty);
      expect(t.isEmpty, isTrue);
    });

    test('summary never contains raw formulas', () {
      final svc = SoloDragonService.withSeed(7);
      for (int i = 0; i < 300; i++) {
        final s = svc.rollTreasure().summary;
        expect(s, isNot(contains('em 1d6')));
        expect(s, isNot(matches(RegExp(r'\dd6'))));
        expect(s, isNot(contains('PO: ')));
      }
    });
  });
}
