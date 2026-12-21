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

/// Moldura do app: trilho lateral no desktop, faixa de seções no celular.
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
    final largo = MediaQuery.sizeOf(context).width >= 1000;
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
        // Estrutura fixa nas duas larguras: só o trilho e o topo entram e
        // saem, e as seções (com o que está em edição) não são recriadas.
        body: Column(
          children: [
            if (!largo) _Topo(atual: _atual, aoEscolher: _ir),
            Expanded(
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
        Ilustracao(Ilustracoes.icone, width: tamanho * 1.9, height: tamanho * 1.9),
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
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                fontStyle: FontStyle.italic,
              ),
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
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontSize: 12.5,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Topo extends StatelessWidget {
  final Secao atual;
  final ValueChanged<Secao> aoEscolher;

  const _Topo({required this.atual, required this.aoEscolher});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surfaceLight,
      child: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: _Marca(tamanho: 21),
            ),
            // Quebra a linha em vez de rolar de lado: no celular todas as
            // seções ficam à vista, sem esconder Solo Dragon e Salvos.
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Wrap(
                children: [
                  for (final s in Secao.values)
                    InkWell(
                      onTap: () => aoEscolher(s),
                      child: Container(
                        padding: const EdgeInsets.fromLTRB(10, 8, 10, 9),
                        decoration: BoxDecoration(
                          border: Border(
                            bottom: BorderSide(
                              color: s == atual
                                  ? AppColors.primary
                                  : Colors.transparent,
                              width: 2.5,
                            ),
                          ),
                        ),
                        child: Text(
                          s.titulo,
                          style: AppTheme.display(
                            16,
                            color: s == atual
                                ? AppColors.primary
                                : AppColors.textSecondary,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const Divider(height: 1),
          ],
        ),
      ),
    );
  }
}
