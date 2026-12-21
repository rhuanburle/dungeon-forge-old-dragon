// test/data/monstros_lb3_test.dart
//
// Índice do OD2 Livro III – Monstros & Inimigos (páginas impressas) e
// grupos de humanos do Apêndice VI (pp. 180-191).

import 'package:dungeon_forge/data/monstros_lb3.dart';
import 'package:dungeon_forge/enums/table_enums.dart';
import 'package:dungeon_forge/models/encounter_generation.dart';
import 'package:dungeon_forge/services/encounter_generation_service.dart';
import 'package:dungeon_forge/tables/table_manager.dart';
import 'package:dungeon_forge/utils/dice_roller.dart';
import 'package:dungeon_forge/utils/tipos_de_tesouro.dart';
import 'package:flutter_test/flutter_test.dart';

/// Rolador com resultados predefinidos.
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

/// Todas as criaturas que as tabelas A13 podem sortear.
Set<MonsterType> _sorteaveis() {
  final tm = TableManager();
  final tabelas = [
    tm.subterraneanEncounterTable,
    tm.plainsEncounterTable,
    tm.hillsEncounterTable,
    tm.mountainsEncounterTable,
    tm.swampsEncounterTable,
    tm.glaciersEncounterTable,
    tm.desertsEncounterTable,
    tm.forestsEncounterTable,
    tm.anyHabitatTable,
    tm.extraplanarTable,
    tm.humansTable,
    tm.animalsTable,
  ];
  return {
    for (final t in tabelas)
      for (final coluna in t.columns)
        for (final celula in coluna)
          if (celula.monster != null) celula.monster!,
  };
}

EncounterGeneration _humanos(List<int> dados, {PartyLevel? nivel}) {
  final servico = EncounterGenerationService(diceRoller: _Dados(dados));
  return servico.generateEncounter(
    EncounterGenerationRequest(
      terrainType: TerrainType.plains,
      difficultyLevel: DifficultyLevel.challenging,
      partyLevel: nivel ?? PartyLevel.beginners,
      quantityAdjustment: 0.5,
    ),
  );
}

void main() {
  test('toda criatura sorteável tem página no Livro III', () {
    final faltando = _sorteaveis().where((m) => !monstrosLb3.containsKey(m));
    expect(faltando, isEmpty);
  });

  test('páginas dentro do bestiário e do Apêndice VI (pp. 12-191)', () {
    for (final e in monstrosLb3.entries) {
      expect(e.value.pagina, inInclusiveRange(12, 191), reason: '${e.key}');
    }
  });

  test('páginas conferidas no livro', () {
    expect(monstrosLb3[MonsterType.giantEagle]!.pagina, 12);
    expect(
      monstrosLb3[MonsterType.refractoryBeast]!.referencia,
      'Livro III, p. 81',
    );
    expect(monstrosLb3[MonsterType.iceGiant]!.pagina, 94);
    expect(monstrosLb3[MonsterType.owlbear]!.pagina, 169);
    expect(monstrosLb3[MonsterType.oldRedDragon]!.pagina, 60);
    expect(monstrosLb3[MonsterType.fireElementalGreater]!.pagina, 69);
    expect(monstrosLb3[MonsterType.werebear]!.pagina, 126);
    expect(monstrosLb3[MonsterType.zombie]!.pagina, 178);
    expect(
      monstrosLb3[MonsterType.sabertooth]!.referencia,
      'Livro III, p. 19, Tigre Dente-de-Sabre',
    );
    expect(
      monstrosLb3[MonsterType.hunterSpiderGiant]!.referencia,
      'Livro III, p. 114, Aranha Caçadora',
    );
  });

  test('nomes corrigidos para os do LB3', () {
    expect(MonsterType.refractoryBeast.description, 'Fera Refratora');
    expect(MonsterType.iceGiant.description, 'Gigante do Gelo');
    expect(MonsterType.owlbear.description, 'Urso-Coruja');
  });

  test('todo grupo da A13.11 tem composição no LB3', () {
    final humanos = TableManager().humansTable.columns
        .expand((c) => c)
        .where((e) => e.monster != null)
        .map((e) => e.monster!)
        .toSet();
    expect(humanos.where((m) => !gruposLb3.containsKey(m)), isEmpty);
  });

  group('Grupos rolados (LB3, Apêndice VI)', () {
    test(
      'Cultistas: 2d4 = 8, 2 adeptos entre eles e um sacerdote (p. 184)',
      () {
        // Planícies 5 → Humanos 2d6 = 3 (Cultistas) → 2d4 = 8.
        final e = _humanos([5, 3, 8]);
        expect(e.monsterType, MonsterType.cultists);
        expect(e.group.map((m) => m.label), [
          'Cultistas: 8, 2d4 = 8',
          'Cultista Sacerdote: 1',
          'Cultistas Adeptos: 2, entre os 8, 1 a cada 4',
        ]);
        expect(e.quantity, 9);
        expect(e.quantityLabel, '9 no grupo');
        expect(e.bookReference, 'Livro III, p. 184');
        // Grupos não recebem o ajuste de 50%.
        expect(e.adjustedQuantity, 9);
      },
    );

    test('Patrulha: Capitão só com 1-2 em 1d6 (p. 190)', () {
      // 2d6 = 6 (Patrulhas) → 2d6 guardas = 5, Capitão 1d6 = 5.
      final sem = _humanos([5, 6, 5, 5]);
      expect(sem.monsterType, MonsterType.patrols);
      expect(sem.quantity, 6);
      expect(
        sem.group.last.label,
        'Capitão da Guarda: não veio, 5 em 1d6 e a chance era 1-2',
      );
      final com = _humanos([5, 6, 5, 2]);
      expect(com.quantity, 7);
    });

    test('Mercadores: 4d6+10 e 1 guarda-costas a cada 4 (p. 184)', () {
      // 2d6 = 8 (Mercadores) → 4d6 = 4 → 14.
      final e = _humanos([5, 8, 4]);
      expect(e.monsterType, MonsterType.merchants);
      expect(e.group.first.label, 'Mercadores: 14, 4d6+10 = 14');
      expect(e.group.last.label, 'Guarda-Costas: 3, entre os 14, 1 a cada 4');
      expect(e.quantity, 15);
    });

    test('Mercenários: cavaleiro de guerra a mais a cada 20 (p. 188)', () {
      // 2d6 = 5 (Mercenários) → soldados 12, arqueiros 12, besteiros 6,
      // piqueiros 6, cavaleiros leves 6 = 42 → 2 Cavaleiros de Guerra.
      final e = _humanos([5, 5, 12, 12, 6, 6, 6]);
      expect(e.monsterType, MonsterType.mercenaries);
      expect(e.group.map((m) => m.name), contains('Cavaleiros de Guerra'));
      expect(e.quantity, 44);
    });

    test('variação no singular quando vem só uma (p. 184)', () {
      // Cultistas: 2d4 = 4 → 1 Adepto.
      final e = _humanos([5, 3, 4]);
      expect(e.group.last.label, 'Cultista Adepto: 1, entre os 4, 1 a cada 4');
    });

    test('Elfos: sempre 1 no comando, e a Liderança na p. 185', () {
      // Especial 2d6 = 4 (Elfos) → 2d4 = 5, Liderança 1d6 = 5: fica o Líder.
      final lider = _humanos([5, 12, 4, 5, 5]);
      expect(lider.monsterType, MonsterType.elves);
      expect(
        lider.group.last.label,
        'Elfo Líder: 1, entre os 5, sempre 1 no comando; '
        'o aventureiro não lidera, 5 em 1d6',
      );
      expect(lider.quantity, 5);
      // Liderança 1d6 = 2: um aventureiro de 3º nível lidera no lugar.
      final aventureiro = _humanos([5, 12, 4, 5, 2]);
      expect(
        aventureiro.group.last.label,
        'Elfo Aventureiro de 3º nível: 1, lidera no lugar do Elfo Líder, '
        '2 em 1d6 e a chance era 1-2',
      );
      expect(
        aventureiro.group.map((m) => m.name),
        isNot(contains('Elfo Líder')),
      );
    });

    test('Gnomos: sempre 1 Líder, sem rolagem de Liderança (p. 186)', () {
      // Especial 2d6 = 12 (Gnomos) → 1d6 = 3.
      final e = _humanos([5, 12, 12, 3]);
      expect(e.monsterType, MonsterType.gnomes);
      expect(
        e.group.last.label,
        'Gnomo Líder: 1, entre os 3, sempre 1 no comando',
      );
    });

    test('Aventureiros Iniciantes: Tabela A6.1, 1d6 = 6 dá 5 (p. 181)', () {
      final e = _humanos([5, 4, 6]);
      expect(e.monsterType, MonsterType.noviceAdventurers);
      expect(e.quantity, 5);
      expect(e.group.single.detail, '1d6 deu 6 na Tabela A6.1');
    });

    test('Nômades anotam a tribo de 3d10 × 10 (p. 189)', () {
      final e = _humanos([5, 11, 5]);
      expect(e.monsterType, MonsterType.nomads);
      expect(e.quantity, 5);
      expect(e.groupCamp, '3d10x10');
      expect(
        EncounterGenerationService.expressaoLegivel(e.groupCamp!),
        '3d10 × 10',
      );
    });
  });

  group('XP e tesouro das fichas (LB3 p. 8)', () {
    test('conferidos no livro', () {
      final e = monstrosLb3;
      expect(
        (e[MonsterType.kobold]!.xp, e[MonsterType.kobold]!.tesouro),
        (5, 'P (C)'),
      );
      expect(e[MonsterType.giantRat]!.tesouro, '(C)');
      expect(e[MonsterType.bugbear]!.tesouro, 'Sx2 (F)');
      expect(e[MonsterType.redDragon]!.xp, 1475);
      expect(e[MonsterType.youngRedDragon]!.xp, 265);
      expect(e[MonsterType.oldRedDragon]!.xp, 3225);
      expect(e[MonsterType.fireElementalLesser]!.xp, 205);
      expect(e[MonsterType.fireElementalGreater]!.xp, 1675);
      expect(e[MonsterType.fireGiant]!.tesouro, 'V (Gx2)');
      expect(e[MonsterType.iceGiant]!.tesouro, 'Ux2, Fx2');
      expect(e[MonsterType.mammoth]!.xp, 1950);
      expect(e[MonsterType.sabertooth]!.xp, 695);
      expect(e[MonsterType.scorpionGiant]!.xp, 150);
      expect(e[MonsterType.lich]!.tesouro, 'especial (H)');
      expect(entradaLb3('Abelha Assassina')!.xp, 65);
      expect(entradaLb3('Minotauro')!.xp, 270);
    });

    test('"especial" fica sem XP: Hidra e Esfera da Aniquilação', () {
      expect(monstrosLb3[MonsterType.hydra]!.xp, isNull);
      expect(monstrosLb3[MonsterType.annihilationSphere]!.xp, isNull);
    });

    test('toda criatura sorteável, fora os grupos, tem XP', () {
      final semXp = [
        for (final m in _sorteaveis())
          if (!gruposLb3.containsKey(m) &&
              monstrosLb3[m]!.xp == null &&
              m != MonsterType.hydra &&
              m != MonsterType.annihilationSphere)
            m,
      ];
      expect(semXp, isEmpty);
    });

    test('carregado e covil', () {
      const e = EntradaLb3(1, '1', '1', tesouro: 'S (B+C)');
      expect(e.tesouroCarregado, 'S');
      expect(e.tesouroDoCovil, 'B+C');
      const so = EntradaLb3(1, '1', '1', tesouro: '(H)');
      expect(so.tesouroCarregado, isNull);
      expect(so.tesouroDoCovil, 'H');
      const nada = EntradaLb3(1, '1', '1');
      expect(nada.tesouroCarregado, isNull);
      expect(nada.tesouroDoCovil, isNull);
    });

    test('todo código de tesouro do índice é lido pela Tabela 9.5', () {
      final codigos = {
        for (final e in monstrosLb3.values) ...[
          ?e.tesouroCarregado,
          ?e.tesouroDoCovil,
        ],
      }.where((c) => !c.toLowerCase().contains('especial'));
      for (final c in codigos) {
        expect(
          () => TiposDeTesouro.sortear(c, dice: DiceRoller.withSeed(1)),
          returnsNormally,
          reason: c,
        );
      }
    });

    test('membros dos grupos têm XP, fora os aventureiros', () {
      for (final MapEntry(:key, :value) in gruposLb3.entries) {
        if (value.membrosPorD6 != null) continue;
        for (final p in value.partes) {
          expect(p.xp, isNotNull, reason: '$key ${p.nome}');
        }
        for (final v in value.variacoes) {
          expect(v.xp, isNotNull, reason: '$key ${v.nome}');
          if (v.aventureiro != null) expect(v.xpAventureiro, isNotNull);
        }
      }
      expect(gruposLb3[MonsterType.cultists]!.partes.last.xp, 305);
      // O Chefe da Guarda da caravana tem ficha própria (p. 184).
      expect(gruposLb3[MonsterType.merchants]!.partes.last.xp, 35);
    });
  });

  test('expressões do LB3: (1d6+1) × 10 e 4d6+10', () {
    final s = EncounterGenerationService(diceRoller: _Dados([3, 10]));
    expect(s.rollExpression('1d6+1x10'), 40);
    expect(s.rollExpression('4d6+10'), 20);
    expect(
      EncounterGenerationService.expressaoLegivel('1d6+1x10'),
      '(1d6+1) × 10',
    );
  });
}
