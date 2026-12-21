import 'dart:async';

import 'package:flutter/material.dart';

import '../../../app/secoes.dart';
import '../../../models/documento.dart';
import '../../../services/exportacao.dart';
import '../../../services/salvos_service.dart';
import '../../../utils/aviso_ao_usuario.dart';

/// Roda [acao] e, se ela falhar, avisa na tela com [falha] em vez de
/// deixar o clique sem resposta (navegador sem espaço, modo privado,
/// download bloqueado). Um [AvisoAoUsuario] traz a própria mensagem.
Future<void> comAviso(
  BuildContext context,
  FutureOr<void> Function() acao,
  String falha,
) async {
  try {
    await acao();
  } catch (erro, pilha) {
    debugPrint('$falha: $erro\n$pilha');
    if (!context.mounted) return;
    final texto = erro is AvisoAoUsuario ? erro.mensagem : falha;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(texto)));
  }
}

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

  Future<void> _salvar(BuildContext context) => comAviso(context, () async {
    final item = await SalvosService.instance.salvar(secao, documento());
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${item.titulo} foi para os Salvos.')),
    );
  }, 'Não deu para salvar neste navegador.');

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
            onPressed: () => comAviso(
              context,
              () => Exportacao.baixarMarkdown(documento()),
              'Não deu para baixar o Markdown.',
            ),
            child: const Text('Markdown'),
          ),
          OutlinedButton(
            onPressed: () => comAviso(
              context,
              () => Exportacao.imprimir(documento()),
              'Não deu para abrir a impressão.',
            ),
            child: const Text('Imprimir'),
          ),
        ],
      ],
    );
  }
}
