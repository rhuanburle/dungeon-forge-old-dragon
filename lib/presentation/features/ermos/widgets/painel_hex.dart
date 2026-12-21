import 'package:flutter/material.dart';

import '../../../../enums/exploration_enums.dart';
import '../../../../theme/app_colors.dart';
import '../../../shared/widgets/parchment.dart';
import '../../../../services/exploration/achados.dart';

/// O Hex que o grupo explora: terreno, área e rio.
class PainelHex extends StatelessWidget {
  final HexTerrain terreno;
  final bool selvagem;
  final bool comRio;
  final ValueChanged<HexTerrain> aoMudarTerreno;
  final ValueChanged<bool> aoMudarSelvagem;
  final ValueChanged<bool> aoMudarRio;
  final VoidCallback aoExplorar;

  const PainelHex({
    super.key,
    required this.terreno,
    required this.selvagem,
    required this.comRio,
    required this.aoMudarTerreno,
    required this.aoMudarSelvagem,
    required this.aoMudarRio,
    required this.aoExplorar,
  });

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Painel(
      color: AppColors.surfaceLight,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const TituloSecao(
            'O Hex',
            subtitulo:
                'O terreno escolhe as colunas de tribos, castelos e '
                'perigos.',
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Seletor<HexTerrain>(
                  key: const Key('seletor-terreno'),
                  rotulo: 'Terreno',
                  valor: terreno,
                  opcoes: HexTerrain.values,
                  nome: (t) => t.description,
                  aoMudar: aoMudarTerreno,
                ),
              ),
              const SizedBox(width: 12),
              Ilustracao(vinhetaDoHex(terreno), width: 96, height: 76),
            ],
          ),
          const SizedBox(height: 14),
          _Chave(
            titulo: 'Há civilização por perto',
            valor: !selvagem,
            aoMudar: (v) => aoMudarSelvagem(!v),
          ),
          Text(
            selvagem
                ? 'Ermos: o tipo de descoberta sai em 1d6.'
                : 'Área civilizada: o tipo sai em 1d8, e 7 ou 8 é Civilização.',
            style: tema.textTheme.bodySmall,
          ),
          const SizedBox(height: 8),
          _Chave(
            titulo: 'O Hex tem um rio',
            valor: comRio,
            aoMudar: aoMudarRio,
          ),
          Text(
            'Muda a coluna da tabela 4.25 para rios, estradas e ilhas.',
            style: tema.textTheme.bodySmall,
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: aoExplorar,
              child: const Text('Explorar o hexágono'),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Teste de Explorar: 1 chance em 1d6 de achar algo.',
            style: tema.textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}

class _Chave extends StatelessWidget {
  final String titulo;
  final bool valor;
  final ValueChanged<bool> aoMudar;

  const _Chave({
    required this.titulo,
    required this.valor,
    required this.aoMudar,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(titulo, style: Theme.of(context).textTheme.bodyMedium),
        ),
        Switch(value: valor, onChanged: aoMudar),
      ],
    );
  }
}

/// Atalhos para o Mestre que já sabe o que o grupo vai encontrar.
class GeradoresDiretos extends StatelessWidget {
  final ValueChanged<DiscoveryType> aoGerar;

  const GeradoresDiretos({super.key, required this.aoGerar});

  static const _ordem = [
    (DiscoveryType.ancestralDiscoveries, 'Descoberta ancestral'),
    (DiscoveryType.lairs, 'Covil'),
    (DiscoveryType.riversRoadsIslands, 'Rio, estrada ou ilha'),
    (DiscoveryType.castlesForts, 'Castelo ou forte'),
    (DiscoveryType.templesSanctuaries, 'Templo ou santuário'),
    (DiscoveryType.naturalDangers, 'Perigo natural'),
    (DiscoveryType.civilization, 'Civilização'),
  ];

  @override
  Widget build(BuildContext context) {
    return Painel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const TituloSecao(
            'Direto na tabela',
            subtitulo: 'Pula o Teste de Explorar e usa o terreno escolhido.',
          ),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final (tipo, nome) in _ordem)
                OutlinedButton(
                  onPressed: () => aoGerar(tipo),
                  child: Text(nome),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
