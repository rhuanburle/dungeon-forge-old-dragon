// test/models/encontro_xp_tesouro_test.dart
//
// XP e tesouro de um encontro: XP da ficha vezes a quantidade (LB3 p. 8),
// tesouro carregado pela Tabela 9.5 (LB1 pp. 154-155) e tesouro do covil
// pelo Tesouro Rápido.

import 'package:dungeon_forge/enums/table_enums.dart';
import 'package:dungeon_forge/models/encounter_generation.dart';
import 'package:dungeon_forge/services/encounter_generation_service.dart';
import 'package:dungeon_forge/utils/dice_roller.dart';
import 'package:dungeon_forge/utils/tipos_de_tesouro.dart';
import 'package:flutter_test/flutter_test.dart';

import '../utils/scripted_dice.dart';

EncounterGeneration _encontro(
  MonsterType m, {
  int quantidade = 1,
  bool solitario = false,
  double ajuste = 0,
  List<GroupMember> grupo = const [],
  int? cabecas,
}) => EncounterGeneration(
  terrainType: TerrainType.plains,
  difficultyLevel: DifficultyLevel.medium,
  partyLevel: PartyLevel.beginners,
  roll: 1,
  monsterType: m,
  quantity: quantidade,
  isSolitary: solitario,
  quantityExpression: solitario ? null : '2d4',
  quantityAdjustment: ajuste,
  group: grupo,
  hydraHeads: cabecas,
);

void main() {
  group('XP do encontro', () {
    test('XP da ficha vezes a quantidade', () {
      final e = _encontro(MonsterType.orc, quantidade: 6);
      expect(e.xpTotal, 90);
      expect(e.xpLabel, '90 (6 × 15)');
    });

    test('criatura sozinha mostra só o número', () {
      final e = _encontro(MonsterType.redDragon, solitario: true);
      expect(e.xpLabel, '1.475');
    });

    test('segue o ajuste de quantidade', () {
      final e = _encontro(MonsterType.orc, quantidade: 6, ajuste: 0.5);
      expect(e.xpTotal, 135);
    });

    test('Hidra: XP especial', () {
      final e = _encontro(MonsterType.hydra, solitario: true, cabecas: 6);
      expect(e.xpTotal, isNull);
      expect(e.xpLabel, 'especial, ver a ficha');
    });

    test('grupo: soma os membros; quem está contado na primeira parte '
        'troca o XP dela', () {
      // 8 cultistas (25), 2 deles Adeptos (95), mais o Sacerdote (305):
      // 6 × 25 + 2 × 95 + 305 = 645.
      final e = _encontro(
        MonsterType.cultists,
        quantidade: 9,
        grupo: const [
          GroupMember('Cultistas', 8, '2d4 = 8', xp: 25),
          GroupMember('Cultista Sacerdote', 1, '', xp: 305),
          GroupMember('Cultistas Adeptos', 2, '', included: true, xp: 95),
        ],
      );
      expect(e.xpTotal, 645);
      expect(e.xpLabel, '645');
    });

    test('grupo de aventureiros: XP pelo nível', () {
      final e = _encontro(
        MonsterType.noviceAdventurers,
        quantidade: 3,
        grupo: const [GroupMember('Aventureiros de 1º a 3º nível', 3, '')],
      );
      expect(e.xpTotal, isNull);
      expect(e.xpLabel, 'pelo nível de cada um (Livro I, Tabela 9.4)');
    });

    test('o serviço põe o XP em cada membro do grupo', () {
      final s = EncounterGenerationService(diceRoller: DiceRoller.withSeed(3));
      for (var i = 0; i < 40; i++) {
        final e = s.generateEncounter(
          const EncounterGenerationRequest(
            terrainType: TerrainType.plains,
            difficultyLevel: DifficultyLevel.challenging,
            partyLevel: PartyLevel.heroic,
          ),
        );
        if (!e.isGroup) continue;
        if (e.monsterType == MonsterType.noviceAdventurers ||
            e.monsterType == MonsterType.experiencedAdventurers) {
          continue;
        }
        expect(e.xpTotal, isNotNull, reason: e.monsterName);
      }
    });
  });

  group('Tesouro do encontro', () {
    test('carregado: rola o tipo uma vez por criatura', () {
      // 3 Kobolds, tipo P: 3d8 PC cada.
      final s = EncounterGenerationService(
        diceRoller: ScriptedDice([10, 12, 3]),
      );
      final e = _encontro(MonsterType.kobold, quantidade: 3);
      expect(s.rollCarriedTreasure(e), '25 PC');
    });

    test('sem tesouro carregado na ficha: nulo', () {
      final s = EncounterGenerationService(diceRoller: ScriptedDice([]));
      expect(s.rollCarriedTreasure(_encontro(MonsterType.wolf)), isNull);
      expect(s.rollCarriedTreasure(_encontro(MonsterType.redDragon)), isNull);
    });

    test('aventureiros dividem um tesouro só (LB3 p. 180)', () {
      // U: seis chances de 1 em 1d6, todas falham.
      final dados = ScriptedDice([6, 6, 6, 6, 6, 6]);
      final s = EncounterGenerationService(diceRoller: dados);
      final e = _encontro(
        MonsterType.noviceAdventurers,
        quantidade: 4,
        grupo: const [GroupMember('Aventureiros de 1º a 3º nível', 4, '')],
      );
      expect(s.rollCarriedTreasure(e), 'Nenhum');
      expect(dados.remaining, 0);
    });

    test('caravana de mercadores: um tesouro A para todos (LB3 p. 184)', () {
      // A: seis chances, todas falham.
      final dados = ScriptedDice([6, 6, 6, 6, 6, 6]);
      final s = EncounterGenerationService(diceRoller: dados);
      final e = _encontro(
        MonsterType.merchants,
        quantidade: 25,
        grupo: const [
          GroupMember('Mercadores', 24, '', xp: 5),
          GroupMember('Chefe da Guarda', 1, '', xp: 35),
        ],
      );
      expect(s.rollCarriedTreasure(e), 'Nenhum');
      expect(dados.remaining, 0);
    });

    test('nobres: Vx3 só para os nobres, não para a escolta (LB3 p. 189)', () {
      // 2 nobres × V três vezes = 6 rolagens de V; cada V tem cinco
      // chances (PO, PP, equipamento, objetos, itens), todas falham.
      final dados = ScriptedDice(List.filled(6 * 5, 6));
      final s = EncounterGenerationService(diceRoller: dados);
      final e = _encontro(
        MonsterType.nobles,
        quantidade: 9,
        grupo: const [
          GroupMember('Nobres', 2, '', xp: 25),
          GroupMember('Soldados Leves', 4, '', xp: 15),
          GroupMember('Cavaleiros Leves', 2, '', xp: 25),
          GroupMember('Cavaleiro de Guerra', 1, '', xp: 50),
        ],
      );
      expect(s.rollCarriedTreasure(e), 'Nenhum');
      expect(dados.remaining, 0);
    });

    test('covil: tipo e tesouro rápido', () {
      expect(
        _encontro(MonsterType.redDragon).lairTreasure,
        'tipo H, cerca de 27.000 PO',
      );
      expect(
        _encontro(MonsterType.orc).lairTreasure,
        'tipos B+C, cerca de 2.050 PO',
      );
      expect(_encontro(MonsterType.wolf).lairTreasure, isNull);
    });
  });

  group('TiposDeTesouro.rapidoDoCodigo', () {
    test('soma os tipos e as repetições', () {
      expect(TiposDeTesouro.rapidoDoCodigo('B+C'), '2.050 PO');
      expect(TiposDeTesouro.rapidoDoCodigo('Gx2'), '28.000 PO');
      expect(TiposDeTesouro.rapidoDoCodigo('C'), '650 PO');
    });

    test('nulo quando algum tipo não tem tesouro rápido em PO', () {
      expect(TiposDeTesouro.rapidoDoCodigo('N'), isNull);
      expect(TiposDeTesouro.rapidoDoCodigo('P'), isNull);
    });
  });
}
