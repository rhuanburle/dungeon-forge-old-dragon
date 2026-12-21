// A chave "Itens mágicos do Livro II": os mesmos sorteios de tesouro do
// LB1 (Tabelas 9.2, 9.3 e 9.5), com o item saindo das Tabelas 8.2 a 8.11
// do LB2 (pp. 104–123) em vez da A1.1 do LB1 (pp. 160–161).

import 'package:dungeon_forge/enums/table_enums.dart';
import 'package:dungeon_forge/mappers/dungeon_mapper.dart';
import 'package:dungeon_forge/models/dto/dungeon_generation_dto.dart';
import 'package:dungeon_forge/services/gerador_de_masmorras.dart';
import 'package:dungeon_forge/utils/dice_roller.dart';
import 'package:dungeon_forge/utils/magic_item_resolver.dart';
import 'package:dungeon_forge/utils/tipos_de_tesouro.dart';
import 'package:dungeon_forge/utils/treasure_resolver.dart';
import 'package:test/test.dart';

import 'scripted_dice.dart';

void main() {
  group('MagicItemResolver', () {
    test('sem a chave, A1.1 do LB1 (o padrão de sempre)', () {
      expect(
        MagicItemResolver.resolveCategory(
          MagicItemCategory.any,
          dice: ScriptedDice([45]),
        ),
        'Poção de Cura',
      );
    });

    test('com a chave, 8.2 e a tabela do tipo do LB2', () {
      // 8.2 Qualquer 91 → haste; 8.10: 52 → Varinha do Medo; 2d10 = 9.
      final dados = ScriptedDice([91, 52, 9]);
      expect(
        MagicItemResolver.resolveCategory(
          MagicItemCategory.any,
          dice: dados,
          livroII: true,
        ),
        'Varinha do Medo (cargas: 9)',
      );
      expect(dados.remaining, 0);
    });

    test('poção e pergaminho do LB2 não passam pela 8.2', () {
      expect(
        MagicItemResolver.resolveCategory(
          MagicItemCategory.potion,
          dice: ScriptedDice([100]),
          livroII: true,
        ),
        'Poção do Salto',
      );
      expect(
        MagicItemResolver.resolveCategory(
          MagicItemCategory.scroll,
          dice: ScriptedDice([76]),
          livroII: true,
        ),
        'Mapa do Tesouro (tipo A)',
      );
    });
  });

  group('TreasureResolver', () {
    test('Coluna 15: "2 Qualquer" com a chave', () {
      // 8.2 41 → poção 16 (Cura); 8.2 86 → anel 69 (Proteção +4).
      expect(
        TreasureResolver.resolveMagicItem(
          MagicItem.any2,
          dice: ScriptedDice([41, 16, 86, 69]),
          livroII: true,
        ),
        'Poção de Cura, Anel de Proteção +4',
      );
    });

    test('Coluna 14 escrita ("... + 1 Poção") também segue a chave', () {
      expect(
        TreasureResolver.resolve(
          '1 Poção',
          dice: ScriptedDice([64, 6]),
          livroII: true,
        ),
        'Poção de Controle de Humanos',
      );
    });

    test('Tabela 9.3 (LB1 p.149) com a chave: o item mágico vem do LB2', () {
      // Os mesmos dados do teste do LB1 até o item; 8.2 Qualquer 45 é
      // poção, e 8.7 16 é Poção de Cura.
      final dados = ScriptedDice([1, 1, 1, 1, 7, 3, 2, 2, 1, 45, 16]);
      expect(
        TreasureResolver.resolveByLevel(
          TreasureLevel.level4to5,
          dice: dados,
          livroII: true,
        ),
        '200 PO + 1.000 PP + 1 Gema: Decorativa (10 PO) + '
        'Item mágico: Poção de Cura',
      );
      expect(dados.remaining, 0);
    });
  });

  group('TiposDeTesouro.sortear (Tabela 9.5, LB1 p.154)', () {
    test('N com a chave: as poções são da 8.7', () {
      // Chance 2; 2d4 = 2; poções 8.7: 51 + 1d6 = 2 e 100.
      final dados = ScriptedDice([2, 2, 51, 2, 100]);
      expect(
        TiposDeTesouro.sortear('N', dice: dados, livroII: true),
        'Itens mágicos: Poção de Controle de Animais, Poção do Salto',
      );
      expect(dados.remaining, 0);
    });

    test('sem a chave, as mesmas sementes dão o mesmo texto de antes', () {
      for (var s = 0; s < 30; s++) {
        expect(
          TiposDeTesouro.sortear('H', dice: DiceRoller.withSeed(s)),
          TiposDeTesouro.sortear(
            'H',
            dice: DiceRoller.withSeed(s),
            livroII: false,
          ),
        );
      }
    });
  });

  group('Masmorras', () {
    const masmorra = DungeonGenerationDto(
      type: DungeonType.naturalCaves,
      builderOrInhabitant: DungeonBuilder.dwarves,
      status: DungeonStatus.lost,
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
      rumorAction: RumorAction.seenNear,
      rumorLocation: RumorLocation.nearbyVillage,
    );

    test('a sala com Item Mágico (Coluna 15) sorteia no LB2', () {
      // 8.2 Apenas Arma 1 → espada; Longa, +1, sem talento.
      final dados = ScriptedDice([1, 1, 50, 30]);
      final sala = DungeonMapper.fromRoomDto(
        const RoomGenerationDto(
          type: RoomType.commonRoom,
          airCurrent: AirCurrent.noAirCurrent,
          smell: Smell.noSpecialSmell,
          sound: Sound.noSpecialSound,
          foundItem: FoundItem.oldFurniture,
          treasure: Treasure.magicItem,
          magicItems: [MagicItem.weapon1],
        ),
        1,
        masmorra,
        dice: dados,
        itensDoLivroII: true,
      );
      expect(sala.magicItem, 'Espada Longa +1');
      expect(dados.remaining, 0);
    });

    test('o gerador repassa a chave; desligada, nada muda', () {
      String itens(int s, {bool? livroII}) => [
        for (final r
            in GeradorDeMasmorras(dice: DiceRoller.withSeed(s))
                .generate(
                  level: 3,
                  theme: '',
                  customRoomCount: 30,
                  itensMagicosDoLivroII: livroII ?? false,
                )
                .rooms)
          r.magicItem,
      ].where((i) => i.isNotEmpty).join(' | ');

      var diferentes = 0;
      for (var s = 1; s <= 20; s++) {
        final padrao = GeradorDeMasmorras(
          dice: DiceRoller.withSeed(s),
        ).generate(level: 3, theme: '', customRoomCount: 30);
        expect(
          itens(s, livroII: false),
          [
            for (final r in padrao.rooms)
              if (r.magicItem.isNotEmpty) r.magicItem,
          ].join(' | '),
        );
        if (itens(s, livroII: true) != itens(s)) diferentes++;
      }
      expect(diferentes, greaterThan(0));
    });
  });
}
