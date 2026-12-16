import 'package:flutter/material.dart';

import '../../../app/secoes.dart';
import '../../../constants/image_path.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_theme.dart';
import '../../shared/widgets/acoes_documento.dart';
import '../../shared/widgets/pagina.dart';
import '../../shared/widgets/parchment.dart';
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
  final SessaoSolo _sessao = SessaoSolo();

  void _mudou() => setState(() {});

  void _novaAventura() => setState(_sessao.novaAventura);

  void _avancar() => setState(() => _sessao.avancar());

  void _investigar() {
    final r = _sessao.investigar();
    setState(() {});
    if (r == null) return;
    final aviso = r.eliminated == null
        ? 'Nada a descobrir aqui.'
        : 'Cai ${r.eliminated!.label}: ${semPonto(r.eliminatedText ?? '')}.';
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(r.found ? aviso : 'A câmara não revela nada.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Pagina(
      capa: CapaPagina(
        imagem: Ilustracoes.capaSolo,
        titulo: 'Solo Dragon',
        abertura:
            'Sem mestre à mesa, os dados contam a história. Ouça os rumores, '
            'desça e descubra quais deles eram verdade.',
        acoes: [
          FilledButton(
            onPressed: _novaAventura,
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
              if (_sessao.comodos.length > 1) ...[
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
      aoInvestigar: _investigar,
      aoProcurarPorta: () => setState(() => _sessao.procurarPortaSecreta()),
      aoAvancar: _avancar,
    );
  }
}

/// Tipo, entrada, turnos e, no fim, a Câmara Final.
class _Masmorra extends StatelessWidget {
  final SessaoSolo sessao;
  final VoidCallback aoMudar;
  const _Masmorra({required this.sessao, required this.aoMudar});

  @override
  Widget build(BuildContext context) {
    final m = sessao.masmorra;
    final q = sessao.quadro;
    final fim = sessao.camaraFinal;
    final linha = m.entranceEliminatedRow;

    return Painel(
      destaque: q.isFinalMysteryRevealed,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TituloSecao(m.entrance),
          LinhaRolagem('Masmorra', m.type, dado: '2d6: ${m.typeRoll}'),
          if (linha != null)
            LinhaRolagem(
              'Pista na entrada',
              'A linha ${linha + 1} dos rumores é falsa.',
              dado: '1d6: ${m.entranceEliminationRoll}',
            ),
          const Divider(),
          Row(
            children: [
              Expanded(child: Marcador('${sessao.comodos.length}', 'cômodos')),
              Expanded(child: Marcador('${sessao.turnos}', 'turnos')),
              TextButton(
                onPressed: () {
                  sessao.passarTurno();
                  aoMudar();
                },
                child: const Text('Passar um turno'),
              ),
            ],
          ),
          if (q.isFinalMysteryRevealed) ...[
            const Divider(),
            Text(
              'O mistério se abre',
              style: AppTheme.display(20, color: AppColors.primary),
            ),
            const SizedBox(height: 6),
            Text(
              'Criada por ${semPonto(q.remainingA ?? '')} para '
              '${semPonto(q.remainingB ?? '').toLowerCase()} '
              '${semPonto(q.remainingC ?? '')}.',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: 12),
            if (fim == null)
              FilledButton(
                onPressed: () {
                  sessao.abrirCamaraFinal();
                  aoMudar();
                },
                child: const Text('Abrir a Câmara Final'),
              )
            else ...[
              LinhaRolagem(
                'A masmorra',
                fim.aText.replaceAll(RegExp(r'\s*\([BCD]\)'), ''),
                dado: 'Subtabela A, 1d6: ${fim.aRoll}',
              ),
              LinhaRolagem(
                'E então',
                fim.subText,
                dado: 'Subtabela ${fim.subTable}, 1d6: ${fim.subRoll}',
                nota: 'Monte a câmara com isso e use o oráculo no que faltar.',
              ),
            ],
          ],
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
              'Mais ${sessao.diario.length - 40} entradas no documento salvo.',
              style: tema.textTheme.bodySmall,
            ),
        ],
      ),
    );
  }
}
