import '../../../constants/image_path.dart';
import '../../../enums/table_enums.dart';
import '../../../models/documento.dart';
import '../../../models/encounter_generation.dart';

/// Caminho das tabelas com os dados, por exemplo
/// "Planícies 1d12: 7 → Animais 1d6: 3 → Hiena".
String caminhoComDados(EncounterGeneration e) => [
  for (final s in e.chain) '${s.shortName} ${s.dice}: ${s.roll}',
  e.monsterName,
].join(' → ');

/// Quantidade final, já com o ajuste do Mestre quando ele se aplica.
String quantidadeComAjuste(EncounterGeneration e, double ajuste) {
  if (e.isSolitary || e.quantityUnspecified || ajuste == 0) {
    return e.quantityLabel;
  }
  final ajustada = e.getAdjustedQuantity(ajuste);
  return '$ajustada, ${e.quantityLabel} com ajuste de ${porcentagem(ajuste)}';
}

/// Ajuste em porcentagem com sinal, por exemplo "+20%" ou "-50%".
String porcentagem(double ajuste) {
  final p = (ajuste * 100).round();
  return p > 0 ? '+$p%' : '$p%';
}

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

Bloco _encontroParaBloco(
  String titulo,
  EncounterGeneration e,
  double ajuste,
) => Bloco(
  titulo,
  campos: campos({
    'Monstro': e.monsterName,
    'Quantidade': quantidadeComAjuste(e, ajuste),
    'Terreno': e.terrainType.description,
    'Tabela usada': e.tableTerrain != e.terrainType
        ? e.tableTerrain.description
        : null,
    'Nível do grupo': '${e.partyLevel.description}, ${e.partyLevel.levelRange}',
    'Dificuldade':
        '${e.difficultyLevel.description}, 1d${e.difficultyLevel.diceSides}',
    'Caminho': caminhoComDados(e),
    'Fonte': e.source,
  }),
  paragrafos: [
    for (final s in e.chain)
      '${s.tableName}: ${s.dice} deu ${s.roll}, ${s.result}.',
  ],
);

/// Encontro atual e os anteriores da sessão em forma de documento.
Documento encontrosParaDocumento(
  EncounterGeneration atual,
  List<EncounterGeneration> historico, {
  double ajuste = 0,
}) {
  final anteriores = historico.where((e) => !identical(e, atual)).toList();
  return Documento(
    titulo: atual.monsterName,
    subtitulo:
        'Encontro em ${atual.terrainType.description}, '
        '${atual.partyLevel.description.toLowerCase()}',
    blocos: [
      _encontroParaBloco('O encontro', atual, ajuste),
      if (anteriores.isNotEmpty)
        Bloco(
          'Encontros anteriores',
          paragrafos: [
            for (final e in anteriores)
              '${e.terrainType.description}: ${caminhoComDados(e)}, '
                  '${e.quantityLabel}.',
          ],
        ),
    ],
  );
}
