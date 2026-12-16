import 'package:test/test.dart';
import 'package:dungeon_forge/services/exploration_service.dart';
import 'package:dungeon_forge/enums/exploration_enums.dart';

int _population(String text) => int.parse(
  RegExp(
    r'^([\d.]+) habitantes',
  ).firstMatch(text)!.group(1)!.replaceAll('.', ''),
);

void main() {
  late ExplorationService service;

  setUp(() => service = ExplorationService());

  group('Tabela 4.39 - Civilização (Guia Ermos p. 73)', () {
    test('coluna Tipo: 1-2 Assentamento, 3 Aldeia, 4 Vila, 5 Cidade, '
        '6 Metrópole', () {
      const expected = [
        CivilizationType.settlement,
        CivilizationType.settlement,
        CivilizationType.village,
        CivilizationType.town,
        CivilizationType.city,
        CivilizationType.metropolis,
      ];
      for (var roll = 1; roll <= 6; roll++) {
        final result = service.generateCivilizationWithRolls(
          typeRoll: roll,
          columnRoll: 1,
        );
        expect(result.type, expected[roll - 1]);
      }
    });

    test('população de Aldeia, Vila, Cidade e Metrópole segue a coluna', () {
      const village = [200, 250, 300, 350, 400, 450];
      const town = [500, 600, 700, 800, 900, 1000];
      const city = [2000, 3000, 4000, 5000, 6000];
      const metropolis = [10000, 20000, 30000, 40000, 50000];
      for (var roll = 1; roll <= 6; roll++) {
        int pop(int typeRoll) => _population(
          service
              .generateCivilizationWithRolls(
                typeRoll: typeRoll,
                columnRoll: roll,
              )
              .population,
        );
        expect(pop(3), village[roll - 1]);
        expect(pop(4), town[roll - 1]);
        if (roll < 6) {
          expect(pop(5), city[roll - 1]);
          expect(pop(6), metropolis[roll - 1]);
        } else {
          // 6+1d4 x 1.000 e 6+1d4 x 10.000
          expect(pop(5), inInclusiveRange(7000, 10000));
          expect(pop(5) % 1000, 0);
          expect(pop(6), inInclusiveRange(70000, 100000));
          expect(pop(6) % 10000, 0);
        }
      }
    });

    test('Assentamento usa a coluna Assentamento e a tabela 4.40 '
        '(Guia Ermos p. 73-74)', () {
      for (var roll = 1; roll <= 6; roll++) {
        final result = service.generateCivilizationWithRolls(
          typeRoll: 1,
          columnRoll: roll,
        );
        expect(result.settlementType, SettlementType.values[roll - 1]);
        expect(result.settlementDetail, isNotEmpty);
        if (roll == 6) {
          // Povoado: 1d10 x 10 habitantes
          final pop = _population(result.population);
          expect(pop, inInclusiveRange(10, 100));
          expect(pop % 10, 0);
        } else {
          expect(result.details, contains('Tabela 4.40'));
          expect(result.details, isNot(contains('Tabela 4.41')));
        }
      }
    });

    test('coluna Minas de Extração da 4.40', () {
      final result = service.generateCivilizationWithRolls(
        typeRoll: 1,
        columnRoll: 1,
      );
      expect(
        result.settlementDetail,
        anyOf(
          'Minas de argila',
          'Minas de pedras',
          'Minas de ferro',
          'Minas de cobre',
          'Minas de ouro',
          'Minas de gemas',
        ),
      );
    });
  });

  group('Tabela 4.40 - Assentamentos (Guia Ermos p. 74)', () {
    test('todos os tipos aparecem', () {
      final seen = <SettlementType>{};
      for (var i = 0; i < 200; i++) {
        final result = service.generateSettlement();
        expect(result.details, isNotEmpty);
        seen.add(result.type);
      }
      expect(seen.length, SettlementType.values.length);
    });
  });

  group('Tabela 4.41 - Detalhando Povoados (Guia Ermos p. 74)', () {
    test('povoados trazem cada coluna rolada à parte', () {
      for (var i = 0; i < 60; i++) {
        final result = service.generateCivilizationWithRolls(
          typeRoll: 3 + i % 4,
          columnRoll: 1 + i % 6,
        );
        final details = result.details;
        expect(details, contains('Nível Tecnológico'));
        expect(
          [
            'Tribal/Selvagem',
            'Era do bronze',
            'Medieval',
            'Renascimento',
          ].any(details.contains),
          isTrue,
        );
        expect(['Ordeiro', 'Neutro', 'Caótico'].any(details.contains), isTrue);
        expect(result.government, contains(' - '));
      }
    });

    test('governantes com nível têm o nível já rolado', () {
      final levelled = RegExp(
        r'(Ladrão|Guerreiro|Clérigo|Mago) de nível (\d+)',
      );
      var found = 0;
      for (var i = 0; i < 300; i++) {
        final result = service.generateCivilizationWithRolls(
          typeRoll: 4,
          columnRoll: 1,
        );
        final m = levelled.firstMatch(result.government);
        if (m == null) {
          expect(
            result.government,
            anyOf(endsWith('Nobre local'), endsWith('Político plebeu local')),
          );
          continue;
        }
        found++;
        final level = int.parse(m.group(2)!);
        final max = m.group(1) == 'Guerreiro' ? 16 : 14;
        expect(level, inInclusiveRange(11, max));
      }
      expect(found, greaterThan(0));
    });

    test('raça: Humano em 1-5; Especial em 6; Multirracial não repete 5-6', () {
      final allowed = RegExp(
        r'Raça Dominante: (Humano|Anões|Elfos|Halflings|Gnomos|'
        r'Multirracial \((Humanos|Anões|Elfos|Halflings|Gnomos) e '
        r'(Anões|Elfos|Halflings|Gnomos)\))\n',
      );
      for (var i = 0; i < 300; i++) {
        final result = service.generateCivilizationWithRolls(
          typeRoll: 5,
          columnRoll: 1,
        );
        expect(
          allowed.hasMatch(result.details),
          isTrue,
          reason: result.details,
        );
      }
    });
  });

  group('Tabela 4.42 - Atitude e Temas (Guia Ermos p. 75)', () {
    const atitudes = [
      'Extrema curiosidade',
      'Hospitalidade sincera',
      'Ansiedade para fazer negócios',
      'Indiferença total',
      'Misteriosa e estranha',
      'Hostilidade aberta e total',
    ];
    const temasPovoados = [
      'Pacata, rural e isolada',
      'Entreposto comercial rural',
      'Amaldiçoada ou chantageada por inimigos poderosos',
      'Erguida em torno da torre de um mago',
      'Em reconstrução pós-incêndio',
      'Sofrendo ataques de monstros',
    ];
    const temasCidades = [
      'Sede do governo central',
      'Cidade livre com forte apelo comercial',
      'Tomada pelas guildas de criminosos',
      'Possui o templo principal de uma região',
      'Em reconstrução pós-guerra',
      'Cercada por inimigos',
    ];

    test('aldeia e vila usam a coluna de povoados', () {
      for (var i = 0; i < 40; i++) {
        final result = service.generateCivilizationWithRolls(
          typeRoll: 3 + i % 2,
          columnRoll: 2,
        );
        expect(atitudes.any(result.details.contains), isTrue);
        expect(temasPovoados.any(result.details.contains), isTrue);
        expect(temasCidades.any(result.details.contains), isFalse);
      }
    });

    test('cidade e metrópole usam a coluna de cidades', () {
      for (var i = 0; i < 40; i++) {
        final result = service.generateCivilizationWithRolls(
          typeRoll: 5 + i % 2,
          columnRoll: 2,
        );
        expect(temasCidades.any(result.details.contains), isTrue);
        expect(temasPovoados.any(result.details.contains), isFalse);
      }
    });
  });
}
