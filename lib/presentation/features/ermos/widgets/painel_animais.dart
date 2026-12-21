import 'package:flutter/material.dart';

import '../../../../enums/exploration_enums.dart';
import '../../../../services/exploration/animais_em_viagem.dart';
import '../../../../services/exploration/jornada_ermos.dart';
import '../../../../utils/money_format.dart';
import '../../../shared/widgets/parchment.dart';

/// Animais de carga e montaria do grupo (Guia Ermos, Tabela 2.6,
/// p.29-31): carga, rações, o que o Hex de agora pede deles e o moral.
/// O dia é mudado aqui mesmo e [aoMudar] avisa a página.
class PainelAnimais extends StatelessWidget {
  final DiaDeViagem dia;

  /// Terreno do Hex onde o grupo está.
  final HexTerrain terreno;
  final VoidCallback aoMudar;

  /// Testa o moral dos tipos de animal dados, um teste por tipo.
  final void Function(MotivoDoMoral, List<AnimalDeViagem>) aoTestarMoral;

  const PainelAnimais({
    super.key,
    required this.dia,
    required this.terreno,
    required this.aoMudar,
    required this.aoTestarMoral,
  });

  void _mudar(void Function() f) {
    f();
    aoMudar();
  }

  void _somar(AnimalDeViagem a, int n) => _mudar(() {
    final total = (dia.animais[a] ?? 0) + n;
    if (total <= 0) {
      dia.animais.remove(a);
    } else {
      dia.animais[a] = total;
    }
  });

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final grupo = dia.animais;
    final avisos = AnimaisEmViagem.avisos(
      grupo,
      terreno: terreno,
      clima: dia.clima,
      caminho: dia.caminho,
      segundoDiaDeMarcha: dia.marcha && dia.marchouOntem,
    );
    final forcados = AnimaisEmViagem.forcados(
      grupo,
      terreno: terreno,
      segundoDiaDeMarcha: dia.marcha && dia.marchouOntem,
    );
    return Painel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const TituloSecao(
            'Animais em viagem',
            subtitulo:
                'Tabela 2.6: carga, rações e moral das montarias e dos '
                'animais de carga.',
          ),
          MenuAnchor(
            menuChildren: [
              for (final a in AnimalDeViagem.values)
                MenuItemButton(
                  onPressed: () => _somar(a, 1),
                  child: Text(a.descricao),
                ),
            ],
            builder: (context, menu, _) => OutlinedButton.icon(
              onPressed: () => menu.isOpen ? menu.close() : menu.open(),
              icon: const Icon(Icons.add),
              label: const Text('Acrescentar animal'),
            ),
          ),
          for (final e in grupo.entries)
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('${e.value} × ${e.key.descricao}'),
                      Text(
                        AnimaisEmViagem.resumo(e.key),
                        style: tema.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                // Forçado por carga, ração ou terreno que o app não vê.
                IconButton(
                  tooltip: 'Moral do ${e.key.descricao} forçado',
                  onPressed: () =>
                      aoTestarMoral(MotivoDoMoral.forcado, [e.key]),
                  icon: const Icon(Icons.casino_outlined),
                ),
                IconButton(
                  tooltip: 'Menos um ${e.key.descricao}',
                  onPressed: () => _somar(e.key, -1),
                  icon: const Icon(Icons.remove),
                ),
                IconButton(
                  tooltip: 'Mais um ${e.key.descricao}',
                  onPressed: () => _somar(e.key, 1),
                  icon: const Icon(Icons.add),
                ),
              ],
            ),
          if (grupo.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              'Juntos: ${formatMilhar(AnimaisEmViagem.moedas(grupo))} '
              'moedas, ${AnimaisEmViagem.racoesPorDia(grupo)} rações por '
              'dia, movimento ${AnimaisEmViagem.menorMovimento(grupo)} no '
              'mais lento.',
              style: tema.textTheme.bodyMedium,
            ),
            for (final a in avisos)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(a, style: tema.textTheme.bodyMedium),
              ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                OutlinedButton(
                  onPressed: forcados.isEmpty
                      ? null
                      : () => aoTestarMoral(MotivoDoMoral.forcado, forcados),
                  child: const Text('Moral: forçados'),
                ),
                OutlinedButton(
                  onPressed: () =>
                      aoTestarMoral(MotivoDoMoral.perigo, grupo.keys.toList()),
                  child: const Text('Moral: perigo'),
                ),
              ],
            ),
          ],
          const SizedBox(height: 4),
          Text(
            'Forçam o animal: terreno impróprio, carga acima da conta, menos '
            'rações que as do dia e marcha no 2º dia seguido; o dado da '
            'linha testa um animal forçado. Herbívoro troca '
            'uma ração por uma hora de pasto, com água à vontade. O camelo '
            'come a cada 2 semanas.',
            style: tema.textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}
