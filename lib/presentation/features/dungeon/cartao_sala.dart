import 'package:flutter/material.dart';

import '../../../models/room.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_theme.dart';
import '../../shared/widgets/parchment.dart';
import 'dungeon_documento.dart';

/// Uma sala da masmorra: o que há nela, a marca de onde o grupo está e o
/// botão de editar.
class CartaoSala extends StatelessWidget {
  final Room sala;
  final String tipo;
  final List<CampoSala> campos;
  final bool editada;
  final VoidCallback aoEditar;

  /// Formulário de edição aberto no lugar das linhas.
  final Widget? formulario;
  final bool entrada;

  /// Na sala principal, o Líder que o grupo pode achar ali (LB1 p.144).
  final String? lider;
  final bool atual;
  final bool visitada;
  final VoidCallback aoMarcar;

  const CartaoSala({
    super.key,
    required this.sala,
    required this.tipo,
    required this.campos,
    required this.editada,
    required this.aoEditar,
    this.formulario,
    required this.entrada,
    this.lider,
    required this.atual,
    required this.visitada,
    required this.aoMarcar,
  });

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final papel = entrada
        ? 'Entrada'
        : lider != null
        ? 'sala principal'
        : null;

    return Painel(
      destaque: atual,
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      papel == null
                          ? 'Sala ${sala.index}'
                          : 'Sala ${sala.index}, $papel',
                      style: AppTheme.display(
                        19,
                        color: atual ? AppColors.primary : null,
                      ),
                    ),
                    Text(tipo, style: tema.textTheme.titleSmall),
                    if (lider case final l? when l.isNotEmpty)
                      Text(
                        'O grupo pode achar aqui o Líder: $l.',
                        style: tema.textTheme.bodySmall,
                      ),
                  ],
                ),
              ),
              Ilustracao(vinhetaDaSala(sala), width: 64, height: 64),
            ],
          ),
          const SizedBox(height: 10),
          if (formulario != null) ...[
            formulario!,
            const SizedBox(height: 8),
          ] else
            for (final c in campos)
              if (c.nota != null)
                _LinhaArmadilha(c)
              else
                LinhaFicha(c.rotulo, c.valor),
          Row(
            children: [
              if (visitada && !atual || editada)
                Flexible(
                  child: Text(
                    switch ((visitada && !atual, editada)) {
                      (true, true) => 'Explorada e editada',
                      (true, false) => 'Explorada',
                      _ => 'Editada',
                    },
                    style: tema.textTheme.bodySmall?.copyWith(
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ),
              // O resto da linha, com os botões encostados à direita. Num
              // celular de 420 px o cartão tem 350: o rótulo quebra em vez
              // de passar da borda ao lado do "Editar".
              Expanded(
                child: Align(
                  alignment: Alignment.centerRight,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (formulario == null)
                        TextButton(
                          onPressed: aoEditar,
                          child: const Text('Editar'),
                        ),
                      if (atual)
                        Flexible(
                          child: Text(
                            'O grupo está aqui',
                            textAlign: TextAlign.end,
                            style: AppTheme.display(
                              15,
                              color: AppColors.primary,
                            ),
                          ),
                        )
                      else
                        TextButton(
                          onPressed: aoMarcar,
                          child: const Text('Estamos aqui'),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Armadilha com o texto do livro, o nome em negrito como na p. 148.
class _LinhaArmadilha extends StatelessWidget {
  final CampoSala campo;
  const _LinhaArmadilha(this.campo);

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final nota = campo.nota!;
    final nome = campo.destaque ?? '';
    final temNome = nome.isNotEmpty && nota.startsWith(nome);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            campo.rotulo,
            style: AppTheme.display(14, color: AppColors.primary),
          ),
          const SizedBox(height: 2),
          Text.rich(
            TextSpan(
              style: tema.textTheme.bodyMedium,
              children: [
                if (temNome)
                  TextSpan(
                    text: nome,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                TextSpan(text: temNome ? nota.substring(nome.length) : nota),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
