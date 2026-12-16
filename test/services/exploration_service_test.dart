import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:dungeon_forge/services/exploration_service.dart';
import 'package:dungeon_forge/models/exploration.dart';
import 'package:dungeon_forge/enums/exploration_enums.dart';

/// Proporção observada dentro de 5 desvios-padrão da probabilidade do livro.
/// Com 5 sigma, a chance de falha por acaso é menor que 1 em 1 milhão.
void expectProporcao(int sucessos, int n, double p, {String? reason}) {
  final sigma = sqrt(p * (1 - p) / n);
  expect(sucessos / n, closeTo(p, 5 * sigma), reason: reason);
}

void main() {
  group('ExplorationService', () {
    late ExplorationService service;

    setUp(() {
      service = ExplorationService();
    });

    group('Teste de Explorar - Regras Corretas', () {
      test(
        'deve retornar resultado de exploração com 1d6 para áreas selvagens',
        () {
          final result = service.exploreHex(isWilderness: true);
          expect(result, isA<ExplorationResult>());
          expect(result.hasDiscovery, isA<bool>());
          expect(result.description, isA<String>());
        },
      );

      test('deve retornar resultado de exploração em áreas civilizadas', () {
        final result = service.exploreHex(isWilderness: false);
        expect(result, isA<ExplorationResult>());
        expect(result.hasDiscovery, isA<bool>());
        expect(result.description, isA<String>());
      });

      test('deve ter 1 chance em 1d6 de descobrir algo em áreas selvagens '
          '(Guia Ermos p. 46)', () {
        var discoveries = 0;
        const trials = 20000;
        for (var i = 0; i < trials; i++) {
          if (service.exploreHex(isWilderness: true).hasDiscovery) {
            discoveries++;
          }
        }
        expectProporcao(discoveries, trials, 1 / 6);
      });

      // Guia Ermos p. 46 e 49: o Teste de Explorar é sempre 1 chance em 1d6;
      // o 1d8 só vale para o tipo de descoberta (tabela 4.3) em área
      // civilizada.
      test('chance de descoberta é 1 em 1d6 também em áreas civilizadas '
          '(Guia Ermos p. 46)', () {
        for (final wild in [true, false]) {
          expect(
            service
                .exploreHexWithRolls(
                  isWilderness: wild,
                  explorationRoll: 1,
                  discoveryRoll: 1,
                )
                .hasDiscovery,
            isTrue,
          );
          for (var roll = 2; roll <= 6; roll++) {
            expect(
              service
                  .exploreHexWithRolls(
                    isWilderness: wild,
                    explorationRoll: roll,
                    discoveryRoll: 1,
                  )
                  .hasDiscovery,
              isFalse,
            );
          }
        }
        var discoveries = 0;
        const trials = 20000;
        for (var i = 0; i < trials; i++) {
          if (service.exploreHex(isWilderness: false).hasDiscovery) {
            discoveries++;
          }
        }
        expectProporcao(discoveries, trials, 1 / 6);
      });

      test('tabela 4.3: 7-8 no 1d8 é Civilização (Guia Ermos p. 49)', () {
        for (final roll in [7, 8]) {
          final result = service.exploreHexWithRolls(
            isWilderness: false,
            explorationRoll: 1,
            discoveryRoll: roll,
          );
          expect(result.discoveryType, DiscoveryType.civilization);
        }
      });

      test('deve usar tabela 4.3 corretamente para áreas selvagens (1d6)', () {
        final distribution = <DiscoveryType, int>{};

        for (int i = 0; i < 1000; i++) {
          final result = service.exploreHex(isWilderness: true);
          if (result.hasDiscovery && result.discoveryType != null) {
            distribution[result.discoveryType!] =
                (distribution[result.discoveryType!] ?? 0) + 1;
          }
        }

        // Deve ter todos os tipos de descoberta para áreas selvagens
        expect(distribution.isNotEmpty, isTrue);
        expect(
          distribution.containsKey(DiscoveryType.ancestralDiscoveries),
          isTrue,
        );
        expect(distribution.containsKey(DiscoveryType.lairs), isTrue);
        expect(
          distribution.containsKey(DiscoveryType.riversRoadsIslands),
          isTrue,
        );
        expect(distribution.containsKey(DiscoveryType.castlesForts), isTrue);
        expect(
          distribution.containsKey(DiscoveryType.templesSanctuaries),
          isTrue,
        );
        expect(distribution.containsKey(DiscoveryType.naturalDangers), isTrue);

        // Civilização NÃO deve aparecer em áreas selvagens
        expect(distribution.containsKey(DiscoveryType.civilization), isFalse);
      });

      test(
        'deve usar tabela 4.3 corretamente para áreas civilizadas (1d8)',
        () {
          final distribution = <DiscoveryType, int>{};

          for (int i = 0; i < 1000; i++) {
            final result = service.exploreHex(isWilderness: false);
            if (result.hasDiscovery && result.discoveryType != null) {
              distribution[result.discoveryType!] =
                  (distribution[result.discoveryType!] ?? 0) + 1;
            }
          }

          // Deve ter todos os tipos de descoberta para áreas civilizadas
          expect(distribution.isNotEmpty, isTrue);
          expect(
            distribution.containsKey(DiscoveryType.ancestralDiscoveries),
            isTrue,
          );
          expect(distribution.containsKey(DiscoveryType.lairs), isTrue);
          expect(
            distribution.containsKey(DiscoveryType.riversRoadsIslands),
            isTrue,
          );
          expect(distribution.containsKey(DiscoveryType.castlesForts), isTrue);
          expect(
            distribution.containsKey(DiscoveryType.templesSanctuaries),
            isTrue,
          );
          expect(
            distribution.containsKey(DiscoveryType.naturalDangers),
            isTrue,
          );
          expect(distribution.containsKey(DiscoveryType.civilization), isTrue);
        },
      );
    });

    group('Teste de Seleção Manual de Tipo de Descoberta', () {
      test('deve gerar descoberta ancestral quando tipo for especificado', () {
        final result = service.exploreHexWithType(
          DiscoveryType.ancestralDiscoveries,
        );
        expect(result.hasDiscovery, isTrue);
        expect(result.discoveryType, DiscoveryType.ancestralDiscoveries);
        expect(result.description, contains('Descobertas Ancestrais'));
      });

      test('deve gerar covil quando tipo for especificado', () {
        final result = service.exploreHexWithType(DiscoveryType.lairs);
        expect(result.hasDiscovery, isTrue);
        expect(result.discoveryType, DiscoveryType.lairs);
        expect(result.description, contains('Covis'));
      });

      test('deve gerar rios/estradas/ilhas quando tipo for especificado', () {
        final result = service.exploreHexWithType(
          DiscoveryType.riversRoadsIslands,
        );
        expect(result.hasDiscovery, isTrue);
        expect(result.discoveryType, DiscoveryType.riversRoadsIslands);
        expect(result.description, contains('Rios, Estradas ou Ilhas'));
      });

      test('deve gerar castelos/fortes quando tipo for especificado', () {
        final result = service.exploreHexWithType(DiscoveryType.castlesForts);
        expect(result.hasDiscovery, isTrue);
        expect(result.discoveryType, DiscoveryType.castlesForts);
        expect(result.description, contains('Castelos e Fortes'));
      });

      test('deve gerar templos/santuários quando tipo for especificado', () {
        final result = service.exploreHexWithType(
          DiscoveryType.templesSanctuaries,
        );
        expect(result.hasDiscovery, isTrue);
        expect(result.discoveryType, DiscoveryType.templesSanctuaries);
        expect(result.description, contains('Templos e Santuários'));
      });

      test('deve gerar perigos naturais quando tipo for especificado', () {
        final result = service.exploreHexWithType(DiscoveryType.naturalDangers);
        expect(result.hasDiscovery, isTrue);
        expect(result.discoveryType, DiscoveryType.naturalDangers);
        expect(result.description, contains('Perigos Naturais'));
      });

      test('deve gerar civilização quando tipo for especificado', () {
        final result = service.exploreHexWithType(DiscoveryType.civilization);
        expect(result.hasDiscovery, isTrue);
        expect(result.discoveryType, DiscoveryType.civilization);
        expect(result.description, contains('Civilização'));
      });

      test(
        'deve gerar detalhes específicos para cada tipo de descoberta manual',
        () {
          final types = [
            DiscoveryType.ancestralDiscoveries,
            DiscoveryType.lairs,
            DiscoveryType.riversRoadsIslands,
            DiscoveryType.castlesForts,
            DiscoveryType.templesSanctuaries,
            DiscoveryType.naturalDangers,
            DiscoveryType.civilization,
          ];

          for (final type in types) {
            final result = service.exploreHexWithType(type);
            expect(result.hasDiscovery, isTrue);
            expect(result.discoveryType, type);
            expect(result.description, isNotEmpty);
          }
        },
      );
    });

    group('Teste de Descobertas Ancestrais - Tabela 4.4', () {
      test('deve gerar descoberta ancestral com 5 rolagens 1d6', () {
        final result = service.generateAncestralDiscovery();

        expect(result, isNotNull);
        expect(result.type, isA<AncestralThingType>());
        expect(result.condition, isA<AncestralCondition>());
        expect(result.material, isA<AncestralMaterial>());
        expect(result.state, isA<AncestralState>());
        expect(result.guardian, isA<AncestralGuardian>());
        expect(result.description, isNotEmpty);
      });

      test('deve gerar ruínas quando tipo ancestral for ruins', () {
        final result = service.generateRuin();

        expect(result, isNotNull);
        expect(result.type, isA<RuinType>());
        expect(result.description, isNotEmpty);
        expect(result.details, isNotEmpty);
      });

      test('deve gerar relíquias quando tipo ancestral for relics', () {
        final result = service.generateRelic();

        expect(result, isNotNull);
        expect(result.type, isA<RelicType>());
        expect(result.description, isNotEmpty);
        expect(result.details, isNotEmpty);
      });

      test('deve gerar objetos quando tipo ancestral for objects', () {
        final result = service.generateObject();

        expect(result, isNotNull);
        expect(result.type, isA<ObjectType>());
        expect(result.description, isNotEmpty);
        expect(result.details, isNotEmpty);
      });

      test('deve gerar vestígios quando tipo ancestral for vestiges', () {
        final result = service.generateVestige();

        expect(result, isNotNull);
        expect(result.type, isA<VestigeType>());
        expect(result.description, isNotEmpty);
        expect(result.details, isNotEmpty);
      });

      test('deve gerar ossadas quando tipo ancestral for ossuaries', () {
        final result = service.generateOssuary();

        expect(result, isNotNull);
        expect(result.type, isA<OssuaryType>());
        expect(result.description, isNotEmpty);
        expect(result.details, isNotEmpty);
      });

      test(
        'deve gerar itens mágicos quando tipo ancestral for magicalItems',
        () {
          final result = service.generateMagicalItem();

          expect(result, isNotNull);
          expect(result.type, isA<MagicalItemType>());
          expect(result.description, isNotEmpty);
          expect(result.details, isNotEmpty);
        },
      );
    });

    group('Teste de Covis - Tabela 4.13', () {
      test('deve gerar covil de monstros com 2 rolagens 1d6', () {
        final result = service.generateLair(terrain: HexTerrain.forest);

        expect(result, isNotNull);
        expect(result.type, isA<LairType>());
        expect(result.occupation, isA<LairOccupation>());
        expect(result.description, isNotEmpty);
      });

      test('deve gerar masmorra quando tipo for dungeons', () {
        final result = service.generateDungeon();

        expect(result, isNotNull);
        expect(result.entry, isNotEmpty);
        expect(result.floors, isA<int>());
        expect(result.rooms, isA<int>());
        expect(result.guardian, isNotEmpty);
        expect(result.description, isNotEmpty);
      });

      test('deve gerar caverna quando tipo for caves', () {
        final result = service.generateCave();

        expect(result, isNotNull);
        expect(result.entry, isNotEmpty);
        expect(result.inhabitant, isNotEmpty);
        expect(result.description, isNotEmpty);
      });

      test('deve gerar toca quando tipo for burrows', () {
        final result = service.generateBurrow();

        expect(result, isNotNull);
        expect(result.entry, isNotEmpty);
        expect(result.occupant, isNotEmpty);
        expect(result.treasure, isNotEmpty);
        expect(result.description, isNotEmpty);
      });

      test('deve gerar ninho quando tipo for nests', () {
        final result = service.generateNest();

        expect(result, isNotNull);
        expect(result.owner, isNotEmpty);
        expect(result.characteristic, isNotEmpty);
        expect(result.description, isNotEmpty);
      });

      test('deve gerar acampamento quando tipo for camps', () {
        final result = service.generateCamp();

        expect(result, isNotNull);
        expect(result.type, isNotEmpty);
        expect(result.special, isNotEmpty);
        expect(result.tents, isNotEmpty);
        expect(result.watch, isNotEmpty);
        expect(result.defenses, isNotEmpty);
        expect(result.description, isNotEmpty);
      });

      test('deve gerar tribo quando tipo for tribes', () {
        final result = service.generateTribe(HexTerrain.forest);

        expect(result, isNotNull);
        expect(result.type, isNotEmpty);
        expect(result.members, isA<int>());
        expect(result.soldiers, isA<int>());
        expect(result.leaders, isA<int>());
        expect(result.religious, isA<int>());
        expect(result.special, isA<int>());
        expect(result.description, isNotEmpty);
      });
    });

    group('Teste de Rios, Estradas e Ilhas - Tabela 4.25', () {
      test('deve gerar rio, estrada ou ilha baseado no terreno', () {
        final result = service.generateRiversRoadsIslands(
          isOcean: false,
          hasRiver: false,
        );

        expect(result, isNotNull);
        expect(result.type, isA<RiversRoadsIslandsType>());
        expect(result.description, isNotEmpty);
        expect(result.details, isNotEmpty);
      });

      test('deve gerar ilha quando hex for oceano', () {
        final result = service.generateRiversRoadsIslands(
          isOcean: true,
          hasRiver: false,
        );

        expect(result, isNotNull);
        expect(result.type, isA<RiversRoadsIslandsType>());
        expect(result.description, isNotEmpty);
        expect(result.details, isNotEmpty);
      });

      test('deve gerar rio quando hex tem rio', () {
        final result = service.generateRiversRoadsIslands(
          isOcean: false,
          hasRiver: true,
        );

        expect(result, isNotNull);
        expect(result.type, isA<RiversRoadsIslandsType>());
        expect(result.description, isNotEmpty);
        expect(result.details, isNotEmpty);
      });
    });

    group('Teste de Castelos e Fortes - Tabela 4.30', () {
      test('deve gerar castelo ou forte', () {
        final result = service.generateCastleFort(terrain: HexTerrain.plain);

        expect(result, isNotNull);
        expect(result.type, isA<CastleFortType>());
        expect(result.description, isNotEmpty);
        expect(result.details, isNotEmpty);
      });
    });

    group('Teste de Templos e Santuários - Tabela 4.33', () {
      test('deve gerar templo ou santuário', () {
        final result = service.generateTempleSanctuary();

        expect(result, isNotNull);
        expect(result.type, isA<TempleSanctuaryType>());
        expect(result.description, isNotEmpty);
        expect(result.details, isNotEmpty);
      });
    });

    group('Teste de Perigos Naturais - Tabela 4.38', () {
      test('deve gerar perigo natural baseado no terreno', () {
        final result = service.generateNaturalDanger(HexTerrain.forest);

        expect(result, isNotNull);
        expect(result.type, isA<NaturalDangerType>());
        expect(result.description, isNotEmpty);
      });
    });

    group('Teste de Civilização - Tabela 4.39', () {
      test('deve gerar civilização', () {
        final result = service.generateCivilization();

        expect(result, isNotNull);
        expect(result.type, isA<CivilizationType>());
        expect(result.description, isNotEmpty);
        expect(result.details, isNotEmpty);
      });

      test('deve gerar assentamento', () {
        final result = service.generateSettlement();

        expect(result, isNotNull);
        expect(result.type, isA<SettlementType>());
        expect(result.description, isNotEmpty);
        expect(result.details, isNotEmpty);
      });
    });

    group('Teste de Regras Específicas - Old Dragon RPG', () {
      test('deve seguir tabela 4.3 corretamente para áreas selvagens (1d6)', () {
        // Teste estatístico para verificar distribuição correta
        Map<DiscoveryType, int> distribution = {};
        const totalTests = 10000;

        for (int i = 0; i < totalTests; i++) {
          final result = service.exploreHex(isWilderness: true);
          if (result.hasDiscovery && result.discoveryType != null) {
            distribution[result.discoveryType!] =
                (distribution[result.discoveryType!] ?? 0) + 1;
          }
        }

        // Verificar que civilização NÃO aparece em áreas selvagens
        expect(distribution[DiscoveryType.civilization], isNull);

        // Verificar que pelo menos alguns tipos aparecem (devido à baixa probabilidade)
        expect(distribution.isNotEmpty, isTrue);

        // Verificar que apenas tipos válidos para áreas selvagens aparecem
        for (final type in distribution.keys) {
          expect(type, isNot(equals(DiscoveryType.civilization)));
        }
      });

      test(
        'deve seguir tabela 4.3 corretamente para áreas civilizadas (1d8)',
        () {
          // Teste estatístico para verificar distribuição correta
          Map<DiscoveryType, int> distribution = {};
          const totalTests = 10000;

          for (int i = 0; i < totalTests; i++) {
            final result = service.exploreHex(isWilderness: false);
            if (result.hasDiscovery && result.discoveryType != null) {
              distribution[result.discoveryType!] =
                  (distribution[result.discoveryType!] ?? 0) + 1;
            }
          }

          // Verificar que pelo menos alguns tipos aparecem (devido à baixa probabilidade)
          expect(distribution.isNotEmpty, isTrue);

          // Se civilização aparecer, deve ser apenas em áreas civilizadas
          if (distribution.containsKey(DiscoveryType.civilization)) {
            expect(distribution[DiscoveryType.civilization], greaterThan(0));
          }
        },
      );

      test(
        'deve ter probabilidade de descoberta 1/6 em qualquer área (Guia Ermos p. 46)',
        () {
          int wildernessDiscoveries = 0;
          int civilizedDiscoveries = 0;
          const totalTests = 10000;

          for (int i = 0; i < totalTests; i++) {
            final wildernessResult = service.exploreHex(isWilderness: true);
            final civilizedResult = service.exploreHex(isWilderness: false);

            if (wildernessResult.hasDiscovery) wildernessDiscoveries++;
            if (civilizedResult.hasDiscovery) civilizedDiscoveries++;
          }

          // 1/6 nos dois casos, com tolerância de 5 sigma
          expectProporcao(wildernessDiscoveries, totalTests, 1 / 6);
          expectProporcao(civilizedDiscoveries, totalTests, 1 / 6);
        },
      );

      test(
        'deve gerar detalhes específicos para cada tipo de descoberta ancestral',
        () {
          // Teste para verificar se os detalhes são gerados corretamente
          final ruin = service.generateRuin();
          expect(ruin.details, isNotEmpty);
          expect(ruin.details, isNot(equals('Detalhes da ruína')));

          final relic = service.generateRelic();
          expect(relic.details, isNotEmpty);
          expect(relic.details, isNot(equals('Detalhes da relíquia')));

          final object = service.generateObject();
          expect(object.details, isNotEmpty);
          expect(object.details, isNot(equals('Detalhes do objeto')));
        },
      );

      test(
        'deve gerar ocupantes específicos para tocas baseado no tipo de entrada',
        () {
          // Teste para verificar se os ocupantes são gerados corretamente
          final burrow = service.generateBurrow();
          expect(burrow.occupant, isNotEmpty);
          expect(burrow.occupant, isNot(equals('Ocupante da toca')));

          // Verificar se contém números (quantidade de criaturas)
          expect(burrow.occupant, matches(RegExp(r'\d+')));
        },
      );

      test('deve gerar tipos de tribo baseado no terreno', () {
        // Teste para verificar se os tipos de tribo são gerados corretamente
        final forestTribe = service.generateTribe(HexTerrain.forest);
        final mountainTribe = service.generateTribe(HexTerrain.mountain);
        final swampTribe = service.generateTribe(HexTerrain.swamp);

        expect(forestTribe.type, isNotEmpty);
        expect(mountainTribe.type, isNotEmpty);
        expect(swampTribe.type, isNotEmpty);

        // Verificar se os membros são números válidos
        expect(forestTribe.members, greaterThan(0));
        expect(mountainTribe.members, greaterThan(0));
        expect(swampTribe.members, greaterThan(0));
      });

      test('deve gerar perigos naturais específicos para cada terreno', () {
        // Teste para verificar se os perigos são gerados corretamente
        final forestDanger = service.generateNaturalDanger(HexTerrain.forest);
        final mountainDanger = service.generateNaturalDanger(
          HexTerrain.mountain,
        );
        final desertDanger = service.generateNaturalDanger(HexTerrain.desert);

        expect(forestDanger.type, isA<NaturalDangerType>());
        expect(mountainDanger.type, isA<NaturalDangerType>());
        expect(desertDanger.type, isA<NaturalDangerType>());

        expect(forestDanger.description, isNotEmpty);
        expect(mountainDanger.description, isNotEmpty);
        expect(desertDanger.description, isNotEmpty);
      });
    });

    group('Teste de Correção do Bug - Distribuição Correta', () {
      test(
        'deve ter distribuição correta de tipos de descoberta em exploração aleatória',
        () {
          final distribution = <DiscoveryType, int>{};
          const trials = 2000;

          for (int i = 0; i < trials; i++) {
            final result = service.exploreHex(isWilderness: true);
            if (result.hasDiscovery && result.discoveryType != null) {
              distribution[result.discoveryType!] =
                  (distribution[result.discoveryType!] ?? 0) + 1;
            }
          }

          // Verifica se todos os tipos aparecem (não apenas ancestral)
          expect(distribution.length, greaterThan(1));

          // Verifica se cada tipo tem pelo menos algumas ocorrências
          for (final type in DiscoveryType.values) {
            if (type != DiscoveryType.civilization) {
              // Civilização só em áreas civilizadas
              final count = distribution[type] ?? 0;
              expect(count, greaterThan(0), reason: 'Tipo $type não apareceu');
            }
          }
        },
      );

      // Tabela 4.3 (Guia Ermos p. 49): cada tipo tem 1 em 1d6 nos ermos.
      // O dado do tipo é testado direto, sem o filtro de 1 em 1d6, para a
      // amostra ser grande.
      test('deve ter distribuição equilibrada entre tipos de descoberta', () {
        final distribution = <DiscoveryType, int>{};
        const trials = 12000;
        final random = Random(42);

        for (var i = 0; i < trials; i++) {
          final result = service.exploreHexWithRolls(
            isWilderness: true,
            explorationRoll: 1,
            discoveryRoll: random.nextInt(6) + 1,
          );
          distribution[result.discoveryType!] =
              (distribution[result.discoveryType!] ?? 0) + 1;
        }

        expect(distribution.length, 6);
        for (final entry in distribution.entries) {
          expectProporcao(entry.value, trials, 1 / 6, reason: '${entry.key}');
        }
      });

      test('cada linha da tabela 4.3 cai num tipo só (Guia Ermos p. 49)', () {
        final seen = <DiscoveryType>{
          for (var roll = 1; roll <= 6; roll++)
            service
                .exploreHexWithRolls(
                  isWilderness: true,
                  explorationRoll: 1,
                  discoveryRoll: roll,
                )
                .discoveryType!,
        };
        expect(seen, hasLength(6));
        expect(seen, isNot(contains(DiscoveryType.civilization)));
      });
    });

    group('Teste de Detalhamento Completo dos Ermos', () {
      test('deve gerar detalhes completos para descobertas ancestrais', () {
        final result = service.generateDetailedAncestralDiscovery();

        expect(result, isNotNull);
        expect(result.type, isA<AncestralThingType>());
        expect(result.condition, isA<AncestralCondition>());
        expect(result.material, isA<AncestralMaterial>());
        expect(result.state, isA<AncestralState>());
        expect(result.guardian, isA<AncestralGuardian>());
        expect(result.description, isNotEmpty);
        expect(result.details, isNotEmpty);
      });

      test('deve gerar detalhes completos para ruínas', () {
        final result = service.generateDetailedRuin();

        expect(result, isNotNull);
        expect(result.type, isA<RuinType>());
        expect(result.description, isNotEmpty);
        expect(result.details, isNotEmpty);
        expect(result.size, isNotEmpty);
        expect(result.defenses, isNotEmpty);
      });

      test('deve gerar detalhes completos para relíquias', () {
        final result = service.generateDetailedRelic();

        expect(result, isNotNull);
        expect(result.type, isA<RelicType>());
        expect(result.description, isNotEmpty);
        expect(result.details, isNotEmpty);
        expect(result.condition, isNotEmpty);
      });

      test('deve gerar detalhes completos para objetos', () {
        final result = service.generateDetailedObject();

        expect(result, isNotNull);
        expect(result.type, isA<ObjectType>());
        expect(result.description, isNotEmpty);
        expect(result.details, isNotEmpty);
      });

      test('deve gerar detalhes completos para vestígios', () {
        final result = service.generateDetailedVestige();

        expect(result, isNotNull);
        expect(result.type, isA<VestigeType>());
        expect(result.description, isNotEmpty);
        expect(result.details, isNotEmpty);
      });

      test('deve gerar detalhes completos para ossadas', () {
        final result = service.generateDetailedOssuary();

        expect(result, isNotNull);
        expect(result.type, isA<OssuaryType>());
        expect(result.description, isNotEmpty);
        expect(result.details, isNotEmpty);
      });

      test('deve gerar detalhes completos para itens mágicos', () {
        final result = service.generateDetailedMagicalItem();

        expect(result, isNotNull);
        expect(result.type, isA<MagicalItemType>());
        expect(result.description, isNotEmpty);
        expect(result.details, isNotEmpty);
        expect(result.power, isNotEmpty);
      });

      test('deve gerar detalhes completos para covis', () {
        final result = service.generateDetailedLair(terrain: HexTerrain.forest);

        expect(result, isNotNull);
        expect(result.type, isA<LairType>());
        expect(result.occupation, isA<LairOccupation>());
        expect(result.description, isNotEmpty);
        expect(result.details, isNotEmpty);
        expect(result.occupant, isNotEmpty);
      });

      test('deve gerar detalhes completos para rios, estradas e ilhas', () {
        final result = service.generateDetailedRiversRoadsIslands();

        expect(result, isNotNull);
        expect(result.type, isA<RiversRoadsIslandsType>());
        expect(result.description, isNotEmpty);
        expect(result.details, isNotEmpty);
        expect(result.direction, isNotEmpty);
      });

      test('deve gerar detalhes completos para castelos e fortes', () {
        final result = service.generateDetailedCastleFort(
          terrain: HexTerrain.hill,
        );

        expect(result, isNotNull);
        expect(result.type, isA<CastleFortType>());
        expect(result.description, isNotEmpty);
        expect(result.details, isNotEmpty);
        // 4.30: a Torre só tem andares e o Forte só tem defesas.
        expect('${result.size}${result.defenses}', isNotEmpty);
        expect(result.occupants, isNotEmpty);
      });

      test('deve gerar detalhes completos para templos e santuários', () {
        final result = service.generateDetailedTempleSanctuary();

        expect(result, isNotNull);
        expect(result.type, isA<TempleSanctuaryType>());
        expect(result.description, isNotEmpty);
        expect(result.details, isNotEmpty);
        expect(result.deity, isNotEmpty);
        expect(result.occupants, isNotEmpty);
      });

      test('deve gerar detalhes completos para perigos naturais', () {
        final result = service.generateDetailedNaturalDanger(
          terrain: HexTerrain.mountain,
        );

        expect(result, isNotNull);
        expect(result.type, isA<NaturalDangerType>());
        expect(result.description, isNotEmpty);
        expect(result.details, isNotEmpty);
        expect(result.effects, isNotEmpty);
      });

      test('deve gerar detalhes completos para civilização', () {
        final result = service.generateDetailedCivilization();

        expect(result, isNotNull);
        expect(result.type, isA<CivilizationType>());
        expect(result.description, isNotEmpty);
        expect(result.details, isNotEmpty);
        expect(result.population, isNotEmpty);
        expect(result.government, isNotEmpty);
      });

      test('deve separar informações em seções distintas', () {
        final result = service.generateDetailedAncestralDiscovery();

        // Verifica se as informações estão separadas em seções
        expect(result.description, contains('Tipo:'));
        expect(result.description, contains('Condição:'));
        // O material da 4.4 entra na própria Condição ("Parcialmente
        // cobertas de cinzas"), sem linha à parte (Guia Ermos p. 50).
        expect(result.description, isNot(contains('Material:')));
        expect(result.description, contains('Estado:'));
        expect(result.description, contains('Guardião:'));
      });

      test('deve citar a tabela usada nos detalhes', () {
        final result = service.generateDetailedRuin();

        expect(result.description, isNotEmpty);
        expect(result.details, contains('Tabela 4.5'));
      });

      test('deve gerar resultados diferentes em múltiplas execuções', () {
        final results = <String>{};

        for (int i = 0; i < 10; i++) {
          final result = service.generateDetailedAncestralDiscovery();
          results.add(result.description);
        }

        // Deve ter pelo menos algumas variações
        expect(results.length, greaterThan(1));
      });
    });
  });
}
