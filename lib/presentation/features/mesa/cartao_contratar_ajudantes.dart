import 'package:flutter/material.dart';

import '../../../models/ficha.dart';
import '../../../services/mesa/funil.dart';
import '../../../utils/dice_roller.dart';
import '../../shared/widgets/cartao_gerador.dart';
import '../../shared/widgets/parchment.dart';
import 'cartao_da_mesa.dart';

/// Contratar ajudantes e testar a lealdade deles a cada noite (Livro I,
/// p. 77 e 78). Os ajudantes saem do mesmo gerador do funil.
class CartaoContratarAjudantes extends StatefulWidget {
  final DiceRoller? dados;
  const CartaoContratarAjudantes({super.key, this.dados});

  @override
  State<CartaoContratarAjudantes> createState() =>
      _CartaoContratarAjudantesState();
}

class _CartaoContratarAjudantesState extends State<CartaoContratarAjudantes> {
  late final _gerador = GeradorDeAjudantes(widget.dados ?? DiceRoller());
  int _carisma = 10;
  TratoDoEmpregador _trato = TratoDoEmpregador.comum;
  final List<Ajudante> _contratados = [];
  int _dia = 0;
  NoiteDeLealdade? _noite;
  PagamentoDeAprendiz? _aprendiz;

  int get _limite => limiteDeAjudantes(_carisma);

  void _contratar() => setState(() {
    _contratados.add(_gerador.ajudante());
    _noite = null;
  });

  void _fimDoDia() => setState(() {
    _dia++;
    final noite = _gerador.fimDoDia(_dia, _contratados, _trato);
    _contratados.removeWhere(noite.fogem.contains);
    _noite = noite;
  });

  void _dispensar() => setState(() {
    _contratados.clear();
    _dia = 0;
    _noite = null;
  });

  @override
  Widget build(BuildContext context) {
    final n = _contratados.length;
    final fichas = <Ficha>[?_noite, ..._contratados, ?_aprendiz];
    return cartaoDaMesa(
      titulo: 'Contratar ajudantes',
      fonte: 'Livro I, p. 77 e 78',
      controles: [
        Contador(
          texto: 'Carisma do empregador: $_carisma',
          valor: _carisma,
          minimo: 3,
          maximo: 18,
          oQue: 'Carisma',
          aoMudar: (v) => setState(() => _carisma = v),
        ),
        const SizedBox(height: 6),
        Seletor<TratoDoEmpregador>(
          rotulo: 'Como o empregador trata os ajudantes',
          valor: _trato,
          opcoes: TratoDoEmpregador.values,
          nome: (t) => '${t.rotulo}, moral ${t.moral}',
          aoMudar: (v) => setState(() => _trato = v),
        ),
        NotaDaMesa(
          _limite == 0
              ? 'Com Carisma 8 ou menos, ninguém aceita o serviço.'
              : 'Contrata até $_limite. Contratados: $n'
                    '${n == 0 ? '' : ', ${custoSemanalDosAjudantes(n)} por semana'}'
                    '${_dia == 0 ? '' : '. Dia $_dia'}.',
        ),
      ],
      botoes: {
        if (n < _limite) 'Contratar ajudante': _contratar,
        if (n > 0) 'Fim do dia': _fimDoDia,
        if (n > 0 || _dia > 0) 'Dispensar todos': _dispensar,
        'Parte do aprendiz': () =>
            setState(() => _aprendiz = _gerador.pagamentoDeAprendiz()),
      },
      resultados: fichas.isEmpty ? null : fichas,
      rodape: n > 0
          ? const Text(
              'O teste de moral de cada noite é secreto: só o Mestre vê '
              'quem vai sumir.',
            )
          : null,
    );
  }
}
