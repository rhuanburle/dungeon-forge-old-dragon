// test/services/tables/table_manager_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:dungeon_forge/tables/table_manager.dart';

void main() {
  group('TableManager', () {
    test('should be a singleton', () {
      final instance1 = TableManager();
      final instance2 = TableManager();
      expect(identical(instance1, instance2), isTrue);
    });

    test('should work with monster encounter tables', () {
      final manager = TableManager();

      // Testar tabelas de encontros
      expect(manager.subterraneanEncounterTable, isNotNull);
      expect(manager.plainsEncounterTable, isNotNull);
      expect(manager.animalsTable, isNotNull);
      expect(manager.humansTable, isNotNull);
      expect(manager.extraplanarTable, isNotNull);
      expect(manager.anyHabitatTable, isNotNull);

      // Verificar se as tabelas têm as propriedades corretas
      expect(
        manager.subterraneanEncounterTable.tableName,
        equals('Tabela A13.1 - Encontros no Subterrâneo'),
      );
      expect(
        manager.plainsEncounterTable.tableName,
        equals('Tabela A13.2 - Encontros em Planícies'),
      );
      expect(manager.animalsTable.tableName, equals('Tabela A13.12 - Animais'));
      expect(
        manager.humansTable.tableName,
        equals('Tabela A13.11 - Humanos e Semi-Humanos'),
      );
      expect(
        manager.extraplanarTable.tableName,
        equals('Tabela A13.10 - Encontros Extraplanares'),
      );
      expect(
        manager.anyHabitatTable.tableName,
        equals('Tabela A13.9 - Encontros em Qualquer Habitat'),
      );
    });
  });
}
