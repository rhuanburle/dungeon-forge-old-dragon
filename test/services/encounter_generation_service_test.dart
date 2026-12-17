// test/services/encounter_generation_service_test.dart
//
// Regras do OD2 Guia de Campanha: Ermos:
// - Apêndice C (pp. 86-97): tabelas A13, "Número de Encontro",
//   "Encontros em Oceanos".
// - Capítulo 3 (pp. 38-39): Tabela 3.1, periculosidade e frequência.

import 'package:dungeon_forge/enums/table_enums.dart';
import 'package:dungeon_forge/models/aproximacao.dart';
import 'package:dungeon_forge/models/encounter_generation.dart';
import 'package:dungeon_forge/services/encounter_generation_service.dart';
import 'package:dungeon_forge/utils/dice_roller.dart';
import 'package:flutter_test/flutter_test.dart';

/// Rolador com resultados predefinidos. Registra cada dado pedido.
class FakeDiceRoller extends DiceRoller {
  FakeDiceRoller(List<int> results) : _results = List.of(results);

  final List<int> _results;
  final List<String> calls = [];

  @override
  int roll(DiceRoll diceRoll) {
    calls.add('${diceRoll.quantity}d${diceRoll.type.sides}');
    if (_results.isEmpty) {
      throw StateError('Sem resultados para $diceRoll (chamadas: $calls)');
    }
    final value = _results.removeAt(0);
    expect(value, inInclusiveRange(diceRoll.min, diceRoll.max));
    return value;
  }

  bool get exhausted => _results.isEmpty;
}

EncounterGeneration generate(
  List<int> rolls, {
  required TerrainType terrain,
  PartyLevel level = PartyLevel.beginners,
  DifficultyLevel difficulty = DifficultyLevel.challenging,
  TerrainType? neighbor,
  FakeDiceRoller? roller,
}) {
  final dice = roller ?? FakeDiceRoller(rolls);
  final service = EncounterGenerationService(diceRoller: dice);
  final encounter = service.generateEncounter(
    EncounterGenerationRequest(
      terrainType: terrain,
      difficultyLevel: difficulty,
      partyLevel: level,
      neighborTerrain: neighbor,
    ),
  );
  expect(dice.exhausted, isTrue, reason: 'sobraram resultados: ${dice.calls}');
  return encounter;
}

void main() {
  group('Quantidade vem da célula (Guia Ermos p. 86, Número de Encontro)', () {
    test('Planícies 1º-2º, 8 = Orc (2d4) (p. 88)', () {
      final e = generate([8, 6], terrain: TerrainType.plains);
      expect(e.monsterType, MonsterType.orc);
      expect(e.quantityExpression, '2d4');
      expect(e.quantity, 6);
      expect(e.isSolitary, isFalse);
      expect(e.quantityLabel, '2d4 = 6');
      expect(e.chain.single.dice, '1d12');
    });

    test('Troll tem quantidade diferente em cada célula (pp. 88, 91)', () {
      final plains = generate(
        [8, 2],
        terrain: TerrainType.plains,
        level: PartyLevel.heroic,
      );
      expect(plains.quantityExpression, '1d3');

      final swamps = generate(
        [3, 10],
        terrain: TerrainType.swamps,
        level: PartyLevel.advanced,
      );
      expect(swamps.monsterType, MonsterType.troll);
      expect(swamps.quantityExpression, '4d4');
      expect(swamps.quantity, 10);
    });

    test('sem número = solitário: Basilisco (p. 88)', () {
      final e = generate(
        [9],
        terrain: TerrainType.plains,
        level: PartyLevel.heroic,
      );
      expect(e.monsterType, MonsterType.basilisk);
      expect(e.isSolitary, isTrue);
      expect(e.quantity, 1);
      expect(e.quantityLabel, 'Solitário');
    });

    test('Treant (1d4) não é mais solitário (p. 88)', () {
      final e = generate(
        [6, 3],
        terrain: TerrainType.plains,
        level: PartyLevel.advanced,
      );
      expect(e.monsterType, MonsterType.treant);
      expect(e.isSolitary, isFalse);
      expect(e.quantity, 3);
    });

    test('Dragões são solitários (p. 88)', () {
      final e = generate([12], terrain: TerrainType.plains);
      expect(e.monsterType, MonsterType.youngBlueDragon);
      expect(e.isSolitary, isTrue);
    });
  });

  group('Células corrigidas', () {
    test('Montanhas 6º+, 10 = Gigante da Colina (1d4) (p. 90)', () {
      final e = generate(
        [10, 4],
        terrain: TerrainType.mountains,
        level: PartyLevel.advanced,
      );
      expect(e.monsterType, MonsterType.hillGiant);
      expect(e.quantity, 4);
    });

    test('Geleiras 3º-5º, 3 = Orc (6d6) (p. 92)', () {
      final e = generate(
        [3, 21],
        terrain: TerrainType.glaciers,
        level: PartyLevel.heroic,
      );
      expect(e.monsterType, MonsterType.orc);
      expect(e.quantityExpression, '6d6');
      expect(e.quantity, 21);
    });

    test('Deserto 3º-5º, 9 = Ogro (1d6) e 10 = Verme Escarlate (p. 93)', () {
      final ogre = generate(
        [9, 5],
        terrain: TerrainType.deserts,
        level: PartyLevel.heroic,
      );
      expect(ogre.monsterType, MonsterType.ogre);
      expect(ogre.quantityExpression, '1d6');

      final worm = generate(
        [10],
        terrain: TerrainType.deserts,
        level: PartyLevel.heroic,
      );
      expect(worm.monsterType, MonsterType.scarletWorm);
      expect(worm.isSolitary, isTrue);
    });
  });

  group('Jogue na Tabela ... rola de verdade na subtabela', () {
    test(
      'Animais usa a coluna do terreno: Planície 3 = Hiena (pp. 88, 97)',
      () {
        final e = generate([1, 3], terrain: TerrainType.plains);
        expect(e.monsterType, MonsterType.hyena);
        expect(e.chain.map((s) => s.shortName), ['Planícies', 'Animais']);
        expect(e.chain[1].dice, '1d6');
        expect(e.chainDescription, 'Planícies → Animais → Hiena');
        expect(e.isSolitary, isTrue);
      },
    );

    test('Animais em Montanha 4 = Dente-de-Sabre (p. 97)', () {
      final e = generate([1, 4], terrain: TerrainType.mountains);
      expect(e.monsterType, MonsterType.sabertooth);
    });

    test(
      'Qualquer II usa a coluna II e o dado da dificuldade (pp. 88, 95)',
      () {
        final e = generate(
          [4, 10, 5],
          terrain: TerrainType.plains,
          level: PartyLevel.heroic,
          difficulty: DifficultyLevel.medium,
        );
        expect(e.monsterType, MonsterType.troll);
        expect(e.quantityExpression, '1d8');
        expect(e.quantity, 5);
        expect(e.chain.map((s) => s.dice), ['1d10', '1d10']);
        expect(e.chainDescription, 'Planícies → Qualquer II → Troll');
      },
    );

    test('linha 11 da coluna 1º-2º manda para Qualquer II (p. 88)', () {
      final e = generate([11, 1, 7], terrain: TerrainType.plains);
      expect(e.chain[1].shortName, 'Qualquer II');
      expect(e.monsterType, MonsterType.wereRat);
      expect(e.quantityExpression, '1d8');
    });

    test('Humanos usa a coluna do nível do grupo (pp. 88, 96)', () {
      final e = generate(
        // 5 Humanos, 2d6 = 4, e 1d6 = 3 na Tabela A6.1 do LB3 (p. 181).
        [5, 4, 3],
        terrain: TerrainType.plains,
        level: PartyLevel.advanced,
      );
      expect(e.monsterType, MonsterType.experiencedAdventurers);
      expect(e.chain[1].dice, '2d6');
      expect(e.quantityUnspecified, isFalse);
      expect(e.isSolitary, isFalse);
      expect(e.quantity, 4);
      expect(e.quantityLabel, '4 no grupo');
      expect(e.bookReference, 'Livro III, p. 181');
    });

    test('Humanos 12 manda para a coluna Especial (p. 96)', () {
      // Homens das Cavernas: 2d4 = 7 e um Campeão (LB3 p. 187).
      final e = generate([5, 12, 2, 7], terrain: TerrainType.plains);
      expect(e.quantity, 8);
      expect(e.monsterType, MonsterType.caveMen);
      expect(e.chain.map((s) => s.shortName), [
        'Planícies',
        'Humanos',
        'Humanos (Especial)',
      ]);
    });

    test('cadeia longa: Qualquer I → Humanos → Especial (pp. 89, 95, 96)', () {
      // Fanáticos: (1d6+1) × 10 com 1d6 = 3, mais o Líder (LB3 p. 185).
      final e = generate([4, 5, 2, 7, 3], terrain: TerrainType.hills);
      expect(e.monsterType, MonsterType.fanatics);
      expect(e.chain.length, 4);
      expect(
        e.chainDescription,
        'Colinas → Qualquer I → Humanos → Humanos (Especial) → Fanáticos',
      );
    });

    test('Extraplanar II rola 1d8 na coluna II (pp. 88, 96)', () {
      final e = generate(
        [7, 2],
        terrain: TerrainType.plains,
        level: PartyLevel.heroic,
      );
      expect(e.monsterType, MonsterType.flyingPolyp);
      expect(e.chain[1].dice, '1d8');
      expect(e.isSolitary, isTrue);
    });

    test('terreno Extraplanar usa sempre 1d8 (p. 96)', () {
      final e = generate(
        [8],
        terrain: TerrainType.extraplanar,
        level: PartyLevel.advanced,
        difficulty: DifficultyLevel.easy,
      );
      expect(e.monsterType, MonsterType.cerberus);
      expect(e.chain.single.dice, '1d8');
    });
  });

  group('Hidra (Guia Ermos p. 91)', () {
    test('1º-2º: 5 cabeças fixas', () {
      final e = generate([10], terrain: TerrainType.swamps);
      expect(e.hydraHeads, 5);
      expect(e.monsterName, 'Hidra (5 cabeças)');
      expect(e.isSolitary, isTrue);
    });

    test('3º-5º: 5+1d3 cabeças', () {
      final e = generate(
        [10, 2],
        terrain: TerrainType.swamps,
        level: PartyLevel.heroic,
      );
      expect(e.hydraHeadsExpression, '5+1d3');
      expect(e.hydraHeads, 7);
    });

    test('6º+: 8+1d4 cabeças', () {
      final e = generate(
        [10, 4],
        terrain: TerrainType.swamps,
        level: PartyLevel.advanced,
      );
      expect(e.hydraHeads, 12);
    });
  });

  group('Oceanos (Guia Ermos p. 86)', () {
    test('sem vizinho usa a A13.9', () {
      final e = generate([2, 3], terrain: TerrainType.oceans);
      expect(e.terrainType, TerrainType.oceans);
      expect(e.tableTerrain, TerrainType.any);
      expect(e.monsterType, MonsterType.goblin);
    });

    test('com vizinho usa a tabela do vizinho, inclusive os animais', () {
      final e = generate(
        [1, 3],
        terrain: TerrainType.oceans,
        neighbor: TerrainType.forests,
      );
      expect(e.tableTerrain, TerrainType.forests);
      expect(e.monsterType, MonsterType.wolf);
    });
  });

  group('Dado pela dificuldade (Guia Ermos p. 86)', () {
    for (final difficulty in [
      DifficultyLevel.easy,
      DifficultyLevel.medium,
      DifficultyLevel.challenging,
    ]) {
      test('${difficulty.description} usa 1d${difficulty.diceSides}', () {
        final service = EncounterGenerationService();
        for (var i = 0; i < 200; i++) {
          final e = service.generateEncounter(
            EncounterGenerationRequest(
              terrainType: TerrainType.plains,
              difficultyLevel: difficulty,
              partyLevel: PartyLevel.beginners,
            ),
          );
          expect(e.roll, inInclusiveRange(1, difficulty.diceSides));
          expect(e.chain.first.dice, '1d${difficulty.diceSides}');
        }
      });
    }
  });

  test('todas as combinações geram encontro válido', () {
    final service = EncounterGenerationService();
    for (final terrain in TerrainType.values) {
      for (final level in PartyLevel.values) {
        for (final difficulty in [
          DifficultyLevel.easy,
          DifficultyLevel.medium,
          DifficultyLevel.challenging,
        ]) {
          for (var i = 0; i < 30; i++) {
            final e = service.generateEncounter(
              EncounterGenerationRequest(
                terrainType: terrain,
                difficultyLevel: difficulty,
                partyLevel: level,
              ),
            );
            expect(e.chain, isNotEmpty);
            expect(e.quantity, greaterThan(0));
            expect(e.chain.last.result, isNot(startsWith('Jogue')));
          }
        }
      }
    }
  });

  group('rollExpression', () {
    test('expressões do livro', () {
      final service = EncounterGenerationService(
        diceRoller: FakeDiceRoller([25, 3]),
      );
      expect(service.rollExpression('10d4'), 25);
      expect(service.rollExpression('8+1d4'), 11);
      expect(service.rollExpression('5'), 5);
      expect(() => service.rollExpression('abc'), throwsFormatException);
    });
  });

  group('Ajuste de quantidade (Guia Ermos p. 86: ±50%)', () {
    const base = EncounterGeneration(
      terrainType: TerrainType.plains,
      difficultyLevel: DifficultyLevel.challenging,
      partyLevel: PartyLevel.beginners,
      roll: 8,
      monsterType: MonsterType.orc,
      quantity: 6,
      isSolitary: false,
      quantityExpression: '2d4',
    );

    test('aplica até 50%', () {
      expect(base.getAdjustedQuantity(0.5), 9);
      expect(base.getAdjustedQuantity(-0.5), 3);
    });

    test('limita a 50%', () {
      expect(base.getAdjustedQuantity(1.0), 9);
      expect(base.getAdjustedQuantity(-1.0), 3);
    });
  });

  group('Teste de encontro aleatório (Tabela 3.1, Guia Ermos p. 38)', () {
    test('dado por terreno', () {
      expect(
        EncounterGenerationService.encounterCheckDie(TerrainType.plains),
        6,
      );
      expect(
        EncounterGenerationService.encounterCheckDie(TerrainType.hills),
        6,
      );
      expect(
        EncounterGenerationService.encounterCheckDie(TerrainType.forests),
        10,
      );
      expect(
        EncounterGenerationService.encounterCheckDie(TerrainType.mountains),
        10,
      );
      expect(
        EncounterGenerationService.encounterCheckDie(TerrainType.deserts),
        8,
      );
      expect(
        EncounterGenerationService.encounterCheckDie(TerrainType.glaciers),
        8,
      );
      expect(
        EncounterGenerationService.encounterCheckDie(TerrainType.swamps),
        8,
      );
      expect(
        EncounterGenerationService.encounterCheckDie(TerrainType.subterranean),
        isNull,
      );
      expect(
        EncounterGenerationService.encounterCheckDie(TerrainType.oceans),
        isNull,
      );
    });

    test('chances por periculosidade: Normal 1, Perigoso 1-2, Extremo 1-3', () {
      expect(DangerLevel.normal.chances, 1);
      expect(DangerLevel.dangerous.chances, 2);
      expect(DangerLevel.extreme.chances, 3);
    });

    test('exemplo do livro: planície extrema, 1-3 em 1d6 (p. 39)', () {
      final roller = FakeDiceRoller([3, 4]);
      final service = EncounterGenerationService(diceRoller: roller);
      final hit = service.checkForEncounter(
        terrain: TerrainType.plains,
        danger: DangerLevel.extreme,
      );
      expect(hit.dice, '1d6');
      expect(hit.chanceLabel, '1-3 chances em 1d6');
      expect(hit.hasEncounter, isTrue);
      final miss = service.checkForEncounter(
        terrain: TerrainType.plains,
        danger: DangerLevel.extreme,
      );
      expect(miss.hasEncounter, isFalse);
    });

    test('exemplo do livro: montanha perigosa, 1-2 em 1d10 (p. 39)', () {
      final service = EncounterGenerationService(
        diceRoller: FakeDiceRoller([2]),
      );
      final check = service.checkForEncounter(
        terrain: TerrainType.mountains,
        danger: DangerLevel.dangerous,
      );
      expect(check.dice, '1d10');
      expect(check.hasEncounter, isTrue);
    });

    test(
      'frequência: 1 teste por Hex + extra ao Explorar e ao Caçar (p. 39)',
      () {
        final service = EncounterGenerationService(
          diceRoller: FakeDiceRoller([5, 5, 5]),
        );
        final checks = service.checksForHex(
          terrain: TerrainType.deserts,
          danger: DangerLevel.normal,
          exploring: true,
          hunting: true,
        );
        expect(checks.map((c) => c.reason), [
          EncounterCheckReason.enteredHex,
          EncounterCheckReason.explore,
          EncounterCheckReason.hunt,
        ]);
        expect(checks.every((c) => c.dice == '1d8'), isTrue);
      },
    );

    test('terreno sem chance na Tabela 3.1 lança erro', () {
      final service = EncounterGenerationService();
      expect(
        () => service.checkForEncounter(
          terrain: TerrainType.subterranean,
          danger: DangerLevel.normal,
        ),
        throwsArgumentError,
      );
    });
  });

  group('Extraplanar usa 1d8 fixo (Guia Ermos p. 96)', () {
    test('a dificuldade não muda o dado e o encontro diz 1d8', () {
      for (final d in [DifficultyLevel.easy, DifficultyLevel.challenging]) {
        final e = generate(
          [8],
          terrain: TerrainType.extraplanar,
          difficulty: d,
          level: PartyLevel.advanced,
        );
        expect(e.monsterType, MonsterType.cerberus);
        expect(e.usesDifficulty, isFalse);
        expect(e.tableDice, '1d8');
        expect(e.generateDescription(), contains('Dado da tabela: 1d8'));
      }
    });

    test('nos demais terrenos o dado é o da dificuldade', () {
      final e = generate(
        [3, 2],
        terrain: TerrainType.plains,
        difficulty: DifficultyLevel.easy,
      );
      expect(e.usesDifficulty, isTrue);
      expect(e.tableDice, '1d6');
    });
  });

  group('Ajuste gravado na rolagem (Guia Ermos p. 86)', () {
    EncounterGeneration rolar(double ajuste, List<int> dados) {
      final service = EncounterGenerationService(
        diceRoller: FakeDiceRoller(dados),
      );
      return service.generateEncounter(
        EncounterGenerationRequest(
          terrainType: TerrainType.plains,
          difficultyLevel: DifficultyLevel.challenging,
          partyLevel: PartyLevel.beginners,
          quantityAdjustment: ajuste,
        ),
      );
    }

    test('o encontro guarda o ajuste e a quantidade ajustada', () {
      final e = rolar(0.5, [8, 6]); // Orc (2d4) = 6
      expect(e.quantityAdjustment, 0.5);
      expect(e.adjustedQuantity, 9);
      expect(e.isAdjusted, isTrue);
      final menos = rolar(-0.5, [8, 6]);
      expect(menos.adjustedQuantity, 3);
    });

    test('solitários não mudam', () {
      final e = rolar(0.5, [12]); // Dragão Azul Jovem
      expect(e.isSolitary, isTrue);
      expect(e.adjustedQuantity, 1);
      expect(e.isAdjusted, isFalse);
    });

    test('o pedido não aceita mais que 50%', () {
      expect(
        () => EncounterGenerationRequest(
          terrainType: TerrainType.plains,
          difficultyLevel: DifficultyLevel.easy,
          partyLevel: PartyLevel.beginners,
          quantityAdjustment: 0.6,
        ),
        throwsA(isA<AssertionError>()),
      );
    });

    test('copyWith consegue tirar o terreno vizinho', () {
      const pedido = EncounterGenerationRequest(
        terrainType: TerrainType.oceans,
        difficultyLevel: DifficultyLevel.easy,
        partyLevel: PartyLevel.beginners,
        neighborTerrain: TerrainType.hills,
      );
      expect(pedido.copyWith().neighborTerrain, TerrainType.hills);
      expect(
        pedido.copyWith(clearNeighborTerrain: true).neighborTerrain,
        isNull,
      );
    });
  });

  group('Fonte cobre a cadeia inteira', () {
    test('Planícies → Animais cita pp. 88 e 97', () {
      final e = generate([1, 3], terrain: TerrainType.plains);
      expect(e.source, 'Guia de Campanha: Ermos, pp. 88 e 97');
    });

    test('uma tabela só cita uma página', () {
      final e = generate([8, 6], terrain: TerrainType.plains);
      expect(e.source, 'Guia de Campanha: Ermos, p. 88');
    });

    test('cadeia de quatro tabelas', () {
      // Fanáticos: (1d6+1) × 10 com 1d6 = 3, mais o Líder (LB3 p. 185).
      final e = generate([4, 5, 2, 7, 3], terrain: TerrainType.hills);
      expect(e.source, 'Guia de Campanha: Ermos, pp. 89, 95 e 96');
    });
  });

  group('Um encontro por teste positivo (Guia Ermos p. 39)', () {
    test('dois testes positivos trazem dois encontros', () {
      // Testes: Hex 1 (encontro), Explorar 5 (nada), Caçar 2 (encontro).
      // Encontros: Orc (2d4) = 6 e Goblin (1d6) = 4.
      final service = EncounterGenerationService(
        diceRoller: FakeDiceRoller([1, 5, 2, 8, 6, 3, 4]),
      );
      final testes = service.checksForHex(
        terrain: TerrainType.plains,
        danger: DangerLevel.dangerous,
        exploring: true,
        hunting: true,
      );
      expect(testes.map((t) => t.hasEncounter), [true, false, true]);
      final encontros = service.encountersForChecks(
        testes,
        const EncounterGenerationRequest(
          terrainType: TerrainType.plains,
          difficultyLevel: DifficultyLevel.challenging,
          partyLevel: PartyLevel.beginners,
        ),
      );
      expect(encontros.map((e) => e.monsterType), [
        MonsterType.orc,
        MonsterType.goblin,
      ]);
    });

    test('nenhum teste positivo, nenhum encontro', () {
      final service = EncounterGenerationService(
        diceRoller: FakeDiceRoller([6]),
      );
      final testes = service.checksForHex(
        terrain: TerrainType.plains,
        danger: DangerLevel.normal,
      );
      expect(
        service.encountersForChecks(
          testes,
          const EncounterGenerationRequest(
            terrainType: TerrainType.plains,
            difficultyLevel: DifficultyLevel.easy,
            partyLevel: PartyLevel.beginners,
          ),
        ),
        isEmpty,
      );
    });
  });

  group('Masmorra: 1 em 1d6 a cada 2 turnos (LB1 p. 72)', () {
    test('sem barulho nem luz, só o 1 traz encontro', () {
      final service = EncounterGenerationService(
        diceRoller: FakeDiceRoller([1, 2]),
      );
      final hit = service.checkDungeon();
      expect(hit.dice, '1d6');
      expect(hit.chanceLabel, '1 chance em 1d6');
      expect(hit.reason, EncounterCheckReason.dungeonTurns);
      expect(hit.danger, isNull);
      expect(hit.hasEncounter, isTrue);
      expect(service.checkDungeon().hasEncounter, isFalse);
    });

    test('barulho alto ou luz sobe para 1-2', () {
      final service = EncounterGenerationService(
        diceRoller: FakeDiceRoller([2, 3]),
      );
      final hit = service.checkDungeon(noiseOrLight: true);
      expect(hit.chanceLabel, '1-2 chances em 1d6');
      expect(hit.hasEncounter, isTrue);
      expect(service.checkDungeon(noiseOrLight: true).hasEncounter, isFalse);
    });
  });

  group('Aproximação: distância (LB2 p.84), surpresa (LB1 p.80), reação', () {
    AproximacaoDoEncontro rolar(TerrainType t, List<int> dados) {
      final fake = FakeDiceRoller(dados);
      final a = EncounterGenerationService(diceRoller: fake).rollApproach(t);
      expect(fake.exhausted, isTrue);
      return a;
    }

    test('masmorra: 1d6 × 3 metros', () {
      final a = rolar(TerrainType.subterranean, [5, 3, 4, 8]);
      expect(a.metros, 15);
      expect(a.distancia, '15 m, 1d6 × 3 m: 5');
    });

    test('ermos abertos e água: 4d6 × 10; fechados: 1d6 × 10', () {
      for (final t in [
        TerrainType.plains,
        TerrainType.hills,
        TerrainType.glaciers,
        TerrainType.deserts,
        TerrainType.oceans,
      ]) {
        expect(rolar(t, [12, 3, 4, 8]).metros, 120, reason: t.name);
      }
      for (final t in [
        TerrainType.mountains,
        TerrainType.forests,
        TerrainType.swamps,
      ]) {
        expect(rolar(t, [2, 3, 4, 8]).metros, 20, reason: t.name);
      }
    });

    test('sem distância no livro, só surpresa e reação', () {
      final a = rolar(TerrainType.any, [3, 4, 8]);
      expect(a.metros, isNull);
      expect(a.distancia, contains('critério do Mestre'));
    });

    test('surpresa com 1-2 em 1d6, ou 1-3 com o outro escondido', () {
      expect(AproximacaoDoEncontro.surpreso(2), isTrue);
      expect(AproximacaoDoEncontro.surpreso(3), isFalse);
      expect(AproximacaoDoEncontro.surpreso(3, outroEscondido: true), isTrue);
      final a = rolar(TerrainType.subterranean, [1, 5, 2, 8]);
      expect(a.surpresa, contains('Os monstros são pegos de surpresa'));
    });

    test('um 3 na surpresa depende do outro lado escondido (LB1 p.80)', () {
      // Distância 1d6, surpresa do grupo 3, dos monstros 5, reação 2d6.
      final a = rolar(TerrainType.subterranean, [1, 3, 5, 8]);
      expect(a.surpresa, isNot(contains('Ninguém é surpreendido')));
      expect(
        a.surpresa,
        contains('Com 3, o grupo é surpreendido se os monstros'),
      );
      final b = rolar(TerrainType.subterranean, [1, 1, 3, 8]);
      expect(b.surpresa, contains('O grupo é pego de surpresa'));
      expect(b.surpresa, contains('Com 3, os monstros são surpreendidos'));
      final c = rolar(TerrainType.subterranean, [1, 4, 6, 8]);
      expect(c.surpresa, endsWith('Ninguém é surpreendido.'));
    });

    test('faixas da Tabela 6.15 de reação (LB2 p.84)', () {
      String faixa(int n) =>
          AproximacaoDoEncontro.faixaDaReacao(n).split(':').first;
      expect(
        [for (var n = 2; n <= 13; n++) faixa(n)],
        [
          'Hostil',
          'Hostil',
          'Ameaça',
          'Ameaça',
          'Ameaça',
          'Neutralidade',
          'Neutralidade',
          'Neutralidade',
          'Indiferente',
          'Indiferente',
          'Amigável',
          'Amigável',
        ],
      );
    });
  });
}
