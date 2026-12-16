import 'package:flutter_test/flutter_test.dart';

import 'package:dungeon_forge/services/solo_dragon/solo_dragon_service.dart';

void main() {
  group('@test solo dragon tables', () {
    test('A5.2 and A5.5 cover all 36 results of d6+d6', () {
      final rolls = SoloDragonService().allEventRolls();
      expect(SoloDragonTables.rumors.keys.toSet(), rolls.toSet());
      expect(SoloDragonTables.events.keys.toSet(), rolls.toSet());
    });

    test('A5.3, A5.4 and A5.6 cover 2..12', () {
      final r = List<int>.generate(11, (i) => i + 2).toSet();
      expect(SoloDragonTables.dungeonTypeEntrance.keys.toSet(), r);
      expect(SoloDragonTables.treasures.keys.toSet(), r);
      for (final col in SoloDragonTables.roomTypes.values) {
        expect(col.keys.toSet(), r);
      }
    });

    // Cores medidas nas páginas 163-164 do LB2.
    test('A5.5 cell colors match the book (LB2 p.163-164)', () {
      expect(SoloDragonTables.blueContent, {21, 25, 33, 44, 55, 63});
      expect(SoloDragonTables.grayTraps, {
        11,
        14,
        16,
        22,
        25,
        32,
        34,
        41,
        52,
        54,
        62,
        64,
      });
      expect(SoloDragonService.contentColorFor(44), CellColor.blue);
      expect(SoloDragonService.contentColorFor(42), CellColor.yellow);
      expect(SoloDragonService.contentColorFor(56), CellColor.gray);
      expect(SoloDragonService.contentColorFor(43), CellColor.white);
      expect(SoloDragonService.trapColorFor(32), CellColor.gray);
      // Conjuntos de cor do conteúdo não se sobrepõem
      final all = [
        ...SoloDragonTables.grayContent,
        ...SoloDragonTables.yellowContent,
        ...SoloDragonTables.blueContent,
      ];
      expect(all.length, all.toSet().length);
    });

    test(
      '"Encontro!" trap results are 21, 26, 35, 43, 53, 56, 65 (LB2 p.163-164)',
      () {
        final rolls = SoloDragonTables.events.entries
            .where((e) => e.value.trap == SoloDragonTables.encounterTrapText)
            .map((e) => e.key)
            .toSet();
        expect(rolls, {21, 26, 35, 43, 53, 56, 65});
      },
    );

    test('trap detail: plain dart is not treated as poisoned', () {
      expect(
        getTrapDetail('Dardo sai de fissura na parede'),
        'Dardo sai de fissura na parede',
      );
      expect(
        getTrapDetail('Dardos envenenados são expulsos das paredes'),
        startsWith('Dardos Envenenados'),
      );
    });

    // LB1 p.148: o fosso com estacas causa 2d6; a variante sem estacas não
    // cabe quando a armadilha já diz "com estacas".
    test('trap detail: pit and ceiling follow LB1 p.148', () {
      final comEstacas = getTrapDetail('Um fosso com estacas se abre ao pisar');
      expect(comEstacas, contains('2d6'));
      expect(comEstacas, isNot(contains('não há estacas')));
      expect(
        getTrapDetail('Um fosso escondido magicamente'),
        contains('passagem para um nível abaixo'),
      );
      expect(
        getTrapDetail('Vagarosamente, o teto começa a descer'),
        contains('todos morrem em 1d8 turnos'),
      );
    });

    test('book typos are fixed in the event and final tables', () {
      expect(
        SoloDragonTables.events[36]!.trap,
        'A sala começa a se encher de água',
      );
      expect(
        SoloDragonTables.events[31]!.doors,
        '2 Portas de madeira apodrecidas',
      );
      expect(SoloDragonTables.finalD[3], contains('à imortalidade'));
      for (final e in SoloDragonTables.rumors.values) {
        final alvo = e.target.substring(0, e.target.length - 1);
        if (alvo == 'Orcus' || alvo == 'Cthulhu') continue;
        expect(SoloDragonTables.targetArticles, contains(alvo));
      }
    });
  });

  group('@test solo dragon party (LB2 p.157-158)', () {
    const helpers = [
      SoloHelper(name: 'Def', hp: 4, stance: HelperStance.defensive),
      SoloHelper(name: 'Of1', hp: 4, stance: HelperStance.offensive),
      SoloHelper(name: 'Of2', hp: 4, stance: HelperStance.offensive),
    ];

    test('stances: +1 per offensive helper, +1 CA per defensive helper', () {
      final b = SoloParty.bonusFor(helpers);
      expect(b.attack, 2);
      expect(b.armorClass, 1);
      expect(SoloParty.maxHelpers, 4);
      // LB1 p.77: AJUDANTE, DV ½ (3pv).
      expect(SoloParty.helperHp, 3);
    });

    test(
      'wounds hit offensive helpers, then defensive, then the adventurer',
      () {
        final d = SoloParty.distributeWounds(10, helpers);
        expect(d.helpers.map((h) => h.hp), [2, 0, 0]);
        expect(d.adventurerDamage, 0);

        final d2 = SoloParty.distributeWounds(15, helpers);
        expect(d2.helpers.map((h) => h.hp), [0, 0, 0]);
        expect(d2.adventurerDamage, 3);
        expect(SoloParty.bonusFor(d2.helpers).attack, 0);
      },
    );
  });
}
