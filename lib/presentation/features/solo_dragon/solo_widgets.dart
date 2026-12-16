import 'package:flutter/material.dart';

import '../../../theme/app_colors.dart';
import '../../../theme/app_theme.dart';

/// Linha de ficha com a rolagem à direita do rótulo: "Portas  d6+d6: 11".
class LinhaRolagem extends StatelessWidget {
  final String rotulo;
  final String? dado;
  final String texto;
  final String? nota;

  const LinhaRolagem(
    this.rotulo,
    this.texto, {
    super.key,
    this.dado,
    this.nota,
  });

  @override
  Widget build(BuildContext context) {
    if (texto.trim().isEmpty) return const SizedBox.shrink();
    final tema = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                rotulo,
                style: AppTheme.display(14, color: AppColors.primary),
              ),
              if (dado != null) ...[
                const SizedBox(width: 10),
                Text(
                  dado!,
                  style: tema.textTheme.bodySmall?.copyWith(
                    color: AppColors.textTertiary,
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 2),
          Text(texto, style: tema.textTheme.bodyMedium),
          if (nota != null) ...[
            const SizedBox(height: 4),
            Text(
              nota!,
              style: tema.textTheme.bodySmall?.copyWith(
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Texto do rumor sem o ponto final que a tabela traz.
String semPonto(String s) => s.endsWith('.') ? s.substring(0, s.length - 1) : s;
