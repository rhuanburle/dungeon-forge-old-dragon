import 'package:flutter/material.dart';

import '../../../../theme/app_colors.dart';
import '../../../../theme/app_theme.dart';
import '../../../shared/widgets/parchment.dart';
import '../../../../services/exploration/achados.dart';
import 'ficha_achado.dart';

/// Os Hex explorados nesta sessão, do mais recente ao mais antigo.
class DiarioHex extends StatelessWidget {
  final List<HexExplorado> hexes;
  final int limite;
  final ValueChanged<HexExplorado> aoAbrir;

  const DiarioHex({
    super.key,
    required this.hexes,
    required this.limite,
    required this.aoAbrir,
  });

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TituloSecao(
          'Diário da jornada',
          trailing: Text(
            'Os últimos $limite ficam aqui.',
            style: tema.textTheme.bodySmall,
          ),
        ),
        Painel(
          padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
          child: Column(
            children: [
              for (var i = 0; i < hexes.length; i++) ...[
                if (i > 0) const Divider(height: 1),
                _LinhaDiario(hex: hexes[i], aoAbrir: aoAbrir),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _LinhaDiario extends StatelessWidget {
  final HexExplorado hex;
  final ValueChanged<HexExplorado> aoAbrir;

  const _LinhaDiario({required this.hex, required this.aoAbrir});

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final h = hex;
    final conteudo = Padding(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 56,
            child: Text(
              'Hex ${h.numero}',
              style: AppTheme.display(15, color: AppColors.primary),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(h.resumo, style: AppTheme.display(16)),
                Text(
                  '${h.terreno.description}. ${rolagensDoHex(h)}',
                  style: tema.textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ],
      ),
    );
    if (h.achado == null) return conteudo;
    return InkWell(onTap: () => aoAbrir(h), child: conteudo);
  }
}
