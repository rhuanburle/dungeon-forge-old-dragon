import 'package:dungeon_forge/enums/table_enums.dart';
import 'package:dungeon_forge/models/aproximacao.dart';
import 'package:dungeon_forge/models/encounter_generation.dart';
import 'package:dungeon_forge/presentation/features/encounters/encounters_documento.dart';
import 'package:flutter_test/flutter_test.dart';

EncounterGeneration _orc({double ajuste = 0}) => EncounterGeneration(
  terrainType: TerrainType.plains,
  difficultyLevel: DifficultyLevel.challenging,
  partyLevel: PartyLevel.beginners,
  roll: 8,
  monsterType: MonsterType.orc,
  quantity: 6,
  isSolitary: false,
  quantityExpression: '2d4',
  quantityAdjustment: ajuste,
);

void main() {
  test('quantidade usa o ajuste gravado no encontro', () {
    expect(quantidadeComAjuste(_orc()), '2d4 = 6');
    expect(quantidadeComAjuste(_orc(ajuste: 0.5)), '9: 2d4 deu 6, mais 50%');
    expect(quantidadeComAjuste(_orc(ajuste: -0.5)), '3: 2d4 deu 6, menos 50%');
  });

  test('extraplanar mostra 1d8 em vez da dificuldade', () {
    const e = EncounterGeneration(
      terrainType: TerrainType.extraplanar,
      difficultyLevel: DifficultyLevel.easy,
      partyLevel: PartyLevel.advanced,
      roll: 8,
      monsterType: MonsterType.cerberus,
      quantity: 1,
      isSolitary: true,
    );
    expect(dadoDaTabela(e), '1d8, fixo na tabela extraplanar');
    final md = encontrosParaDocumento(e, [e]).toMarkdown();
    expect(md, contains('1d8'));
    expect(md, isNot(contains('Fácil')));
    expect(md, contains('Encontro em outro plano'));
  });

  test('documento traz o encontro com o lugar certo e o ajuste', () {
    final e = _orc(ajuste: 0.5);
    final md = encontrosParaDocumento(e, [e]).toMarkdown();
    expect(md, contains('Encontro nas Planícies'));
    expect(md, contains('9: 2d4 deu 6, mais 50%'));
    expect(md, contains('Desafiador, 1d12'));
  });

  test('documento traz distância, surpresa e reação (LB2 p.84)', () {
    final e = _orc();
    final md = encontrosParaDocumento(
      e,
      [e],
      aproximacao: const AproximacaoDoEncontro(
        dadosDaDistancia: '4d6 × 10 m',
        rolagemDaDistancia: 14,
        metros: 140,
        surpresaDoGrupo: 2,
        surpresaDosMonstros: 6,
        reacao: 7,
      ),
    ).toMarkdown();
    expect(md, contains('140 m, 4d6 × 10 m: 14'));
    expect(md, contains('O grupo é pego de surpresa'));
    expect(md, contains('2d6: 7'));
    expect(md, contains('Neutralidade'));
  });

  test('documento traz os testes da Tabela 3.1 com quem apareceu', () {
    final orc = _orc();
    const testes = [
      EncounterCheck(
        terrain: TerrainType.plains,
        danger: DangerLevel.normal,
        reason: EncounterCheckReason.enteredHex,
        dieSides: 6,
        chances: 1,
        roll: 1,
      ),
      EncounterCheck(
        terrain: TerrainType.plains,
        danger: DangerLevel.normal,
        reason: EncounterCheckReason.explore,
        dieSides: 6,
        chances: 1,
        roll: 4,
      ),
    ];
    final md = encontrosParaDocumento(
      orc,
      [orc],
      testes: testes,
      encontrosDosTestes: {0: orc},
    ).toMarkdown();
    expect(md, contains('Testes de encontro'));
    expect(
      md,
      contains('${testes[0].reasonLabel}: 1 chance em 1d6, deu 1, encontro.'),
    );
    expect(md, contains('Aparece: Orc, 2d4 = 6.'));
    expect(
      md,
      contains('${testes[1].reasonLabel}: 1 chance em 1d6, deu 4, nada.'),
    );
  });

  test('anteriores sem repetir o terreno e solitário em minúscula', () {
    const lobo = EncounterGeneration(
      terrainType: TerrainType.plains,
      difficultyLevel: DifficultyLevel.challenging,
      partyLevel: PartyLevel.beginners,
      roll: 3,
      monsterType: MonsterType.wolf,
      quantity: 1,
      isSolitary: true,
      chain: [
        EncounterStep(
          tableName: 'Tabela A13.1 - Planícies',
          shortName: 'Planícies',
          dice: '1d12',
          roll: 3,
          result: 'Lobo',
          source: 'Guia de Campanha: Ermos, p. 88',
        ),
      ],
    );
    final orc = _orc();
    final md = encontrosParaDocumento(orc, [orc, lobo]).toMarkdown();
    expect(md, contains('Planícies 1d12: 3 → Lobo, solitário.'));
    expect(md, isNot(contains('Planícies: Planícies')));
    expect(quantidadeNaFrase(lobo), 'solitário');
    expect(lobo.quantityLabel, 'Solitário');
  });

  test('frases de lugar e rótulos de nível como no livro', () {
    expect(TerrainType.subterranean.lugar, 'no Subterrâneo');
    expect(TerrainType.any.lugar, 'em qualquer habitat');
    expect(TerrainType.oceans.lugar, 'no oceano');
    expect(PartyLevel.beginners.levelRange, '1º e 2º nível');
    expect(PartyLevel.advanced.levelRange, '6º nível ou maior');
  });
}
