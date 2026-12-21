// test/data/monstros_lb3_uso_test.dart
//
// Quantidade de Encontro do OD2 Livro III (X errantes, Y no covil, p. 8) e
// as páginas que Masmorras, Ermos e Solo Dragon mostram.

import 'package:dungeon_forge/data/monstros_lb3.dart';
import 'package:dungeon_forge/enums/exploration_enums.dart';
import 'package:dungeon_forge/enums/table_enums.dart';
import 'package:dungeon_forge/models/documento.dart';
import 'package:dungeon_forge/models/dungeon.dart';
import 'package:dungeon_forge/models/encounter_generation.dart';
import 'package:dungeon_forge/presentation/features/dungeon/dungeon_documento.dart';
import 'package:dungeon_forge/presentation/features/ermos/ermos_achados.dart';
import 'package:dungeon_forge/services/dungeon_data_service.dart';
import 'package:dungeon_forge/services/encounter_generation_service.dart';
import 'package:dungeon_forge/services/solo_dragon/solo_dragon_tables.dart';
import 'package:dungeon_forge/tables/dungeon_table.dart';
import 'package:dungeon_forge/utils/dice_roller.dart';
import 'package:flutter_test/flutter_test.dart';

/// Rolador com resultados predefinidos, um por jogada.
class _Dados extends DiceRoller {
  _Dados(List<int> resultados) : _resultados = List.of(resultados);
  final List<int> _resultados;

  @override
  int roll(DiceRoll diceRoll) {
    final v = _resultados.removeAt(0);
    expect(v, inInclusiveRange(diceRoll.min, diceRoll.max));
    return v;
  }
}

Dungeon _masmorra({
  String occupant1 = 'Orcs',
  String occupant2 = 'Kobolds',
  String leader = 'Hobgoblin',
  String q1 = '',
  String q2 = '',
}) => Dungeon(
  type: 'Cavernas Naturais',
  builderOrInhabitant: 'Anões',
  status: 'Em outro local',
  objective: 'Esconder um livro',
  location: 'Montanha gelada',
  entry: 'Pequena caverna',
  roomsCount: 0,
  occupant1: occupant1,
  occupant2: occupant2,
  leader: leader,
  occupant1Quantity: q1,
  occupant2Quantity: q2,
  rumor1: 'Um rumor',
  rooms: const [],
);

void main() {
  group('Quantidade de Encontro, X (Y)', () {
    test('toda criatura fora dos grupos de humanos tem X e Y', () {
      for (final e in monstrosLb3.entries) {
        final humano = e.value.pagina >= 180 && e.value.pagina <= 191;
        expect(e.value.errantes == null, humano, reason: '${e.key}');
        expect(e.value.covil == null, humano, reason: '${e.key}');
      }
    });

    test('valores conferidos com as entradas do livro', () {
      void confere(MonsterType m, String x, String y) {
        expect(monstrosLb3[m]!.errantes, x, reason: '$m');
        expect(monstrosLb3[m]!.covil, y, reason: '$m');
      }

      confere(MonsterType.orc, '2d4', '1d6x10'); // p. 141
      confere(MonsterType.pygmyFungus, '1d12', '3d10x10'); // p. 85
      confere(MonsterType.giantEagle, '0', '1d3'); // p. 12
      confere(MonsterType.gelatinousCube, '1', '0'); // p. 37
      confere(MonsterType.owlbear, '1d4', '1d4'); // p. 169
      confere(MonsterType.werebear, '1d4', '1d4'); // p. 126
      confere(MonsterType.rat, '5d10', '2d10'); // p. 19
      confere(MonsterType.bat, '1d100', '1d100'); // p. 18
      confere(MonsterType.sabertooth, '1', '1d3'); // p. 19
      confere(MonsterType.antGiant, '2d4', '4d6'); // p. 115
      confere(MonsterType.hunterSpiderGiant, '1d3', '1d3'); // p. 114
    });

    test('dragões jovens e velhos e elementais menores e maiores repetem a '
        'entrada', () {
      expect(monstrosLb3[MonsterType.youngRedDragon]!.covil, '1d4');
      expect(monstrosLb3[MonsterType.oldRedDragon]!.errantes, '1d4');
      expect(monstrosLb3[MonsterType.fireElementalGreater]!.errantes, '1');
    });

    test('vaga e temCovil seguem os zeros do livro', () {
      expect(monstrosLb3[MonsterType.giantEagle]!.vaga, isFalse);
      expect(monstrosLb3[MonsterType.giantEagle]!.temCovil, isTrue);
      expect(monstrosLb3[MonsterType.gelatinousCube]!.temCovil, isFalse);
    });
  });

  group('Busca por nome', () {
    test('plurais, outras grafias e criaturas fora das A13', () {
      expect(entradaLb3('Orcs')!.pagina, 141);
      expect(entradaLb3('fungos pigmeu')!.pagina, 85);
      expect(entradaLb3('Homens Lagartos')!.pagina, 112);
      expect(entradaLb3('Esqueletos')!.covil, '3d10');
      expect(entradaLb3('Minotauro')!.pagina, 133);
      expect(entradaLb3('Gigante da Montanha')!.pagina, 91);
      expect(entradaLb3('Vampiro')!.pagina, 170);
      expect(entradaLb3('Pudim Negro')!.pagina, 148);
      expect(entradaLb3('Pégasos')!.pagina, 143);
      expect(entradaLb3('Dragão')!.referencia, 'Livro III, p. 44, Dragões');
      expect(entradaLb3('Bárbaros')!.referencia, 'Livro III, p. 189, Nômades');
      expect(entradaLb3('Necromante'), isNull);
      expect(entradaLb3('Aranha Peluda Gigante'), isNull);
    });

    test('ocupantes da Tabela 9.1 têm covil; líderes têm página, menos o '
        'Necromante', () {
      final tabela = DungeonTable();
      for (var r = 2; r <= 12; r++) {
        for (final o in [tabela.getColumn10(r), tabela.getColumn11(r)]) {
          expect(entradaLb3(o.description)?.temCovil, isTrue, reason: '$o');
        }
        final lider = tabela.getColumn12(r);
        if (lider == DungeonOccupant.necromancer) {
          expect(entradaLb3(lider.description), isNull);
        } else {
          expect(entradaLb3(lider.description), isNotNull, reason: '$lider');
        }
      }
    });

    test('guardiões dos Ermos estão no livro', () {
      for (final nome in [
        ...GiantType.values.map((g) => g.description),
        ...UndeadType.values.map((u) => u.description),
        ...OtherGuardianType.values.map((o) => o.description),
        ...DragonType.values.map((d) => d.description),
      ]) {
        expect(entradaLb3(nome), isNotNull, reason: nome);
      }
    });

    test('encontros do Solo Dragon estão no livro', () {
      final nomes = {
        for (final e in SoloDragonTables.events.values)
          if (e.encounter.isNotEmpty) e.encounter,
      };
      expect(nomes, isNotEmpty);
      for (final n in nomes) {
        expect(fichaLb3([n]), isNotNull, reason: n);
      }
      expect(fichaLb3(['Minotauro']), 'Livro III, p. 133');
    });
  });

  group('Criaturas num texto', () {
    test('acha nomes inteiros, do mais longo ao mais curto', () {
      final achadas = criaturasLb3NoTexto('3 Aranhas Negras Gigantes e 1 Rato');
      expect(achadas.map((a) => a.$1), ['Aranhas Negras Gigantes', 'Rato']);
      expect(criaturasLb3NoTexto('Licantropo, Homem-Lobo'), hasLength(1));
      expect(criaturasLb3NoTexto('Homem-Lobo'), isEmpty);
    });

    test('ficha com uma ou várias criaturas', () {
      expect(fichaLb3(['2 Ettins']), 'Livro III, p. 77');
      expect(
        fichaLb3(['Orcs', 'Kobolds', 'Hobgoblin']),
        'Livro III, Orcs na p. 141, Kobolds na p. 118 e Hobgoblin na p. 110',
      );
      expect(fichaLb3(['Orcs', 'Orc']), 'Livro III, p. 141');
      expect(fichaLb3(['Necromante', 'uma sala vazia']), isNull);
    });
  });

  group('Linha XP (LB3 p. 8)', () {
    test('uma criatura: o XP de cada', () {
      expect(xpLb3(['Orcs']), '15 cada');
      expect(xpLb3(['Dragão Vermelho']), '1.475 cada');
    });

    test('várias: o nome como está no texto', () {
      expect(
        xpLb3(['Orcs', 'Ogros e Troll']),
        'Orcs 15, Ogros 125 e Troll 305 cada',
      );
    });

    test('quem não tem XP fixo vai nomeado, para não parecer que vale o '
        'mesmo', () {
      expect(xpLb3(['Hidra', 'Orcs']), 'Orcs 15 cada; Hidra, ver a ficha');
      expect(
        xpLb3(['Hidra e Bandidos', 'Orcs e Ogros']),
        'Orcs 15 e Ogros 125 cada; Hidra e Bandidos, ver a ficha',
      );
    });

    test('nenhuma com XP fixo: nulo', () {
      expect(xpLb3(['Hidra']), isNull);
      expect(xpLb3(['Hidra e Bandidos']), isNull);
      expect(xpLb3(['ninguém aqui']), isNull);
    });
  });

  group('Masmorras', () {
    test('ocupante da Tabela 9.1 rola o covil com a rolagem à mostra', () {
      final s = DungeonDataService(dice: _Dados([4]));
      expect(s.lairQuantity('Orcs'), '1d6 × 10: 40');
      expect(
        DungeonDataService(dice: _Dados([17])).lairQuantity('Zumbis'),
        '4d6: 17',
      );
      expect(
        DungeonDataService(dice: _Dados([])).lairQuantity('Limo Cinzento'),
        '1',
      );
      expect(
        DungeonDataService(dice: _Dados([])).lairQuantity('Necromante'),
        '',
      );
    });

    test('a ficha mostra a rolagem e a página do Livro III', () {
      final d = _masmorra(
        q1: '1d6 × 10: 40',
        q2: '6d10: 33',
        leader: 'Necromante',
      );
      expect(d.occupant1Label, 'Orcs, 1d6 × 10: 40');
      final campos = {for (final c in camposDaMasmorra(d)) c.rotulo: c.valor};
      expect(campos['Ocupantes'], 'Orcs, 1d6 × 10: 40 e Kobolds, 6d10: 33');
      expect(campos['Ficha'], 'Livro III, Orcs na p. 141 e Kobolds na p. 118');
      final doc = dungeonParaDocumento(d);
      expect(doc.blocos.first.campos.map((c) => c.rotulo), contains('Ficha'));
    });

    test('geração pela Tabela 9.1 traz quantidade nos ocupantes e nenhuma '
        'no líder', () {
      final s = DungeonDataService(dice: DiceRoller.withSeed(3));
      for (var i = 0; i < 40; i++) {
        final dto = s.generateDungeonData();
        expect(dto.occupantIQuantity, isNotEmpty);
        expect(dto.occupantIIQuantity, isNotEmpty);
        expect(dto.leaderQuantity, isEmpty);
      }
    });

    test('Novo Monstro das tabelas A13 mostra a rolagem da célula', () {
      final s = DungeonDataService(dice: DiceRoller.withSeed(7));
      for (var i = 0; i < 60; i++) {
        final r = s.rollEncounterMonster(
          terrainType: TerrainType.subterranean,
          difficultyLevel: DifficultyLevel.challenging,
          partyLevel: PartyLevel.advanced,
        );
        expect(r.quantity, isNotEmpty);
      }
      expect(DungeonDataService.rolagemVisivel('2d4', 5), '2d4: 5');
      expect(DungeonDataService.rolagemVisivel('1', 1), '1');
    });
  });

  group('Frequência na masmorra (LB3 p. 213)', () {
    test('comuns, incomuns e raros testam a cada 2, 3 e 4 turnos', () {
      expect(DungeonEncounterFrequency.values.map((f) => f.turns), [2, 3, 4]);
      final s = EncounterGenerationService(diceRoller: _Dados([1]));
      final t = s.checkDungeon(frequency: DungeonEncounterFrequency.uncommon);
      expect(t.turns, 3);
      expect(t.hasEncounter, isTrue);
      expect(t.reasonLabel, 'Três turnos na masmorra');
    });

    test('nos Ermos o motivo continua o da Frequência', () {
      final s = EncounterGenerationService(diceRoller: _Dados([1]));
      final t = s.checkForEncounter(
        terrain: TerrainType.plains,
        danger: DangerLevel.normal,
      );
      expect(t.reasonLabel, 'Hex adentrado');
    });
  });

  group('Ermos', () {
    test('cada bloco com criatura ganha a linha Ficha', () {
      final a = GeradorDeAchados.comFichas(
        Achado(
          tipo: DiscoveryType.lairs,
          titulo: 'Ninhos',
          resumo: '',
          imagem: '',
          terreno: HexTerrain.mountain,
          blocos: [
            Bloco('O covil', campos: [Campo('Ocupação', 'Ocupado')]),
            Bloco(
              'O ninho',
              campos: [
                Campo('Dono', '2 Águias Gigantes'),
                Campo('Característica', 'Plataforma rochosa'),
              ],
            ),
          ],
        ),
      );
      expect(a.blocos.first.campos.map((c) => c.rotulo), ['Ocupação']);
      final campos = a.blocos.last.campos;
      final (ficha, xp) = (campos[campos.length - 2], campos.last);
      expect((ficha.rotulo, ficha.valor), ('Ficha', 'Livro III, p. 12'));
      expect((xp.rotulo, xp.valor), ('XP', '75 cada'));
    });

    test('covis gerados citam páginas do livro', () {
      final g = GeradorDeAchados();
      var comFicha = 0;
      for (var i = 0; i < 200; i++) {
        final a = g.gerar(DiscoveryType.lairs, HexTerrain.forest);
        if (a.blocos.any((b) => b.campos.any((c) => c.rotulo == 'Ficha'))) {
          comFicha++;
        }
      }
      expect(comFicha, greaterThan(100));
    });
  });
}
