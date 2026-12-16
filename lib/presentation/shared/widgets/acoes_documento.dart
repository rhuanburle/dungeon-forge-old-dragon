import 'package:flutter/material.dart';

import '../../../app/secoes.dart';
import '../../../models/documento.dart';
import '../../../services/exportacao.dart';
import '../../../services/salvos_service.dart';

/// Botões Salvar, Markdown e Imprimir para qualquer resultado.
class AcoesDocumento extends StatelessWidget {
  final Secao secao;
  final Documento Function() documento;
  final bool compacto;

  const AcoesDocumento({
    super.key,
    required this.secao,
    required this.documento,
    this.compacto = false,
  });

  Future<void> _salvar(BuildContext context) async {
    final item = await SalvosService.instance.salvar(secao, documento());
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${item.titulo} foi para os Salvos.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        OutlinedButton(
          onPressed: () => _salvar(context),
          child: const Text('Salvar'),
        ),
        if (!compacto) ...[
          OutlinedButton(
            onPressed: () => Exportacao.baixarMarkdown(documento()),
            child: const Text('Markdown'),
          ),
          OutlinedButton(
            onPressed: () => Exportacao.imprimir(documento()),
            child: const Text('Imprimir'),
          ),
        ],
      ],
    );
  }
}
