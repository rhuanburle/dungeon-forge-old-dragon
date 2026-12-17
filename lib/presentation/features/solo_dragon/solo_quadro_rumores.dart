import 'package:flutter/material.dart';

import '../../../services/solo_dragon/solo_dragon_service.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_theme.dart';
import '../../shared/widgets/parchment.dart';
import 'solo_sessao.dart';
import '../../../utils/texto.dart';

/// Quadro de rumores 3x3, como na Folha de Exploração (LB2 p.161).
class QuadroRumores extends StatelessWidget {
  final RumorBoard quadro;
  const QuadroRumores({super.key, required this.quadro});

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final cabecalho = AppTheme.display(14, color: AppColors.primary);
    final borda = const BorderSide(color: AppColors.border);

    Widget cela(ColumnId c, int linha) {
      final rumor = quadro.rumors[linha];
      final caiu = quadro.isEliminated(c, linha);
      final descoberta = !caiu && quadro.hasDiscovery(c);
      final rolagem = switch (c) {
        ColumnId.a => rumor.rollA,
        ColumnId.b => rumor.rollB,
        ColumnId.c => rumor.rollC,
      };
      return Padding(
        padding: const EdgeInsets.fromLTRB(8, 8, 8, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              semPonto(rumor.textFor(c)),
              style: tema.textTheme.bodyMedium?.copyWith(
                color: caiu
                    ? AppColors.textTertiary
                    : descoberta
                    ? AppColors.primary
                    : AppColors.textPrimary,
                decoration: caiu ? TextDecoration.lineThrough : null,
                decorationColor: AppColors.textSecondary,
                fontWeight: descoberta ? FontWeight.w700 : null,
              ),
            ),
            if (rolagem != null)
              Text(
                '${c.label}${linha + 1}, $rolagem',
                style: tema.textTheme.bodySmall?.copyWith(
                  color: AppColors.textTertiary,
                  fontSize: 12,
                ),
              ),
          ],
        ),
      );
    }

    Widget topo(String letra, String texto) => Padding(
      padding: const EdgeInsets.fromLTRB(8, 4, 8, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(letra, style: cabecalho),
          Text(texto, style: tema.textTheme.bodySmall),
        ],
      ),
    );

    final reveladas = [
      for (final c in ColumnId.values)
        if (quadro.hasDiscovery(c)) c,
    ];

    return Painel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const TituloSecao(
            'Rumores',
            subtitulo:
                'Cada pista risca um trecho. Quando sobrar um por '
                'coluna, o mistério se abre.',
          ),
          Table(
            columnWidths: const {
              0: FixedColumnWidth(28),
              1: FlexColumnWidth(),
              2: FlexColumnWidth(),
              3: FlexColumnWidth(),
            },
            border: TableBorder(
              horizontalInside: borda,
              top: borda,
              bottom: borda,
            ),
            defaultVerticalAlignment: TableCellVerticalAlignment.top,
            children: [
              TableRow(
                children: [
                  const SizedBox.shrink(),
                  topo('A', 'criada por'),
                  topo('B', 'para'),
                  topo('C', 'um(a)'),
                ],
              ),
              for (int linha = 0; linha < 3; linha++)
                TableRow(
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text('${linha + 1}', style: cabecalho),
                    ),
                    for (final c in ColumnId.values) cela(c, linha),
                  ],
                ),
            ],
          ),
          if (reveladas.isNotEmpty) ...[
            const SizedBox(height: 14),
            for (final c in reveladas)
              LinhaFicha(
                'Descoberta em ${c.label}',
                ajustarTexto(semPonto(quadro.remaining(c) ?? '')),
              ),
          ],
        ],
      ),
    );
  }
}
