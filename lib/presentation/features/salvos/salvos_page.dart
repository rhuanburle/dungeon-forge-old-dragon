import 'dart:convert';

import 'package:flutter/material.dart';

import '../../../app/rotas.dart';
import '../../../app/secoes.dart';
import '../../../constants/image_path.dart';
import '../../../models/documento.dart';
import '../../../services/download/abrir.dart';
import '../../../services/download/baixar.dart';
import '../../../services/exportacao.dart';
import '../../../services/mapa/mapa_vtt.dart';
import '../../../services/salvos_service.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_theme.dart';
import '../../shared/mapa/painel_mapa.dart';
import '../../shared/widgets/acoes_documento.dart';
import '../../shared/widgets/edicao.dart';
import '../../shared/widgets/pagina.dart';
import '../../shared/widgets/parchment.dart';

/// Abaixo desta largura, abrir um item leva a uma tela só dele.
const larguraParaAbrirNaLista = 760.0;

class SalvosPage extends StatefulWidget {
  const SalvosPage({super.key});

  @override
  State<SalvosPage> createState() => _SalvosPageState();
}

class _SalvosPageState extends State<SalvosPage> {
  Secao? _filtro;
  String? _aberto;

  SalvosService get _servico => SalvosService.instance;

  /// No celular o item abre numa tela só dele, sem painéis em volta, com
  /// as ações na barra de cima; na tela larga ele se abre na lista.
  void _abrir(ItemSalvo item) {
    if (MediaQuery.sizeOf(context).width >= larguraParaAbrirNaLista) {
      setState(() => _aberto = _aberto == item.id ? null : item.id);
      return;
    }
    // Com o roteador do app, a tela ganha endereço (/salvos/<id>) e o
    // voltar do navegador a fecha.
    final rotas = RotasSecao.de(context);
    if (rotas != null) {
      rotas.abrirSalvo(item.id);
      return;
    }
    Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => LeitorSalvo(id: item.id)));
  }

  void _aviso(String texto) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(texto)));
  }

  Future<void> _exportar() => comAviso(context, () {
    final hoje = DateTime.now().toIso8601String().substring(0, 10);
    baixarArquivo(
      'salvos-dungeon-forge-$hoje.json',
      utf8.encode(_servico.exportarTudo()),
      'application/json',
    );
  }, 'Não deu para baixar os Salvos.');

  Future<void> _importar() async {
    final String? texto;
    try {
      texto = await abrirArquivoTexto('.json,application/json');
    } catch (erro) {
      debugPrint('Importar: $erro');
      _aviso('Não deu para ler o arquivo.');
      return;
    }
    if (texto == null) return;
    try {
      _aviso((await _servico.importar(texto)).resumo);
    } on FormatException catch (erro) {
      _aviso(erro.message);
    } catch (erro) {
      debugPrint('Importar: $erro');
      _aviso('Não deu para guardar o que veio no arquivo.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: _servico.versao,
      builder: (context, _, _) {
        final todos = _servico.todos();
        final semAbrir = _servico.deVersaoMaisNova().length;
        final itens = _filtro == null
            ? todos
            : todos.where((i) => i.secao == _filtro).toList();
        final presentes = {for (final i in todos) i.secao};

        return Pagina(
          capa: CapaPagina(
            imagem: Ilustracoes.capaSalvos,
            titulo: 'Salvos',
            abertura:
                'Masmorras, encontros e cidades que você guardou. Ficam neste '
                'navegador; exporte em Markdown ou imprima para levar à mesa, '
                'ou baixe tudo num arquivo para abrir em outro navegador.',
            acoes: [
              if (todos.isNotEmpty || semAbrir > 0)
                OutlinedButton(
                  onPressed: _exportar,
                  child: const Text('Baixar tudo'),
                ),
              if (_servico.disponivel)
                OutlinedButton(
                  onPressed: _importar,
                  child: const Text('Importar arquivo'),
                ),
            ],
          ),
          corpo: todos.isEmpty && semAbrir == 0
              ? Vazio(
                  imagem: Ilustracoes.dados,
                  texto: _servico.disponivel
                      ? 'Nada guardado ainda. Gere algo em qualquer seção e '
                            'toque em Salvar.'
                      : 'Este navegador não deixou o app guardar nada, '
                            'talvez por estar em modo privado. Use Markdown '
                            'ou Imprimir para levar os resultados.',
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (semAbrir > 0) ...[
                      Text(
                        semAbrir == 1
                            ? '1 item guardado não abre nesta versão do app. '
                                  'Ele continua guardado e vai junto no '
                                  'Baixar tudo.'
                            : '$semAbrir itens guardados não abrem nesta '
                                  'versão do app. Eles continuam guardados e '
                                  'vão junto no Baixar tudo.',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 16),
                    ],
                    if (todos.isNotEmpty)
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
                        aoAbrir: () => _abrir(item),
                        aoRenomear: () => _renomear(context, item),
                        aoApagar: () => _apagar(context, item),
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

Future<void> _renomear(BuildContext context, ItemSalvo item) async {
  final novo = await showDialog<String>(
    context: context,
    builder: (context) => _DialogoRenomear(item.titulo),
  );
  if (novo != null && novo.trim().isNotEmpty && context.mounted) {
    await comAviso(
      context,
      () => SalvosService.instance.renomear(item, novo.trim()),
      'Não deu para renomear.',
    );
  }
}

/// Devolve verdadeiro se o item saiu dos Salvos.
Future<bool> _apagar(BuildContext context, ItemSalvo item) async {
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
  if (sim != true || !context.mounted) return false;
  var apagou = false;
  await comAviso(context, () async {
    await SalvosService.instance.apagar(item);
    apagou = true;
  }, 'Não deu para apagar.');
  return apagou;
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
            const SizedBox(height: 8),
            _AcoesDoItem(
              item: item,
              aoRenomear: aoRenomear,
              aoApagar: aoApagar,
            ),
            const Divider(),
            DocumentoView(
              item.documento,
              aoMudar: (novo) => comAviso(
                context,
                () => SalvosService.instance.atualizar(item, novo),
                'Não deu para guardar a edição.',
              ),
            ),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: aoAbrir,
                child: const Text('Fechar'),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Markdown, Imprimir, Renomear e Apagar de um item guardado.
class _AcoesDoItem extends StatelessWidget {
  final ItemSalvo item;
  final VoidCallback aoRenomear;
  final VoidCallback aoApagar;

  const _AcoesDoItem({
    required this.item,
    required this.aoRenomear,
    required this.aoApagar,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        OutlinedButton(
          onPressed: () => comAviso(
            context,
            () => Exportacao.baixarMarkdown(item.documento),
            'Não deu para baixar o Markdown.',
          ),
          child: const Text('Markdown'),
        ),
        OutlinedButton(
          onPressed: () => comAviso(
            context,
            () => Exportacao.imprimir(item.documento),
            'Não deu para abrir a impressão.',
          ),
          child: const Text('Imprimir'),
        ),
        TextButton(onPressed: aoRenomear, child: const Text('Renomear')),
        TextButton(onPressed: aoApagar, child: const Text('Apagar')),
      ],
    );
  }
}

/// Um item guardado aberto sozinho, na tela estreita ou pelo endereço
/// `/salvos/<id>`. Segue o item pelo id, para mostrar o nome novo e as
/// edições assim que são gravados.
class LeitorSalvo extends StatelessWidget {
  final String id;

  const LeitorSalvo({super.key, required this.id});

  @override
  Widget build(BuildContext context) {
    final servico = SalvosService.instance;
    return ValueListenableBuilder<int>(
      valueListenable: servico.versao,
      builder: (context, _, _) {
        final item = servico.todos().where((i) => i.id == id).firstOrNull;
        return Scaffold(
          appBar: AppBar(
            title: Text(
              item?.titulo ?? 'Salvos',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          body: item == null
              ? Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(
                    'Este item não está nos Salvos deste navegador.',
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                )
              : SelectionArea(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
                    children: [
                      Text(
                        '${item.secao.titulo}, ${_data(item.criadoEm)}',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      const SizedBox(height: 8),
                      _AcoesDoItem(
                        item: item,
                        aoRenomear: () => _renomear(context, item),
                        aoApagar: () async {
                          if (await _apagar(context, item) &&
                              context.mounted) {
                            await Navigator.of(context).maybePop();
                          }
                        },
                      ),
                      const Divider(height: 24),
                      DocumentoView(
                        item.documento,
                        aoMudar: (novo) => comAviso(
                          context,
                          () => servico.atualizar(item, novo),
                          'Não deu para guardar a edição.',
                        ),
                      ),
                    ],
                  ),
                ),
        );
      },
    );
  }
}

/// Mostra um [Documento] guardado. Com [aoMudar], cada bloco pode ser
/// reescrito pelo Mestre.
class DocumentoView extends StatefulWidget {
  final Documento doc;
  final ValueChanged<Documento>? aoMudar;
  const DocumentoView(this.doc, {super.key, this.aoMudar});

  @override
  State<DocumentoView> createState() => _DocumentoViewState();
}

class _DocumentoViewState extends State<DocumentoView> {
  int? _editando;

  static const _rotuloTexto = 'Texto';

  List<CampoEditavel> _editaveis(Bloco b) => [
    for (final c in b.campos) CampoEditavel(c.rotulo, c.valor),
    if (b.paragrafos.isNotEmpty)
      CampoEditavel(_rotuloTexto, b.paragrafos.join('\n\n')),
    if (!b.campos.any((c) => c.rotulo == rotuloAnotacoes))
      const CampoEditavel(rotuloAnotacoes, ''),
  ];

  void _gravar(int i, String? titulo, List<String> valores) {
    final b = widget.doc.blocos[i];
    final campos = <Campo>[];
    for (var k = 0; k < b.campos.length; k++) {
      if (valores[k].isNotEmpty) {
        campos.add(Campo.bruto(b.campos[k].rotulo, valores[k]));
      }
    }
    var k = b.campos.length;
    var paragrafos = <String>[];
    if (b.paragrafos.isNotEmpty) {
      paragrafos = valores[k]
          .split(RegExp(r'\n\s*\n'))
          .map((p) => p.trim())
          .where((p) => p.isNotEmpty)
          .toList();
      k++;
    }
    if (k < valores.length && valores[k].isNotEmpty) {
      campos.add(Campo.bruto(rotuloAnotacoes, valores[k]));
    }
    final novo = Bloco(
      titulo == null || titulo.isEmpty ? b.titulo : titulo,
      campos: campos,
      paragrafos: paragrafos,
    );
    final d = widget.doc;
    widget.aoMudar!(
      Documento(
        titulo: d.titulo,
        subtitulo: d.subtitulo,
        blocos: [
          for (var j = 0; j < d.blocos.length; j++) j == i ? novo : d.blocos[j],
        ],
        mapa: d.mapa,
      ),
    );
    setState(() => _editando = null);
  }

  @override
  Widget build(BuildContext context) {
    final doc = widget.doc;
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
          PainelMapa(
            receita: doc.mapa!,
            titulo: doc.titulo,
            textoDasSalas: () => salasDoDocumento(doc.blocos),
            // A iluminação escolhida fica guardada com o item.
            aoMudarReceita: widget.aoMudar == null
                ? null
                : (r) => widget.aoMudar!(
                    Documento(
                      titulo: doc.titulo,
                      subtitulo: doc.subtitulo,
                      blocos: doc.blocos,
                      mapa: r,
                    ),
                  ),
          ),
          const SizedBox(height: 16),
        ],
        Grade(
          larguraMinima: 300,
          children: [
            for (var i = 0; i < doc.blocos.length; i++)
              _bloco(i, doc.blocos[i], tema),
          ],
        ),
      ],
    );
  }

  Widget _bloco(int i, Bloco b, ThemeData tema) {
    if (_editando == i) {
      final editaveis = _editaveis(b);
      return FormularioEdicao(
        rotuloTitulo: 'Título',
        titulo: b.titulo,
        campos: editaveis,
        aoConcluir: (titulo, valores) => _gravar(i, titulo, valores),
        aoCancelar: () => setState(() => _editando = null),
      );
    }
    return Column(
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
        if (widget.aoMudar != null)
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: () => setState(() => _editando = i),
              child: const Text('Editar'),
            ),
          ),
      ],
    );
  }
}

/// O campo do nome é do próprio diálogo: o controlador só é descartado
/// quando o diálogo sai da árvore, depois da animação de fechar.
class _DialogoRenomear extends StatefulWidget {
  final String titulo;

  const _DialogoRenomear(this.titulo);

  @override
  State<_DialogoRenomear> createState() => _DialogoRenomearState();
}

class _DialogoRenomearState extends State<_DialogoRenomear> {
  late final _controle = TextEditingController(text: widget.titulo);

  @override
  void dispose() {
    _controle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Renomear'),
      content: SizedBox(
        width: 380,
        child: TextField(
          controller: _controle,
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
          onPressed: () => Navigator.pop(context, _controle.text),
          child: const Text('Renomear'),
        ),
      ],
    );
  }
}
