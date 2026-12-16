import 'package:flutter/material.dart';

/// Rótulo do campo livre que o Mestre pode acrescentar em qualquer bloco.
const String rotuloAnotacoes = 'Anotações';

class CampoEditavel {
  final String rotulo;
  final String valor;

  const CampoEditavel(this.rotulo, this.valor);
}

/// Caixas de texto para o Mestre reescrever um bloco do jeito que vai
/// narrar. Campo deixado em branco sai da ficha.
class FormularioEdicao extends StatefulWidget {
  final String? rotuloTitulo;
  final String? titulo;
  final List<CampoEditavel> campos;

  /// Valores na ordem de [campos].
  final void Function(String? titulo, List<String> valores) aoConcluir;
  final VoidCallback aoCancelar;

  /// Desfaz tudo e volta ao que saiu nas tabelas.
  final VoidCallback? aoRestaurar;

  const FormularioEdicao({
    super.key,
    this.rotuloTitulo,
    this.titulo,
    required this.campos,
    required this.aoConcluir,
    required this.aoCancelar,
    this.aoRestaurar,
  });

  @override
  State<FormularioEdicao> createState() => _FormularioEdicaoState();
}

class _FormularioEdicaoState extends State<FormularioEdicao> {
  late final TextEditingController? _titulo = widget.rotuloTitulo == null
      ? null
      : TextEditingController(text: widget.titulo ?? '');
  late final List<TextEditingController> _campos = [
    for (final c in widget.campos) TextEditingController(text: c.valor),
  ];

  @override
  void dispose() {
    _titulo?.dispose();
    for (final c in _campos) {
      c.dispose();
    }
    super.dispose();
  }

  void _concluir() {
    widget.aoConcluir(_titulo?.text.trim(), [
      for (final c in _campos) c.text.trim(),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_titulo != null) ...[
          TextField(
            controller: _titulo,
            decoration: InputDecoration(labelText: widget.rotuloTitulo),
          ),
          const SizedBox(height: 10),
        ],
        for (var i = 0; i < widget.campos.length; i++) ...[
          TextField(
            controller: _campos[i],
            minLines: 1,
            maxLines: null,
            keyboardType: TextInputType.multiline,
            decoration: InputDecoration(labelText: widget.campos[i].rotulo),
          ),
          const SizedBox(height: 10),
        ],
        Text('Campo em branco sai da ficha.', style: tema.textTheme.bodySmall),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            FilledButton(onPressed: _concluir, child: const Text('Pronto')),
            TextButton(
              onPressed: widget.aoCancelar,
              child: const Text('Cancelar'),
            ),
            if (widget.aoRestaurar != null)
              TextButton(
                onPressed: widget.aoRestaurar,
                child: const Text('Voltar ao que saiu nas tabelas'),
              ),
          ],
        ),
      ],
    );
  }
}
