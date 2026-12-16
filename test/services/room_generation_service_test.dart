// test/services/room_generation_service_test.dart
//
// Tabela 9.2 – Salas e Câmaras de Masmorras (OD2 Livro I, pp. 145-147).

import 'package:test/test.dart';
import 'package:dungeon_forge/enums/table_enums.dart';
import 'package:dungeon_forge/models/dto/dungeon_generation_dto.dart';
import 'package:dungeon_forge/services/room_generation_service.dart';
import 'package:dungeon_forge/tables/room_table.dart';
import 'package:dungeon_forge/utils/dice_roller.dart';

import '../utils/scripted_dice.dart';

const _dungeon = DungeonGenerationDto(
  type: DungeonType.naturalCaves,
  builderOrInhabitant: DungeonBuilder.dwarves,
  status: DungeonStatus.inAnotherLocation,
  objective: DungeonObjective.hide,
  target: DungeonTarget.book,
  targetStatus: DungeonTargetStatus.disappeared,
  location: DungeonLocation.frozenMountain,
  entry: DungeonEntry.smallCave,
  sizeFormula: '1d6 + 6 salas',
  occupantI: 'Bugbears',
  occupantII: 'Kobolds',
  leader: 'Necromante',
  rumorSubject: RumorSubject.leader,
  rumorAction: RumorAction.soughtPriestIn,
  rumorLocation: RumorLocation.springTradeCaravan,
);

RoomGenerationDto _room(List<int> rolls) {
  final dice = ScriptedDice(rolls);
  final room = RoomGenerationService(dice: dice).generateRoom(_dungeon, 0);
  expect(dice.remaining, 0, reason: 'todas as jogadas devem ser usadas');
  expect(dice.calls.every((c) => c == '2d6'), isTrue);
  return room;
}

void main() {
  group('Coluna 13 – Tesouro (LB1 p. 146)', () {
    final table = RoomTable();
    const expected = {
      2: Treasure.noTreasure,
      3: Treasure.noTreasure,
      4: Treasure.noTreasure,
      5: Treasure.noTreasure,
      6: Treasure.copperSilver,
      7: Treasure.copperSilver,
      8: Treasure.silverGems,
      9: Treasure.silverGems,
      10: Treasure.specialTreasure,
      11: Treasure.specialTreasure,
      12: Treasure.magicItem,
    };
    expected.forEach((roll, treasure) {
      test('$roll → ${treasure.description}', () {
        expect(table.getColumn13(roll), treasure);
      });
    });

    test('jogadas modificadas 13 e 14 caem na linha "12-14"', () {
      expect(RoomTable.treasureColumnRoll(13), 12);
      expect(RoomTable.treasureColumnRoll(14), 12);
      expect(
        table.getColumn13(RoomTable.treasureColumnRoll(14)),
        Treasure.magicItem,
      );
    });

    test('fórmulas da coluna 13', () {
      expect(Treasure.copperSilver.formula, '1d6 x 100 PP + 1d6 x 10 PO');
      expect(Treasure.silverGems.formula, '1d6 x 10 PO + 1d4 Gemas');
      expect(Treasure.magicItem.magicItems, 1);
    });
  });

  group('Bônus de tesouro: +1 armadilha, +2 monstro (LB1 p. 146)', () {
    test('modificadores por tipo de sala', () {
      expect(RoomGenerationService.treasureModifier(RoomType.trap), 1);
      expect(RoomGenerationService.treasureModifier(RoomType.specialTrap), 1);
      expect(RoomGenerationService.treasureModifier(RoomType.monster), 2);
      expect(RoomGenerationService.treasureModifier(RoomType.commonRoom), 0);
      expect(RoomGenerationService.treasureModifier(RoomType.specialRoom), 0);
    });
  });

  group('Geração seguindo o tipo da sala (OBS da LB1 p. 146)', () {
    test('exemplo do livro: sala de armadilha (LB1 p. 147)', () {
      // [4] armadilha, [8] brisa fria, [8] terra, [6] nenhum som,
      // [8] itens especial…, [9] tecidos sujos, [9] Armadilha Especial…,
      // [7] Teto Retrátil, [5+1=6] 1d6 x 100 PP + 1d6 x 10 PO.
      final room = _room([4, 8, 8, 6, 8, 9, 9, 7, 5]);

      expect(room.type, RoomType.trap);
      expect(room.airCurrent, AirCurrent.lightColdBreeze);
      expect(room.smell, Smell.earthSmell);
      expect(room.sound, Sound.noSpecialSound);
      expect(room.foundItem, FoundItem.specialItems);
      expect(room.specialItem, SpecialItem.dirtyFabricRemains);
      expect(room.trap, Trap.specialTrap);
      expect(room.specialTrap, SpecialTrap.retractableCeiling);
      expect(room.commonRoom, isNull);
      expect(room.specialRoom, isNull);
      expect(room.monster, isNull);
      expect(room.treasure, Treasure.copperSilver);
      expect(room.specialTreasures, isEmpty);
      expect(room.magicItems, isEmpty);
    });

    test('sala comum "especial…" completa com as colunas 8 e 9', () {
      // col1 6 = Sala Comum; col5 7 = móveis velhos (sem col6);
      // col7 6 = especial…; col8 8 = especial 2…; col9 12 = arsenal;
      // col13 2 = nenhum tesouro.
      final room = _room([6, 7, 7, 7, 7, 6, 8, 12, 2]);

      expect(room.type, RoomType.commonRoom);
      expect(room.specialItem, isNull);
      expect(room.commonRoom, CommonRoom.special);
      expect(room.specialRoom, SpecialRoom.special2);
      expect(room.specialRoom2, SpecialRoom2.arsenal);
      expect(room.treasure, Treasure.noTreasure);
    });

    test('sala comum simples usa só a coluna 7', () {
      final room = _room([10, 7, 7, 7, 7, 12, 4]);
      expect(room.commonRoom, CommonRoom.prisonCell);
      expect(room.specialRoom, isNull);
      expect(room.treasure, Treasure.noTreasure);
    });

    test('sala especial usa a coluna 8; item mágico "2 Qualquer"', () {
      // col1 2 = Sala Especial; col8 4 = refeitório; col13 12 = Item
      // Mágico; col15 12 = 2 Qualquer.
      final room = _room([2, 7, 7, 7, 7, 4, 12, 12]);

      expect(room.type, RoomType.specialRoom);
      expect(room.specialRoom, SpecialRoom.diningRoom);
      expect(room.specialRoom2, isNull);
      expect(room.treasure, Treasure.magicItem);
      expect(room.magicItems, [MagicItem.any2]);
    });

    test('sala de monstro usa a coluna 10 e soma +2 no tesouro', () {
      // col1 8 = Monstro; col10 4 = Ocupante I + Ocupante II;
      // col13 10+2 = 12 → Item Mágico; col15 6+2 = 8 → 1 Pergaminho (o
      // bônus vale também na coluna 15, LB1 p. 146).
      final room = _room([8, 7, 7, 7, 7, 4, 10, 6]);

      expect(room.type, RoomType.monster);
      expect(room.monster, Monster.occupantIPlusOccupantII);
      expect(room.trap, isNull);
      expect(room.treasure, Treasure.magicItem);
      expect(room.magicItems, [MagicItem.scroll1]);
    });

    test('sala armadilha especial usa a coluna 12 e soma +1', () {
      // col1 12; col12 12 = Portal Dimensional; col13 9+1 = 10 → Tesouro
      // Especial; col14 6+1 = 7 → 1d10 x 100 PP + 1d6 x 100 PO + 1d4 Gemas.
      final room = _room([12, 7, 7, 7, 7, 12, 9, 6]);

      expect(room.type, RoomType.specialTrap);
      expect(room.trap, isNull);
      expect(room.specialTrap, SpecialTrap.dimensionalPortal);
      expect(room.treasure, Treasure.specialTreasure);
      expect(room.specialTreasures, [SpecialTreasure.copperSilverGems2]);
      expect(room.magicItems, isEmpty);
    });

    test('"Jogue Novamente" joga de novo na coluna 14 e soma itens', () {
      // Sala comum (sem bônus); col7 7 = depósito geral; col13 10 →
      // Tesouro Especial; col14 2 (Jogue Novamente + Item Mágico) → 12
      // (idem) → 9 (moedas, gemas e objetos); 2 itens mágicos: col15 2 = 1
      // Qualquer, 4 = 1 Qualquer não Arma.
      final room = _room([6, 7, 7, 7, 7, 4, 10, 2, 12, 9, 2, 4]);

      expect(room.commonRoom, CommonRoom.generalDeposit);
      expect(room.specialTreasures, [
        SpecialTreasure.rollAgainPlusMagicItem,
        SpecialTreasure.rollAgainPlusMagicItem2,
        SpecialTreasure.copperSilverGemsValuable,
      ]);
      expect(room.magicItems, [MagicItem.any1, MagicItem.any1NotWeapon]);
    });

    test('o bônus de monstro (+2) vale nas colunas 14 e 15 (LB1 p. 146)', () {
      // A p. 146 (PDF 148) marca com * o "2D6" e as colunas 13, 14 e 15, e
      // as três terminam na linha "12-14".
      // Monstro; col10 7 = Ocupante I; col13 8+2 = 10 → Tesouro Especial;
      // col14 10+2 = 12 e 11+2 = 13 → "12-14" (Jogue Novamente + Item
      // Mágico) duas vezes, depois 7+2 = 9 → moedas, gemas e objetos;
      // col15 2+2 = 4 → 1 Qualquer não Arma; 12+2 = 14 → 2 Qualquer.
      final room = _room([8, 7, 7, 7, 7, 7, 8, 10, 11, 7, 2, 12]);

      expect(room.monster, Monster.occupantI);
      expect(room.specialTreasures, [
        SpecialTreasure.rollAgainPlusMagicItem2,
        SpecialTreasure.rollAgainPlusMagicItem2,
        SpecialTreasure.copperSilverGemsValuable,
      ]);
      expect(room.magicItems, [MagicItem.any1NotWeapon, MagicItem.any2]);
    });

    test('bônus de armadilha (+1) na coluna 15: 11+1 = 12 → 2 Qualquer', () {
      // Armadilha; col11 2 = Guilhotina; col13 11+1 = 12 → Item Mágico;
      // col15 11+1 = 12 → 2 Qualquer.
      final room = _room([4, 7, 7, 7, 7, 2, 11, 11]);
      expect(room.trap, Trap.hiddenGuillotine);
      expect(room.treasure, Treasure.magicItem);
      expect(room.magicItems, [MagicItem.any2]);
    });

    test('tesouro especial com item mágico (coluna 14, 10-11)', () {
      final room = _room([6, 7, 7, 7, 7, 8, 10, 10, 8]);
      expect(room.specialTreasures, [
        SpecialTreasure.copperSilverGemsMagicItem,
      ]);
      expect(room.magicItems, [MagicItem.scroll1]);
    });
  });

  group('Frequência de itens mágicos (amostra grande, LB1 p. 146)', () {
    // Probabilidade de ao menos um item mágico, com o bônus nas colunas
    // 13 a 15: P = P(13+mod ≥ 12) + P(13+mod em 10-11) × P(14+mod em 2-3
    // ou ≥ 10)
    //   comum/especial: 1/36 + 5/36 × 9/36   ≈ 6,3%
    //   armadilha (+1): 3/36 + 7/36 × 11/36  ≈ 14,3%
    //   monstro   (+2): 6/36 + 9/36 × 15/36  ≈ 27,1%
    test('taxas por tipo de sala batem com o livro', () {
      final service = RoomGenerationService(dice: DiceRoller.withSeed(2024));
      final total = <String, int>{};
      final withMagic = <String, int>{};

      for (int i = 0; i < 30000; i++) {
        final room = service.generateRoom(_dungeon, i);
        final key = switch (room.type) {
          RoomType.trap || RoomType.specialTrap => 'trap',
          RoomType.monster => 'monster',
          _ => 'other',
        };
        total[key] = (total[key] ?? 0) + 1;
        if (room.magicItems.isNotEmpty) {
          withMagic[key] = (withMagic[key] ?? 0) + 1;
        }
      }

      double rate(String key) => withMagic[key]! / total[key]!;
      expect(rate('other'), closeTo(1 / 36 + 5 / 36 * 9 / 36, 0.02));
      expect(rate('trap'), closeTo(3 / 36 + 7 / 36 * 11 / 36, 0.03));
      expect(rate('monster'), closeTo(6 / 36 + 9 / 36 * 15 / 36, 0.03));
    });
  });
}
