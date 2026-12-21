import 'package:flutter/material.dart';

import '../../../app/secoes.dart';
import '../../../constants/image_path.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_theme.dart';
import '../../shared/widgets/parchment.dart';
import '../../shared/widgets/secao_ativa.dart';
import '../dungeon/dungeon_page.dart';
import '../encounters/encounters_page.dart';
import '../ermos/ermos_page.dart';
import '../mesa/mesa_page.dart';
import '../salvos/salvos_page.dart';
import '../solo_dragon/solo_dragon_page.dart';
import '../urbano/urbano_page.dart';

/// Moldura do app: trilho lateral no desktop, barra de seções embaixo no
/// tablet e no celular (com a marca no topo só a partir de 600 px).
/// As páginas ficam vivas num IndexedStack, então trocar de seção não
/// apaga o que já foi gerado.
class MainPage extends StatefulWidget {
  final Secao inicial;

  /// Quando presente, a troca de seção passa pelo roteador do app, que
  /// grava a seção no histórico do navegador e devolve em [inicial].
  final ValueChanged<Secao>? aoEscolher;

  const MainPage({super.key, this.inicial = Secao.masmorras, this.aoEscolher});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  late Secao _atual = widget.inicial;

  static const _paginas = <Secao, Widget>{
    Secao.masmorras: DungeonPage(),
    Secao.encontros: EncountersPage(),
    Secao.ermos: ErmosPage(),
    Secao.urbano: UrbanoPage(),
    Secao.mesa: MesaPage(),
    Secao.solo: SoloDragonPage(),
    Secao.salvos: SalvosPage(),
  };

  @override
  void didUpdateWidget(MainPage antigo) {
    super.didUpdateWidget(antigo);
    if (widget.inicial != antigo.inicial) _atual = widget.inicial;
  }

  void _ir(Secao s) {
    if (s == _atual) return;
    final aoEscolher = widget.aoEscolher;
    if (aoEscolher != null) {
      aoEscolher(s);
    } else {
      setState(() => _atual = s);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tela = MediaQuery.of(context);
    final largo = tela.size.width >= 1000;
    final comMarca = !largo && tela.size.width >= 600;
    // Com o teclado aberto a barra só tomaria espaço do campo em edição.
    final comBarra = !largo && tela.viewInsets.bottom == 0;
    final conteudo = IndexedStack(
      index: Secao.values.indexOf(_atual),
      children: [
        for (final s in Secao.values)
          SecaoAtiva(ativa: s == _atual, child: _paginas[s]!),
      ],
    );

    return Title(
      title: '${_atual.titulo} | Dungeon Forge',
      color: AppColors.primary,
      child: Scaffold(
        bottomNavigationBar: comBarra
            ? _Barra(atual: _atual, aoEscolher: _ir)
            : null,
        // Estrutura fixa em todas as larguras: só o trilho e o topo entram
        // e saem, e as seções (com o que está em edição) não são recriadas.
        body: Column(
          children: [
            if (comMarca) const _Topo(),
            Expanded(
              child: SafeArea(
                top: !comMarca,
                bottom: false,
                child: Row(
                  children: [
                    if (largo) ...[
                      _Trilho(atual: _atual, aoEscolher: _ir),
                      const VerticalDivider(width: 1),
                    ],
                    Expanded(key: const ValueKey('conteudo'), child: conteudo),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Marca extends StatelessWidget {
  final double tamanho;
  const _Marca({this.tamanho = 22});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Ilustracao(
          Ilustracoes.icone,
          width: tamanho * 1.9,
          height: tamanho * 1.9,
        ),
        const SizedBox(width: 10),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Dungeon Forge',
              style: AppTheme.display(tamanho, weight: FontWeight.w700),
            ),
            Text(
              'para Old Dragon 2',
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(fontStyle: FontStyle.italic),
            ),
          ],
        ),
      ],
    );
  }
}

class _Trilho extends StatelessWidget {
  final Secao atual;
  final ValueChanged<Secao> aoEscolher;

  const _Trilho({required this.atual, required this.aoEscolher});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 252,
      color: AppColors.surfaceLight,
      padding: const EdgeInsets.fromLTRB(20, 28, 12, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _Marca(),
          const SizedBox(height: 36),
          for (final s in Secao.values)
            _ItemTrilho(
              secao: s,
              selecionado: s == atual,
              aoTocar: () => aoEscolher(s),
            ),
          const Spacer(),
          Text(
            'Ferramenta de fã, sem vínculo com a editora. '
            'As regras vêm dos livros de Old Dragon 2.',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: AppColors.textTertiary,
              fontSize: 12.5,
            ),
          ),
        ],
      ),
    );
  }
}

class _ItemTrilho extends StatelessWidget {
  final Secao secao;
  final bool selecionado;
  final VoidCallback aoTocar;

  const _ItemTrilho({
    required this.secao,
    required this.selecionado,
    required this.aoTocar,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.only(bottom: 4),
      child: Semantics(
        button: true,
        selected: selecionado,
        child: Material(
          color: selecionado ? AppColors.background : Colors.transparent,
          child: InkWell(
            onTap: aoTocar,
            hoverColor: AppColors.hover,
            child: Container(
              padding: const EdgeInsets.fromLTRB(14, 9, 10, 10),
              decoration: BoxDecoration(
                border: Border(
                  left: BorderSide(
                    color: selecionado ? AppColors.primary : Colors.transparent,
                    width: 3,
                  ),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    secao.titulo,
                    style: AppTheme.display(
                      18,
                      color: selecionado
                          ? AppColors.primary
                          : AppColors.textPrimary,
                    ),
                  ),
                  Text(
                    secao.resumo,
                    style: Theme.of(
                      context,
                    ).textTheme.bodySmall?.copyWith(fontSize: 12.5),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Topo extends StatelessWidget {
  const _Topo();

  @override
  Widget build(BuildContext context) {
    return const Material(
      color: AppColors.surfaceLight,
      child: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(16, 12, 16, 10),
              child: _Marca(tamanho: 21),
            ),
            Divider(height: 1),
          ],
        ),
      ),
    );
  }
}

/// Ícone e nome curto de cada seção na barra de baixo.
const _naBarra = <Secao, (IconData, IconData, String)>{
  Secao.masmorras: (Icons.castle_outlined, Icons.castle, 'Masmorras'),
  Secao.encontros: (Icons.groups_outlined, Icons.groups, 'Encontros'),
  Secao.ermos: (Icons.forest_outlined, Icons.forest, 'Ermos'),
  Secao.urbano: (Icons.location_city_outlined, Icons.location_city, 'Cidades'),
  Secao.mesa: (Icons.casino_outlined, Icons.casino, 'Mesa'),
  Secao.solo: (Icons.person_outline, Icons.person, 'Solo'),
  Secao.salvos: (Icons.bookmark_border, Icons.bookmark, 'Salvos'),
};

/// As sete seções embaixo, ao alcance do polegar e todas à vista.
class _Barra extends StatelessWidget {
  final Secao atual;
  final ValueChanged<Secao> aoEscolher;

  const _Barra({required this.atual, required this.aoEscolher});

  @override
  Widget build(BuildContext context) {
    return Material(
      key: const ValueKey('barra-secoes'),
      color: AppColors.surfaceLight,
      child: SafeArea(
        top: false,
        child: DecoratedBox(
          decoration: const BoxDecoration(
            border: Border(top: BorderSide(color: AppColors.border)),
          ),
          child: Row(
            children: [
              for (final s in Secao.values)
                Expanded(
                  child: _ItemBarra(
                    key: ValueKey('barra-${s.name}'),
                    secao: s,
                    selecionado: s == atual,
                    aoTocar: () => aoEscolher(s),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ItemBarra extends StatelessWidget {
  final Secao secao;
  final bool selecionado;
  final VoidCallback aoTocar;

  const _ItemBarra({
    super.key,
    required this.secao,
    required this.selecionado,
    required this.aoTocar,
  });

  @override
  Widget build(BuildContext context) {
    final (vazio, cheio, rotulo) = _naBarra[secao]!;
    final cor = selecionado ? AppColors.primary : AppColors.textSecondary;
    return Semantics(
      button: true,
      selected: selecionado,
      label: secao.titulo,
      child: Tooltip(
        message: secao.titulo,
        excludeFromSemantics: true,
        child: InkWell(
          onTap: aoTocar,
          child: Container(
            constraints: const BoxConstraints(minHeight: 58),
            padding: const EdgeInsets.fromLTRB(2, 6, 2, 6),
            decoration: BoxDecoration(
              border: Border(
                top: BorderSide(
                  color: selecionado ? AppColors.primary : Colors.transparent,
                  width: 2.5,
                ),
              ),
            ),
            // O leitor de tela lê o nome inteiro ("Solo Dragon"), não o
            // rótulo curto.
            child: ExcludeSemantics(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(selecionado ? cheio : vazio, size: 22, color: cor),
                  const SizedBox(height: 3),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      rotulo,
                      maxLines: 1,
                      // A fonte do texto, mais estreita que a dos títulos:
                      // "Encontros" cabe inteiro num telefone de 360 px.
                      style: TextStyle(
                        fontSize: 12.5,
                        height: 1.1,
                        color: cor,
                        fontWeight: selecionado
                            ? FontWeight.w700
                            : FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
