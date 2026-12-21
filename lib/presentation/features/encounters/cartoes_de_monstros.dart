import 'package:flutter/material.dart';

import '../../../app/secoes.dart';
import '../../../models/documento.dart';
import '../../../models/ficha.dart';
import '../../../services/monstros/especializacoes.dart';
import '../../../utils/dice_roller.dart';
import '../../shared/widgets/cartao_gerador.dart';
import '../../shared/widgets/parchment.dart';

// Cartões do Livro III na seção Encontros: especializações (Apêndice X).

Documento _documento(String nome, List<Ficha> fichas) => documentoDeFichas(
  nome: nome,
  subtitulo: '$nome, Livro III',
  fichas: fichas,
);

/// Aplica uma especialização a um monstro de tantos DV (pp. 202–204).
class CartaoEspecializacao extends StatefulWidget {
  final DiceRoller? dados;

  const CartaoEspecializacao({super.key, this.dados});

  @override
  State<CartaoEspecializacao> createState() => _CartaoEspecializacaoState();
}

class _CartaoEspecializacaoState extends State<CartaoEspecializacao> {
  late final _gerador = GeradorDeEspecializacoes(widget.dados);
  Especializacao _especializacao = Especializacao.brutal;
  int _dv = 1;
  int _categorias = 1;
  HabilidadeDeEspecializacao? _escolhida;
  MonstroEspecializado? _resultado;

  void _aplicar() => setState(() {
    _resultado = _gerador.aplicar(
      _especializacao,
      dvBase: _dv,
      categorias: _categorias,
      escolhida: _escolhida,
    );
  });

  void _sortear() => setState(() {
    _especializacao = _gerador.sortear();
    _escolhida = null;
    _resultado = _gerador.aplicar(
      _especializacao,
      dvBase: _dv,
      categorias: _categorias,
    );
  });

  void _mudar(VoidCallback f) => setState(() {
    f();
    _resultado = null;
  });

  @override
  Widget build(BuildContext context) {
    final e = _especializacao;
    final r = _resultado;
    return CartaoGerador(
      secao: Secao.encontros,
      titulo: 'Especialização de monstro',
      fonte: 'Livro III, Apêndice X, p. 202 a 204',
      controles: [
        Seletor<Especializacao>(
          // A chave refaz o campo quando o sorteio troca a especialização.
          key: ValueKey('especializacao-${e.name}'),
          rotulo: 'Especialização',
          valor: e,
          opcoes: Especializacao.values,
          nome: (x) => '${x.nome}, p. ${x.pagina}',
          aoMudar: (v) => _mudar(() {
            _especializacao = v;
            _escolhida = null;
          }),
        ),
        const SizedBox(height: 6),
        Contador(
          texto:
              'DV do monstro: ${MonstroEspecializado.dvTexto(_dv)}'
              '${_dv == 0 ? ' DV' : ''}',
          valor: _dv,
          maximo: 30,
          oQue: 'DV',
          aoMudar: (v) => _mudar(() => _dv = v),
        ),
        if (e == Especializacao.gigante)
          Contador(
            texto: 'Categorias de tamanho acima: $_categorias',
            valor: _categorias,
            minimo: 1,
            maximo: 5,
            oQue: 'categorias',
            aoMudar: (v) => _mudar(() => _categorias = v),
          ),
        if (e.sorteiaHabilidades) ...[
          const SizedBox(height: 6),
          Seletor<HabilidadeDeEspecializacao?>(
            key: ValueKey('habilidade-${e.name}'),
            rotulo: 'Habilidade à escolha',
            valor: _escolhida,
            opcoes: [null, ...e.habilidades],
            nome: (h) => h?.nome ?? 'Sortear também',
            aoMudar: (v) => _mudar(() => _escolhida = v),
          ),
        ],
      ],
      botoes: {'Aplicar': _aplicar, 'Sortear especialização': _sortear},
      resultados: r == null ? null : [r],
      documento: (rs) => _documento('Especialização', rs),
    );
  }
}
