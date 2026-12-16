import 'package:flutter/material.dart';

import '../../../app/secoes.dart';
import '../../../constants/image_path.dart';
import '../../../models/documento.dart';
import '../../../services/exportacao.dart';
import '../../../services/salvos_service.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_theme.dart';
import '../../shared/mapa/painel_mapa.dart';
import '../../shared/widgets/pagina.dart';
import '../../shared/widgets/parchment.dart';

class SalvosPage extends StatefulWidget {
  const SalvosPage({super.key});

  @override
  State<SalvosPage> createState() => _SalvosPageState();
}

class _SalvosPageState extends State<SalvosPage> {
  Secao? _filtro;
  String? _aberto;

  SalvosService get _servico => SalvosService.instance;

  Future<void> _renomear(ItemSalvo item) async {
    final controle = TextEditingController(text: item.titulo);
    final novo = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Renomear'),
        content: SizedBox(
          width: 380,
          child: TextField(
            controller: controle,
            autofocus: true,
            decoration: const InputDecoration(labelText: 'Nome'),
            onSubmitted: (v) => Navigator.pop(context, v),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, controle.text),
            child: const Text('Renomear'),
          ),
        ],
      ),
    );
    controle.dispose();
    if (novo != null && novo.trim().isNotEmpty) {
      await _servico.renomear(item, novo.trim());
    }
  }

  Future<void> _apagar(ItemSalvo item) async {
    final sim = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Apagar?'),
        content: Text('${item.titulo} sai dos Salvos e não volta.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Manter'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Apagar'),
          ),
        ],
      ),
    );
    if (sim == true) await _servico.apagar(item);
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: _servico.versao,
      builder: (context, _, _) {
        final todos = _servico.todos();
        final itens = _filtro == null
            ? todos
            : todos.where((i) => i.secao == _filtro).toList();
        final presentes = {for (final i in todos) i.secao};

        return Pagina(
          capa: const CapaPagina(
            imagem: Ilustracoes.capaSalvos,
            titulo: 'Salvos',
            abertura:
                'Masmorras, encontros e cidades que você guardou. Ficam neste '
                'navegador; exporte em Markdown ou imprima para levar à mesa.',
          ),
          corpo: todos.isEmpty
              ? const Vazio(
                  imagem: Ilustracoes.dados,
                  texto:
                      'Nada guardado ainda. Gere algo em qualquer seção e '
                      'toque em Salvar.',
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        ChoiceChip(
                          label: Text('Tudo, ${todos.length}'),
                          selected: _filtro == null,
                          onSelected: (_) => setState(() => _filtro = null),
                        ),
                        for (final s in Secao.values)
                          if (presentes.contains(s))
                            ChoiceChip(
                              label: Text(s.titulo),
                              selected: _filtro == s,
                              onSelected: (_) => setState(() => _filtro = s),
                            ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    for (final item in itens) ...[
                      _Linha(
                        item: item,
                        aberto: _aberto == item.id,
                        aoAbrir: () => setState(
                          () => _aberto = _aberto == item.id ? null : item.id,
                        ),
                        aoRenomear: () => _renomear(item),
                        aoApagar: () => _apagar(item),
                      ),
                      const SizedBox(height: 12),
                    ],
                  ],
                ),
        );
      },
    );
  }
}

String _data(DateTime d) {
  String dois(int n) => n.toString().padLeft(2, '0');
  return '${dois(d.day)}/${dois(d.month)}/${d.year}, ${dois(d.hour)}h${dois(d.minute)}';
}

class _Linha extends StatelessWidget {
  final ItemSalvo item;
  final bool aberto;
  final VoidCallback aoAbrir;
  final VoidCallback aoRenomear;
  final VoidCallback aoApagar;

  const _Linha({
    required this.item,
    required this.aberto,
    required this.aoAbrir,
    required this.aoRenomear,
    required this.aoApagar,
  });

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Painel(
      destaque: aberto,
      padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            onTap: aoAbrir,
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(item.titulo, style: AppTheme.display(19)),
                      Text(
                        '${item.secao.titulo}, ${_data(item.criadoEm)}',
                        style: tema.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                Text(
                  aberto ? 'Fechar' : 'Abrir',
                  style: AppTheme.display(15, color: AppColors.primary),
                ),
              ],
            ),
          ),
          if (aberto) ...[
            const Divider(),
            DocumentoView(item.documento),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                OutlinedButton(
                  onPressed: () => Exportacao.baixarMarkdown(item.documento),
                  child: const Text('Markdown'),
                ),
                OutlinedButton(
                  onPressed: () => Exportacao.imprimir(item.documento),
                  child: const Text('Imprimir'),
                ),
                TextButton(
                  onPressed: aoRenomear,
                  child: const Text('Renomear'),
                ),
                TextButton(onPressed: aoApagar, child: const Text('Apagar')),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// Mostra um [Documento] guardado.
class DocumentoView extends StatelessWidget {
  final Documento doc;
  const DocumentoView(this.doc, {super.key});

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (doc.subtitulo != null && doc.subtitulo!.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(
              doc.subtitulo!,
              style: tema.textTheme.bodyMedium?.copyWith(
                fontStyle: FontStyle.italic,
                color: AppColors.textSecondary,
              ),
            ),
          ),
        if (doc.mapa != null) ...[
          PainelMapa(receita: doc.mapa!, titulo: doc.titulo),
          const SizedBox(height: 16),
        ],
        Grade(
          larguraMinima: 300,
          children: [
            for (final b in doc.blocos)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(b.titulo, style: AppTheme.display(16.5, color: AppColors.primary)),
                  const SizedBox(height: 6),
                  for (final c in b.campos) LinhaFicha(c.rotulo, c.valor),
                  for (final p in b.paragrafos)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Text(p, style: tema.textTheme.bodyMedium),
                    ),
                ],
              ),
          ],
        ),
      ],
    );
  }
}
