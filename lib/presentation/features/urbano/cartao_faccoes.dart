import 'package:flutter/material.dart';

import '../../../app/secoes.dart';
import '../../../models/ficha.dart';
import '../../../services/urban/faccoes.dart';
import '../../../utils/dice_roller.dart';
import '../../shared/widgets/cartao_gerador.dart';
import '../../shared/widgets/parchment.dart';

/// Como o grupo mexeu com a facção, para o teste de reação (p. 40).
enum _Envolvimento {
  nenhum('Sem ajudar nem prejudicar', 0),
  ajudou('O grupo ajudou a facção (+4)', 4),
  prejudicou('O grupo prejudicou a facção (-4)', -4);

  const _Envolvimento(this.rotulo, this.modificador);
  final String rotulo;
  final int modificador;
}

/// As facções da cidade, a reação, as vinganças e o turno (pp. 38–41).
class CartaoFaccoes extends StatefulWidget {
  final DiceRoller? dados;

  const CartaoFaccoes({super.key, this.dados});

  @override
  State<CartaoFaccoes> createState() => _CartaoFaccoesState();
}

class _CartaoFaccoesState extends State<CartaoFaccoes> {
  late final _faccoes = Faccoes(widget.dados);
  final _nome = TextEditingController(text: 'Governo');
  int _nivelNova = 1;
  int _escolhida = 0;
  _Envolvimento _envolvimento = _Envolvimento.nenhum;
  Ficha? _evento;

  @override
  void dispose() {
    _nome.dispose();
    super.dispose();
  }

  Faccao? get _faccao => _faccoes.todas.isEmpty
      ? null
      : _faccoes.todas[_escolhida.clamp(0, _faccoes.todas.length - 1)];

  void _nova() => setState(() {
    final nome = _nome.text.trim();
    _faccoes.todas.add(
      Faccao(
        nome.isEmpty ? 'Facção ${_faccoes.todas.length + 1}' : nome,
        nivel: _nivelNova,
      ),
    );
    _escolhida = _faccoes.todas.length - 1;
    _nome.clear();
    _evento = null;
  });

  void _com(Ficha Function(Faccao) f) {
    final faccao = _faccao;
    if (faccao == null) return;
    setState(() => _evento = f(faccao));
  }

  @override
  Widget build(BuildContext context) {
    final faccao = _faccao;
    final todas = _faccoes.todas;
    return CartaoGerador(
      secao: Secao.urbano,
      titulo: 'Facções',
      fonte: 'Influência, recursos, reação e turno de facções, p. 38 a 41',
      controles: [
        TextField(
          controller: _nome,
          decoration: const InputDecoration(labelText: 'Nome da facção nova'),
        ),
        const SizedBox(height: 10),
        Seletor<int>(
          rotulo: 'Nível da facção nova',
          valor: _nivelNova,
          opcoes: const [1, 2, 3, 4, 5],
          nome: (n) => 'Nível $n, ${alcanceDaInfluencia[n - 1]}',
          aoMudar: (v) => setState(() => _nivelNova = v),
        ),
        if (faccao != null) ...[
          const Divider(height: 24),
          Seletor<int>(
            // A chave refaz o campo quando a lista muda.
            key: ValueKey('faccao-${todas.length}-$_escolhida'),
            rotulo: 'Facção',
            valor: todas.indexOf(faccao),
            opcoes: [for (var i = 0; i < todas.length; i++) i],
            nome: (i) => todas[i].nome,
            aoMudar: (v) => setState(() => _escolhida = v),
          ),
          const SizedBox(height: 10),
          Seletor<_Envolvimento>(
            rotulo: 'Para a reação',
            valor: _envolvimento,
            opcoes: _Envolvimento.values,
            nome: (e) => e.rotulo,
            aoMudar: (v) => setState(() => _envolvimento = v),
          ),
        ],
      ],
      botoes: {
        'Nova facção': _nova,
        if (faccao != null) ...{
          'Turno de facções': () => setState(() => _evento = _faccoes.turno()),
          'Reação': () => _com(
            (f) => _faccoes.reagir(f, modificador: _envolvimento.modificador),
          ),
          if (faccao.vinganca != null)
            'Teste de vingança': () => _com(_faccoes.testarVinganca),
          'O grupo atrapalhou': () => _com(_faccoes.grupoAtrapalhou),
          'Atrapalhou o grupo': () => _com(_faccoes.faccaoAtrapalhou),
          'Tirar a facção': () => setState(() {
            todas.remove(faccao);
            _escolhida = 0;
            _evento = null;
          }),
        },
      },
      resultados: todas.isEmpty ? null : [?_evento, _faccoes.estado()],
      documento: (rs) => documentoDeFichas(
        nome: 'Facções',
        subtitulo: 'Facções, Guia de Campanha Urbana',
        fichas: rs,
      ),
    );
  }
}
