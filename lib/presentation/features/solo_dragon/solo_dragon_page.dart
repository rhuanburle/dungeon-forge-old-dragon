import 'package:flutter/material.dart';

import '../../../app/secoes.dart';
import '../../../constants/image_path.dart';
import '../../../services/sessao_service.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_theme.dart';
import '../../../utils/texto.dart';
import '../../shared/widgets/acoes_documento.dart';
import '../../shared/widgets/pagina.dart';
import '../../shared/widgets/parchment.dart';
import '../../shared/widgets/relogio.dart';
import 'solo_comodo.dart';
import 'solo_documento.dart';
import 'solo_grupo.dart';
import 'solo_quadro_rumores.dart';
import 'solo_sessao.dart';
import 'solo_widgets.dart';

/// Solo Dragon: masmorra para um jogador só (LB2, Apêndice V).
class SoloDragonPage extends StatefulWidget {
  const SoloDragonPage({super.key});

  @override
  State<SoloDragonPage> createState() => _SoloDragonPageState();
}

class _SoloDragonPageState extends State<SoloDragonPage> {
  static const _chaveSessao = 'solo';

  final SessaoSolo _sessao = SessaoSolo();

  @override
  void initState() {
    super.initState();
    final guardada = SessaoService.instance.ler(_chaveSessao);
    if (guardada != null && !_sessao.restaurar(guardada)) {
      SessaoService.instance.guardarAnterior(_chaveSessao);
    }
  }

  /// Toda mudança na tela passa por aqui; a aventura é guardada junto, para
  /// voltar se a página recarregar.
  @override
  void setState(VoidCallback fn) {
    super.setState(fn);
    SessaoService.instance.gravar(_chaveSessao, _sessao.toJson());
  }

  void _mudou() => setState(() {});

  void _novaAventura() => setState(_sessao.novaAventura);

  /// Com uma exploração em andamento, pergunta antes de jogá-la fora.
  Future<void> _confirmarNovaAventura() async {
    if (_sessao.comodos.isEmpty || _sessao.terminada) {
      _novaAventura();
      return;
    }
    final sim = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Começar outra masmorra?'),
        content: Text(
          'A exploração atual, com ${_sessao.comodos.length} '
          '${_sessao.comodos.length == 1 ? 'cômodo' : 'cômodos'}, some. '
          'Use Salvar antes se quiser guardar o diário.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Continuar nesta'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Nova masmorra'),
          ),
        ],
      ),
    );
    if (sim == true && mounted) _novaAventura();
  }

  void _avancar() => setState(() => _sessao.avancar());

  void _abrirCamaraFinal() => setState(() => _sessao.abrirCamaraFinal());

  @override
  Widget build(BuildContext context) {
    final s = _sessao;
    final passar = s.podePassarTurno
        ? () => setState(() => s.passarTurno())
        : null;
    final desfazer = s.podeDesfazer ? () => setState(s.desfazer) : null;
    return AtalhosDoRelogio(
      aoPassar: passar,
      aoDescansar: s.podePassarTurno
          ? () => setState(() => s.passarTurno(descanso: true))
          : null,
      aoDesfazer: desfazer,
      child: _pagina(passar, desfazer),
    );
  }

  Widget _pagina(VoidCallback? passar, VoidCallback? desfazer) {
    return Pagina(
      rodape: _sessao.podePassarTurno
          ? BarraDoRelogio(
              relogio: _sessao.relogio,
              aoPassar: passar,
              aoDesfazer: desfazer,
            )
          : null,
      capa: CapaPagina(
        imagem: Ilustracoes.capaSolo,
        titulo: 'Solo Dragon',
        abertura:
            'Sem mestre à mesa, os dados contam a história. Ouça os rumores, '
            'desça e descubra quais deles eram verdade.',
        acoes: [
          FilledButton(
            onPressed: _confirmarNovaAventura,
            child: const Text('Nova masmorra'),
          ),
          AcoesDocumento(
            secao: Secao.solo,
            documento: () => sessaoParaDocumento(_sessao),
          ),
        ],
      ),
      corpo: LayoutBuilder(
        builder: (context, c) {
          final lateral = Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _Masmorra(sessao: _sessao, aoMudar: _mudou),
              const SizedBox(height: 16),
              QuadroRumores(quadro: _sessao.quadro),
              const SizedBox(height: 16),
              PainelOraculo(sessao: _sessao, aoMudar: _mudou),
              const SizedBox(height: 16),
              PainelGrupo(sessao: _sessao, aoMudar: _mudou),
            ],
          );
          final principal = Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _comodo(),
              if (_sessao.comodos.length > 1 && !_sessao.terminada) ...[
                const SizedBox(height: 16),
                _Caminho(
                  sessao: _sessao,
                  aoEscolher: (i) => setState(() => _sessao.voltarPara(i)),
                ),
              ],
              const SizedBox(height: 16),
              _Diario(sessao: _sessao),
            ],
          );
          if (c.maxWidth < 900) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [principal, const SizedBox(height: 24), lateral],
            );
          }
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(width: 440, child: lateral),
              const SizedBox(width: 24),
              Expanded(child: principal),
            ],
          );
        },
      ),
    );
  }

  Widget _comodo() {
    final sala = _sessao.comodoAtual;
    if (_sessao.terminada) {
      return PainelFim(sessao: _sessao, aoRecomecar: _novaAventura);
    }
    if (sala == null) {
      return Painel(
        child: Vazio(
          imagem: Ilustracoes.salaVazia,
          texto: 'A entrada está diante de você. O resto é escuro.',
          acao: FilledButton(
            onPressed: _avancar,
            child: const Text('Entrar na masmorra'),
          ),
        ),
      );
    }
    return PainelComodo(
      sala: sala,
      numero: _sessao.atual + 1,
      misterioDesvendado: _sessao.misterioDesvendado,
      aoProcurarPorta: (elfo) =>
          setState(() => _sessao.procurarPortaSecreta(elfo: elfo)),
      aoAvancar: _avancar,
      aoAbrirCamaraFinal: _abrirCamaraFinal,
    );
  }
}

/// Tipo, entrada, turnos e, quando desvendado, o mistério.
class _Masmorra extends StatelessWidget {
  final SessaoSolo sessao;
  final VoidCallback aoMudar;
  const _Masmorra({required this.sessao, required this.aoMudar});

  @override
  Widget build(BuildContext context) {
    final m = sessao.masmorra;
    final q = sessao.quadro;
    final linha = m.entranceEliminatedRow;
    final tema = Theme.of(context);

    return Painel(
      destaque: q.isFinalMysteryRevealed,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TituloSecao(nomeDaEntrada(m)),
          LinhaRolagem(
            'Masmorra',
            entradaLivre(m)
                ? 'Tipo e entrada à sua escolha. Decida ou pergunte ao '
                      'oráculo.'
                : m.type,
            dado: '2d6: ${m.typeRoll}',
          ),
          if (linha != null)
            LinhaRolagem(
              'Pista na entrada',
              'A linha ${linha + 1} dos rumores é falsa.',
              dado: '1d6: ${m.entranceEliminationRoll}',
            ),
          const Divider(),
          ControlesRelogio(
            relogio: sessao.relogio,
            marcadores: [Marcador('${sessao.comodos.length}', 'cômodos')],
            aoMudarBarulho: (v) {
              sessao.mudarBarulho(v);
              aoMudar();
            },
            aoPassar: sessao.podePassarTurno
                ? () {
                    sessao.passarTurno();
                    aoMudar();
                  }
                : null,
            aoDescansar: sessao.podePassarTurno
                ? () {
                    sessao.passarTurno(descanso: true);
                    aoMudar();
                  }
                : null,
            aoAcender: sessao.podePassarTurno
                ? (f) {
                    sessao.acender(f);
                    aoMudar();
                  }
                : null,
            aoApagar: sessao.podePassarTurno
                ? (i) {
                    sessao.apagar(i);
                    aoMudar();
                  }
                : null,
            aoDesfazer: sessao.podeDesfazer
                ? () {
                    sessao.desfazer();
                    aoMudar();
                  }
                : null,
            origemDoErrante: 'tirado da coluna Encontros',
          ),
          if (q.isFinalMysteryRevealed) ...[
            const Divider(),
            Text(
              'O mistério se abre',
              style: AppTheme.display(20, color: AppColors.primary),
            ),
            const SizedBox(height: 6),
            Text(fraseDoMisterio(q), style: tema.textTheme.bodyLarge),
          ],
        ],
      ),
    );
  }
}

/// A aventura acabou: o mistério, a Câmara Final e o recomeço.
class PainelFim extends StatelessWidget {
  final SessaoSolo sessao;
  final VoidCallback aoRecomecar;
  const PainelFim({super.key, required this.sessao, required this.aoRecomecar});

  @override
  Widget build(BuildContext context) {
    final fim = sessao.camaraFinal!;
    final tema = Theme.of(context);
    return Painel(
      destaque: true,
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
                      'A Câmara Final',
                      style: AppTheme.display(24, color: AppColors.primary),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      fraseDoMisterio(sessao.quadro),
                      style: tema.textTheme.titleMedium,
                    ),
                  ],
                ),
              ),
              Ilustracao(Ilustracoes.salaCovil, width: 96, height: 96),
            ],
          ),
          const SizedBox(height: 8),
          const Fio(largura: 120),
          const SizedBox(height: 14),
          LinhaRolagem(
            'A masmorra',
            resultadoDaMasmorra(fim),
            dado: 'Subtabela A, 1d6: ${fim.aRoll}',
          ),
          LinhaRolagem(
            'E então',
            fim.subText,
            dado: 'Subtabela ${fim.subTable}, 1d6: ${fim.subRoll}',
            nota: 'Monte a câmara com isso e use o oráculo no que faltar.',
          ),
          Text(
            ajustarTexto(
              'A exploração termina aqui, depois de '
              '${sessao.comodos.length} cômodos e ${sessao.turnos} turnos.',
            ),
            style: tema.textTheme.bodyMedium?.copyWith(
              fontStyle: FontStyle.italic,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: aoRecomecar,
              child: const Text('Nova masmorra'),
            ),
          ),
        ],
      ),
    );
  }
}

/// Cômodos já visitados, para voltar a algum.
class _Caminho extends StatelessWidget {
  final SessaoSolo sessao;
  final ValueChanged<int> aoEscolher;
  const _Caminho({required this.sessao, required this.aoEscolher});

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Painel(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const TituloSecao('O caminho'),
          Wrap(
            spacing: 4,
            runSpacing: 0,
            children: [
              for (int i = 0; i < sessao.comodos.length; i++)
                i == sessao.atual
                    ? Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        child: Text(
                          'Sala ${i + 1}, ${sessao.comodos[i].type}',
                          style: AppTheme.display(15, color: AppColors.primary),
                        ),
                      )
                    : TextButton(
                        style: TextButton.styleFrom(
                          foregroundColor: AppColors.textSecondary,
                        ),
                        onPressed: () => aoEscolher(i),
                        child: Text(
                          'Sala ${i + 1}, ${sessao.comodos[i].type}',
                          style: tema.textTheme.bodyMedium?.copyWith(
                            color: AppColors.textSecondary,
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

/// Diário da aventura, do mais recente ao mais antigo.
class _Diario extends StatelessWidget {
  final SessaoSolo sessao;
  const _Diario({required this.sessao});

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Painel(
      color: AppColors.surfaceLight,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const TituloSecao('Diário'),
          for (final e in sessao.diario.take(40))
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: '${e.titulo}. ',
                      style: AppTheme.display(14.5, color: AppColors.primary),
                    ),
                    TextSpan(text: e.texto, style: tema.textTheme.bodyMedium),
                  ],
                ),
              ),
            ),
          if (sessao.diario.length > 40)
            Text(
              ajustarTexto(
                'Mais ${sessao.diario.length - 40} entradas no documento '
                'salvo.',
              ),
              style: tema.textTheme.bodySmall,
            ),
        ],
      ),
    );
  }
}
