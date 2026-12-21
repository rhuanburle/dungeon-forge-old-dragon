// test/services/dungeon_data_service_test.dart
//
// Tabela 9.1 – Gerando Masmorras (OD2 Livro I, pp. 142-144).

import 'package:test/test.dart';
import 'package:dungeon_forge/enums/table_enums.dart';
import 'package:dungeon_forge/services/dungeon_data_service.dart';
import 'package:dungeon_forge/tables/dungeon_table.dart';
import 'package:dungeon_forge/utils/dice_roller.dart';

import '../utils/scripted_dice.dart';

void main() {
  test('exemplo do livro com as 15 colunas (LB1 p. 144)', () {
    // 1ª [7] … 15ª [10], na ordem do exemplo.
    final dice = ScriptedDice([
      7,
      9,
      12,
      4,
      5,
      6,
      7,
      6,
      9,
      10,
      2,
      11,
      12,
      8,
      10,
      // Covil dos ocupantes, depois das colunas: 5d4 Bugbears, 6d10 Kobolds.
      12,
      33,
    ]);
    final dto = DungeonDataService(dice: dice).generateDungeonData();

    expect(dice.remaining, 0);
    expect(dto.type, DungeonType.naturalCaves);
    expect(dto.builderOrInhabitant, DungeonBuilder.dwarves);
    expect(dto.status.description, 'Em outro local');
    expect(dto.fullObjective, 'Esconder um livro que está desaparecido');
    expect(dto.location, DungeonLocation.frozenMountain);
    expect(dto.entry, DungeonEntry.smallCave);
    expect(dto.sizeFormula, '1d6 + 6 salas');
    expect(dto.occupantI, 'Bugbears');
    expect(dto.occupantIQuantity, '5d4: 12');
    expect(dto.occupantII, 'Kobolds');
    expect(dto.occupantIIQuantity, '6d10: 33');
    expect(dto.leader, 'Necromante');
    expect(
      dto.fullRumor,
      'O líder da masmorra, um Necromante, procurou o sacerdote na caravana de '
      'comércio da primavera',
    );
  });

  group('Ocupantes vêm das colunas 10, 11 e 12 (LB1 p. 143)', () {
    const column11 = {
      2: 'Kobolds',
      4: 'Limo Cinzento',
      6: 'Zumbis',
      8: 'Ratos Gigantes',
      10: 'Fungos Pigmeu',
      12: 'Homens Lagartos',
    };
    const column12 = {
      2: 'Hobgoblin',
      4: 'Cubo Gelatinoso',
      6: 'Cultista',
      8: 'Sombra',
      10: 'Necromante',
      12: 'Dragão',
    };

    for (final roll in column11.keys) {
      test('2d6 = $roll', () {
        // Mesmo valor em todas as colunas: Ocupante I, II e Líder diferem.
        // O covil dos ocupantes rola depois das colunas.
        final dice = ScriptedDice(
          List.filled(15, roll),
          depois: DiceRoller.withSeed(roll),
        );
        final dto = DungeonDataService(dice: dice).generateDungeonData();
        expect(dto.occupantI, DungeonTable().getColumn10(roll).description);
        expect(dto.occupantII, column11[roll]);
        expect(dto.leader, column12[roll]);
      });
    }
  });

  test('textos corrigidos da Tabela 9.1 (LB1 p. 142)', () {
    final table = DungeonTable();
    expect(table.getColumn2(6).description, 'Civilização');
    expect(table.getColumn3(12).description, 'Em outro local');
    expect(table.getColumn9(2), '3d6 + 4 salas');
    expect(table.getColumn9(12), '3d6 + 6 salas');
  });
}
