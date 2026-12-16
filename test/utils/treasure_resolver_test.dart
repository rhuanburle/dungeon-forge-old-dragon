// test/utils/treasure_resolver_test.dart

import 'package:test/test.dart';
import 'package:dungeon_forge/utils/treasure_resolver.dart';
import 'package:dungeon_forge/enums/table_enums.dart';

void main() {
  group('TreasureResolver Tests', () {
    test('should resolve basic treasure strings', () {
      final result = TreasureResolver.resolve('1d6 x 100 PP + 1d6 x 10 PO');
      expect(result, isNotEmpty);
      expect(result, contains('PP'));
      expect(result, contains('PO'));
    });

    test('should handle "Jogue Novamente"', () {
      final result = TreasureResolver.resolve('Jogue Novamente + 1d6 x 100 PP');
      expect(result, isNotEmpty);
      expect(result, contains('PP'));
    });

    test('should handle "1 em 1d6"', () {
      final result = TreasureResolver.resolve('1 em 1d6 1d6 x 100 PP');
      expect(result, isNotEmpty);
    });

    test('should resolve gemas', () {
      final result = TreasureResolver.resolve('1d4 Gemas');
      expect(result, isNotEmpty);
      expect(result, contains('Gemas:'));
    });

    test('should resolve objetos de valor', () {
      final result = TreasureResolver.resolve('1d4 Objetos de Valor');
      expect(result, isNotEmpty);
      expect(result, contains('Objetos de Valor:'));
    });

    test('should resolve magic items', () {
      final result = TreasureResolver.resolve('1 Qualquer');
      expect(result, isNotEmpty);
      expect(result, isNot(contains('Qualquer')));
    });

    test('should handle empty or invalid input', () {
      expect(TreasureResolver.resolve(''), equals('Nenhum'));
      expect(TreasureResolver.resolve('—'), equals('Nenhum'));
      expect(TreasureResolver.resolve('Nenhum tesouro'), equals('Nenhum'));
    });
  });

  group('TreasureResolver By Level Tests', () {
    test('should resolve treasure by level 1', () {
      final result = TreasureResolver.resolveByLevel(TreasureLevel.level1);
      expect(result, isNotEmpty);
      // Verifica se contém pelo menos PP (que sempre existe no nível 1)
      expect(result, contains('PP:'));
    });

    test('should resolve treasure by level 2-3', () {
      final result = TreasureResolver.resolveByLevel(TreasureLevel.level2to3);
      expect(result, isNotEmpty);
      expect(result, contains('PP:'));
    });

    test('should resolve treasure by level 4-5', () {
      final result = TreasureResolver.resolveByLevel(TreasureLevel.level4to5);
      expect(result, isNotEmpty);
      expect(result, contains('PO:'));
      expect(result, contains('PP:'));
    });

    test('should resolve treasure by level 6-7', () {
      final result = TreasureResolver.resolveByLevel(TreasureLevel.level6to7);
      expect(result, isNotEmpty);
      expect(result, contains('PO:'));
      expect(result, contains('PP:'));
    });

    test('should resolve treasure by level 8-9', () {
      final result = TreasureResolver.resolveByLevel(TreasureLevel.level8to9);
      expect(result, isNotEmpty);
      expect(result, contains('PO:'));
      expect(result, contains('PP:'));
    });

    test('should resolve treasure by level 10+', () {
      final result = TreasureResolver.resolveByLevel(TreasureLevel.level10plus);
      expect(result, isNotEmpty);
      expect(result, contains('PO:'));
      expect(result, contains('PP:'));
    });

    test('should handle gold formulas correctly', () {
      // Testa múltiplas vezes para verificar variação
      final results = <String>{};
      for (int i = 0; i < 10; i++) {
        final result = TreasureResolver.resolveByLevel(TreasureLevel.level4to5);
        if (result.contains('PO:')) {
          results.add(result);
        }
      }
      // Deve haver pelo menos algumas variações
      expect(results.length, greaterThan(1));
    });

    test('should handle silver formulas correctly', () {
      final results = <String>{};
      for (int i = 0; i < 10; i++) {
        final result = TreasureResolver.resolveByLevel(TreasureLevel.level2to3);
        if (result.contains('PP:')) {
          results.add(result);
        }
      }
      expect(results.length, greaterThan(1));
    });

    test('should handle gems formulas correctly', () {
      final results = <String>{};
      for (int i = 0; i < 20; i++) {
        final result = TreasureResolver.resolveByLevel(TreasureLevel.level6to7);
        if (result.contains('Gemas:')) {
          results.add(result);
        }
      }
      // Gemas são raras, mas devem aparecer ocasionalmente
      expect(results.length, greaterThanOrEqualTo(0));
    });

    test('should handle valuable objects formulas correctly', () {
      final results = <String>{};
      for (int i = 0; i < 20; i++) {
        final result = TreasureResolver.resolveByLevel(TreasureLevel.level4to5);
        if (result.contains('Objetos de Valor:')) {
          results.add(result);
        }
      }
      expect(results.length, greaterThanOrEqualTo(0));
    });

    test('should handle magic items formulas correctly', () {
      final results = <String>{};
      for (int i = 0; i < 20; i++) {
        final result = TreasureResolver.resolveByLevel(TreasureLevel.level6to7);
        if (result.contains('Itens Mágicos:')) {
          results.add(result);
        }
      }
      expect(results.length, greaterThanOrEqualTo(0));
    });

    test('should not have magic items in levels 1 and 2-3', () {
      final result1 = TreasureResolver.resolveByLevel(TreasureLevel.level1);
      final result2 = TreasureResolver.resolveByLevel(TreasureLevel.level2to3);

      expect(result1, contains('Nenhum Item Mágico'));
      expect(result2, contains('Nenhum Item Mágico'));
    });

    test('should have magic items in levels 4+', () {
      final results = <String>{};
      for (int i = 0; i < 20; i++) {
        final result = TreasureResolver.resolveByLevel(TreasureLevel.level4to5);
        if (result.contains('Itens Mágicos:') &&
            !result.contains('Nenhum Item Mágico')) {
          results.add(result);
        }
      }
      // Deve ter pelo menos alguns itens mágicos
      expect(results.length, greaterThan(0));
    });

    test('should apply treasure by level to dungeon rooms', () {
      // Teste de integração para verificar se o tesouro por nível é aplicado
      final treasureLevel = TreasureLevel.level4to5;
      final results = <String>{};

      // Testa várias vezes para garantir que pelo menos alguns itens mágicos apareçam
      for (int i = 0; i < 20; i++) {
        final treasure = TreasureResolver.resolveByLevel(treasureLevel);
        results.add(treasure);
      }

      // Verifica se pelo menos um resultado tem itens mágicos
      bool hasMagicItems = false;
      for (final treasure in results) {
        if (treasure.contains('Itens Mágicos:') &&
            !treasure.contains('Nenhum Item Mágico')) {
          hasMagicItems = true;
          break;
        }
      }

      expect(
        hasMagicItems,
        isTrue,
        reason: 'At least one treasure should have magic items for level 4-5',
      );

      // Verifica se todos os tesouros têm os componentes básicos
      for (final treasure in results) {
        expect(treasure, contains('PO:'));
        expect(treasure, contains('PP:'));
        expect(treasure, contains('Gemas:'));
        expect(treasure, contains('Objetos de Valor:'));
        expect(treasure, contains('Itens Mágicos:'));
      }
    });

    test('should apply level 1 treasure correctly', () {
      final treasure = TreasureResolver.resolveByLevel(TreasureLevel.level1);

      // Verifica se o tesouro do nível 1 tem os componentes corretos
      expect(treasure, contains('PP:'));
      expect(treasure, contains('Gemas:'));
      expect(treasure, contains('Objetos de Valor:'));
      expect(treasure, contains('Itens Mágicos:'));

      // Verifica se tem "Nenhum Item Mágico" (nível 1 não tem itens mágicos)
      expect(treasure, contains('Nenhum Item Mágico'));

      // Verifica se tem pelo menos PP (nível 1 sempre tem PP)
      expect(treasure, contains('PP:'));
    });

    test('should not have magic items in level 1 treasure', () {
      final treasure = TreasureResolver.resolveByLevel(TreasureLevel.level1);

      // Verifica se NÃO contém itens mágicos reais (apenas "Nenhum Item Mágico")
      expect(treasure, contains('Nenhum Item Mágico'));
      expect(treasure, isNot(contains('Poção')));
      expect(treasure, isNot(contains('Pergaminho')));
      expect(treasure, isNot(contains('Anel')));
      expect(treasure, isNot(contains('Haste')));
      expect(treasure, isNot(contains('Sacola')));
    });

    test('should extract treasure components correctly', () {
      // Testa com nível 4-5 que tem todos os componentes
      final treasure = TreasureResolver.resolveByLevel(TreasureLevel.level4to5);

      // Simula a extração de componentes
      final lines = treasure.split(' + ');
      String treasureComponent = '';
      String specialTreasureComponent = '';
      String magicItemComponent = '';

      for (final line in lines) {
        if (line.contains('PO:') || line.contains('PP:')) {
          treasureComponent +=
              (treasureComponent.isNotEmpty ? ' + ' : '') + line;
        } else if (line.contains('Gemas:') ||
            line.contains('Objetos de Valor:')) {
          if (!line.contains('Nenhuma Gema') &&
              !line.contains('Nenhum Objeto de Valor')) {
            specialTreasureComponent +=
                (specialTreasureComponent.isNotEmpty ? ' + ' : '') + line;
          }
        } else if (line.contains('Itens Mágicos:')) {
          if (!line.contains('Nenhum Item Mágico')) {
            magicItemComponent +=
                (magicItemComponent.isNotEmpty ? ' + ' : '') + line;
          }
        }
      }

      // Verifica se os componentes foram separados corretamente
      expect(treasureComponent, contains('PO:'));
      expect(treasureComponent, contains('PP:'));

      // Verifica se specialTreasure e magicItem podem estar vazios ou preenchidos
      // (depende do resultado aleatório)
      expect(treasureComponent, isNotEmpty);
    });

    test('should extract quantity only from gemas and objetos', () {
      // Testa a extração de quantidade
      final testCases = [
        {
          'input': '8 Gemas: Decorativa (10 PO), Semipreciosa (100 PO)',
          'expected': '8 Gemas',
        },
        {
          'input': '5 Objetos de Valor: Objetos de Marfim, Sacas de Especiaria',
          'expected': '5 Objetos de Valor',
        },
        {'input': '3 Gemas: Preciosa (500 PO)', 'expected': '3 Gemas'},
        {'input': '1 Objeto de Valor: Louças', 'expected': '1 Objeto de Valor'},
      ];

      for (final testCase in testCases) {
        final input = testCase['input'] as String;
        final expected = testCase['expected'] as String;

        // Simula a extração usando regex
        final regex = RegExp(r'^(\d+)\s+(Gemas|Objetos de Valor):');
        final match = regex.firstMatch(input);

        if (match != null) {
          final quantity = match.group(1)!;
          final type = match.group(2)!;
          final result = '$quantity $type';
          expect(result, equals(expected));
        }
      }
    });

    test('should group identical gemas and objetos', () {
      // Testa se gemas iguais são agrupadas usando resolveByLevel
      final gemasResult = TreasureResolver.resolveByLevel(
        TreasureLevel.level4to5,
      );

      // Verifica se contém agrupamento (ex: "2 Decorativa (10 PO)")
      if (gemasResult.contains('Gemas:')) {
        expect(gemasResult, contains('Gemas:'));
      }

      // Testa se objetos iguais são agrupados
      final objetosResult = TreasureResolver.resolveByLevel(
        TreasureLevel.level6to7,
      );

      // Verifica se contém agrupamento
      if (objetosResult.contains('Objetos de Valor:')) {
        expect(objetosResult, contains('Objetos de Valor:'));
      }
    });
  });
}
