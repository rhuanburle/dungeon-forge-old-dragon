import '../../../constants/image_path.dart';
import '../../../enums/table_enums.dart';
import '../../../models/documento.dart';
import '../../../models/encounter_generation.dart';
import '../../../services/encounter_generation_service.dart';

/// Caminho das tabelas com os dados, por exemplo
/// "Planícies 1d12: 7 → Animais 1d6: 3 → Hiena".
String caminhoComDados(EncounterGeneration e) => [
  for (final s in e.chain) '${s.shortName} ${s.dice}: ${s.roll}',
  e.monsterName,
].join(' → ');

/// Quantidade final, com o ajuste gravado na rolagem quando ele mudou o
/// número, por exemplo "9: 2d4 deu 6, mais 50%".
String quantidadeComAjuste(EncounterGeneration e) {
  if (!e.isAdjusted) return e.quantityLabel;
  final rolado = e.quantityExpression != null
      ? '${e.quantityExpression} deu ${e.quantity}'
      : 'eram ${e.quantity}';
  return '${e.adjustedQuantity}: $rolado, ${ajusteEmPalavras(e.quantityAdjustment)}';
}

/// Tamanho do acampamento para exibir, por exemplo "3d10 × 10".
String acampamentoLegivel(EncounterGeneration e) =>
    EncounterGenerationService.expressaoLegivel(e.groupCamp!);

/// Ajuste em palavras, por exemplo "mais 50%" ou "menos 50%".
String ajusteEmPalavras(double ajuste) {
  final p = (ajuste.abs() * 100).round();
  if (p == 0) return 'como saiu no dado';
  return ajuste > 0 ? 'mais $p%' : 'menos $p%';
}

/// Dado da primeira tabela e a dificuldade que o escolheu, por exemplo
/// "Desafiador, 1d12". A tabela extraplanar usa sempre 1d8.
String dadoDaTabela(EncounterGeneration e) => e.usesDifficulty
    ? '${e.difficultyLevel.description}, ${e.tableDice}'
    : '${e.tableDice}, fixo na tabela extraplanar';

/// Vinheta do terreno. Qualquer Habitat e Extraplanar não têm vinheta
/// própria e usam os dados.
String vinhetaDoTerreno(TerrainType t) => switch (t) {
  TerrainType.subterranean => Ilustracoes.terreno('subterraneo'),
  TerrainType.plains => Ilustracoes.terreno('planicies'),
  TerrainType.hills => Ilustracoes.terreno('colinas'),
  TerrainType.mountains => Ilustracoes.terreno('montanhas'),
  TerrainType.swamps => Ilustracoes.terreno('pantanos'),
  TerrainType.glaciers => Ilustracoes.terreno('geleiras'),
  TerrainType.deserts => Ilustracoes.terreno('desertos'),
  TerrainType.forests => Ilustracoes.terreno('florestas'),
  TerrainType.oceans => Ilustracoes.terreno('oceanos'),
  TerrainType.any || TerrainType.extraplanar => Ilustracoes.dados,
};

Bloco _encontroParaBloco(String titulo, EncounterGeneration e) => Bloco(
  titulo,
  campos: campos({
    'Monstro': e.monsterName,
    'Quantidade': quantidadeComAjuste(e),
    'Terreno': e.terrainType.description,
    'Tabela usada': e.tableTerrain != e.terrainType
        ? e.tableTerrain.description
        : null,
    'Nível do grupo': '${e.partyLevel.description}, ${e.partyLevel.levelRange}',
    e.usesDifficulty ? 'Dificuldade' : 'Dado da tabela': dadoDaTabela(e),
    'Caminho': caminhoComDados(e),
    'Fonte': e.source,
    'Ficha': e.bookReference,
  }),
  paragrafos: [
    for (final m in e.group) '${m.label}.',
    if (e.groupCamp != null) 'Num acampamento seriam ${acampamentoLegivel(e)}.',
    for (final s in e.chain)
      '${s.tableName}: ${s.dice} deu ${s.roll}, ${s.result}.',
  ],
);

/// Encontro atual e os anteriores da sessão em forma de documento.
Documento encontrosParaDocumento(
  EncounterGeneration atual,
  List<EncounterGeneration> historico,
) {
  final anteriores = historico.where((e) => !identical(e, atual)).toList();
  return Documento(
    titulo: atual.monsterName,
    subtitulo:
        'Encontro ${atual.terrainType.lugar}, '
        '${atual.partyLevel.description.toLowerCase()}',
    blocos: [
      _encontroParaBloco('O encontro', atual),
      if (anteriores.isNotEmpty)
        Bloco(
          'Encontros anteriores',
          paragrafos: [
            for (final e in anteriores)
              '${e.terrainType.description}: ${caminhoComDados(e)}, '
                  '${quantidadeComAjuste(e)}.',
          ],
        ),
    ],
  );
}
