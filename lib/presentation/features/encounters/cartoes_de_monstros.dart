import 'package:flutter/material.dart';

import '../../../app/secoes.dart';
import '../../../data/listas_lb3.dart';
import '../../../models/documento.dart';
import '../../../models/ficha.dart';
import '../../../services/monstros/especializacoes.dart';
import '../../../services/monstros/seletor_de_monstros.dart';
import '../../../utils/dice_roller.dart';
import '../../shared/widgets/cartao_gerador.dart';
import '../../shared/widgets/parchment.dart';

// Cartões do Livro III na seção Encontros: especializações (Apêndice X) e
// o seletor pelas listas de monstros (Apêndice XIV).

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

/// Acha um monstro pelas listas do Apêndice XIV (pp. 220–227).
class CartaoSeletorDeMonstro extends StatefulWidget {
  final DiceRoller? dados;

  const CartaoSeletorDeMonstro({super.key, this.dados});

  @override
  State<CartaoSeletorDeMonstro> createState() => _CartaoSeletorDeMonstroState();
}

class _CartaoSeletorDeMonstroState extends State<CartaoSeletorDeMonstro> {
  late final _seletor = SeletorDeMonstros(widget.dados);
  FaixaDeDv? _faixa;
  HabitatLb3? _habitat;
  ConceitoLb3? _conceito;
  bool _comQualquer = true;
  Ficha? _resultado;

  FiltroDeMonstros get _filtro => FiltroDeMonstros(
    faixa: _faixa,
    habitat: _habitat,
    conceito: _conceito,
    comOsDeQualquerHabitat: _comQualquer,
  );

  void _mudar(VoidCallback f) => setState(() {
    f();
    _resultado = null;
  });

  @override
  Widget build(BuildContext context) {
    final r = _resultado;
    return CartaoGerador(
      secao: Secao.encontros,
      titulo: 'Monstro por DV, habitat ou conceito',
      fonte: 'Livro III, Apêndice XIV, p. 220 a 227',
      controles: [
        Seletor<FaixaDeDv?>(
          rotulo: 'Dados de Vida',
          valor: _faixa,
          opcoes: [null, ...FaixaDeDv.values],
          nome: (f) => f?.rotulo ?? 'Todos',
          aoMudar: (v) => _mudar(() => _faixa = v),
        ),
        const SizedBox(height: 10),
        Seletor<HabitatLb3?>(
          rotulo: 'Habitat',
          valor: _habitat,
          opcoes: [null, ...HabitatLb3.values],
          nome: (h) => h?.rotulo ?? 'Todos',
          aoMudar: (v) => _mudar(() => _habitat = v),
        ),
        if (_habitat != null && _habitat != HabitatLb3.qualquer)
          ChaveRotulada(
            'Incluir os da lista "Qualquer"',
            _comQualquer,
            (v) => _mudar(() => _comQualquer = v),
          ),
        const SizedBox(height: 10),
        Seletor<ConceitoLb3?>(
          rotulo: 'Conceito',
          valor: _conceito,
          opcoes: [null, ...ConceitoLb3.values],
          nome: (c) => c?.rotulo ?? 'Todos',
          aoMudar: (v) => _mudar(() => _conceito = v),
        ),
      ],
      botoes: {
        'Sortear monstro': () => setState(() {
          _resultado = _seletor.sortear(_filtro) ?? ListaDeMonstros(_filtro);
        }),
        'Listar os que servem': () =>
            setState(() => _resultado = ListaDeMonstros(_filtro)),
      },
      resultados: r == null ? null : [r],
      documento: (rs) => _documento('Monstros', rs),
    );
  }
}
