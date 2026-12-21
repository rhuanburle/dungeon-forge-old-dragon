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
///
/// O aviso sai no ScaffoldMessenger de quando o clique aconteceu: se o
/// botão for reconstruído em outro lugar enquanto a ação roda (a capa que
/// recolhe), o aviso não se perde.
Future<void> comAviso(
  BuildContext context,
  FutureOr<void> Function() acao,
  String falha,
) async {
  final avisos = ScaffoldMessenger.maybeOf(context);
  try {
    await acao();
  } catch (erro, pilha) {
    debugPrint('$falha: $erro\n$pilha');
    final texto = erro is AvisoAoUsuario ? erro.mensagem : falha;
    avisos?.showSnackBar(SnackBar(content: Text(texto)));
  }
}

/// Botões Salvar, Markdown, PDF e Imprimir para qualquer resultado.
class AcoesDocumento extends StatefulWidget {
  final Secao secao;
  final Documento Function() documento;
  final bool compacto;

  const AcoesDocumento({
    super.key,
    required this.secao,
    required this.documento,
    this.compacto = false,
  });

  @override
  State<AcoesDocumento> createState() => _AcoesDocumentoState();
}

class _AcoesDocumentoState extends State<AcoesDocumento> {
  /// Enquanto o PDF é gerado, um segundo toque não começa outro: no
  /// celular, a segunda folha de compartilhar seria recusada.
  bool _gerandoPdf = false;

  Future<void> _salvar() {
    final avisos = ScaffoldMessenger.maybeOf(context);
    return comAviso(context, () async {
      final item = await SalvosService.instance.salvar(
        widget.secao,
        widget.documento(),
      );
      avisos?.showSnackBar(
        SnackBar(content: Text('${item.titulo} foi para os Salvos.')),
      );
    }, 'Não deu para salvar neste navegador.');
  }

  Future<void> _baixarPdf() async {
    setState(() => _gerandoPdf = true);
    final avisos = ScaffoldMessenger.maybeOf(context);
    await comAviso(context, () async {
      final repetir = await Exportacao.baixarPdf(widget.documento());
      if (repetir == null || avisos == null) return;
      // O toque no aviso é um gesto novo: o navegador volta a deixar
      // abrir a folha de compartilhar.
      avisos.showSnackBar(
        SnackBar(
          content: const Text('O PDF está pronto.'),
          duration: const Duration(seconds: 10),
          action: SnackBarAction(
            label: 'Compartilhar',
            onPressed: () => repetir().catchError((Object erro) {
              debugPrint('Compartilhar o PDF: $erro');
              avisos.showSnackBar(
                const SnackBar(content: Text('Não deu para entregar o PDF.')),
              );
            }),
          ),
        ),
      );
    }, 'Não deu para gerar o PDF.');
    if (mounted) setState(() => _gerandoPdf = false);
  }

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        OutlinedButton(onPressed: _salvar, child: const Text('Salvar')),
        if (!widget.compacto) ...[
          OutlinedButton(
            onPressed: () => comAviso(
              context,
              () => Exportacao.baixarMarkdown(widget.documento()),
              'Não deu para baixar o Markdown.',
            ),
            child: const Text('Markdown'),
          ),
          OutlinedButton(
            onPressed: _gerandoPdf ? null : _baixarPdf,
            child: Text(_gerandoPdf ? 'Gerando PDF…' : 'PDF'),
          ),
          OutlinedButton(
            onPressed: () => comAviso(
              context,
              () => Exportacao.imprimir(widget.documento()),
              'Não deu para abrir a impressão.',
            ),
            child: const Text('Imprimir'),
          ),
        ],
      ],
    );
  }
}
