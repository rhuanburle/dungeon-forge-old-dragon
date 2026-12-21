import 'package:flutter/material.dart';

import '../../../app/secoes.dart';
import '../../../models/ficha.dart';
import '../../../services/urban/telhados.dart';
import '../../../services/urban/urban_enums.dart';
import '../../../utils/dice_roller.dart';
import '../../shared/widgets/cartao_gerador.dart';
import '../../shared/widgets/parchment.dart';

/// Telhados: o tipo de cada um (p. 48) e o trajeto por cima deles, com as
/// quedas de quem não é ladrão (p. 100).
class CartaoTelhados extends StatefulWidget {
  /// Tipo de telhado pelo Status do distrito, do gerador que já existe.
  final Ficha Function(StatusDistrito) tipoDeTelhado;
  final DiceRoller? dados;

  const CartaoTelhados({super.key, required this.tipoDeTelhado, this.dados});

  @override
  State<CartaoTelhados> createState() => _CartaoTelhadosState();
}

class _CartaoTelhadosState extends State<CartaoTelhados> {
  late final _dados = widget.dados ?? DiceRoller();
  StatusDistrito _status = StatusDistrito.status3;
  int _hexagonos = 2;
  int _naoLadroes = 0;
  int _sobrecarga = 0;
  int _andares = 2;
  bool _atalho = false;
  bool _procurando = false;
  List<Ficha>? _fichas;

  Widget _contador(
    String texto,
    int valor,
    String oQue,
    ValueChanged<int> aoMudar, {
    int minimo = 0,
    int maximo = 20,
  }) => Contador(
    texto: '$texto: $valor',
    valor: valor,
    minimo: minimo,
    maximo: maximo,
    oQue: oQue,
    aoMudar: (v) => setState(() => aoMudar(v)),
  );

  @override
  Widget build(BuildContext context) => CartaoGerador(
    secao: Secao.urbano,
    titulo: 'Telhados',
    fonte: 'Tipos de telhado e trajeto por cima deles, p. 47, 48 e 100',
    controles: [
      Seletor<StatusDistrito>(
        rotulo: 'Distrito',
        valor: _status,
        opcoes: StatusDistrito.values,
        nome: (s) => s.rotulo,
        aoMudar: (v) => setState(() => _status = v),
      ),
      const SizedBox(height: 6),
      _contador(
        'Hexágonos de distrito',
        _hexagonos,
        'hexágonos',
        (v) => _hexagonos = v,
        minimo: 1,
      ),
      _contador(
        'Não ladrões',
        _naoLadroes,
        'não ladrões',
        (v) => _naoLadroes = v,
      ),
      if (_naoLadroes > 0)
        _contador(
          'Deles, com sobrecarga',
          _sobrecarga.clamp(0, _naoLadroes),
          'com sobrecarga',
          (v) => _sobrecarga = v,
          maximo: _naoLadroes,
        ),
      _contador(
        'Andares da queda',
        _andares,
        'andares',
        (v) => _andares = v,
        minimo: 1,
        maximo: 10,
      ),
      ChaveRotulada(
        'Por um atalho já aberto',
        _atalho,
        (v) => setState(() => _atalho = v),
      ),
      ChaveRotulada(
        'Alguém no chão procura pelos telhados',
        _procurando,
        (v) => setState(() => _procurando = v),
      ),
    ],
    botoes: {
      'Rolar telhado': () =>
          setState(() => _fichas = [widget.tipoDeTelhado(_status)]),
      'Atravessar': () => setState(
        () => _fichas = [
          atravessarTelhados(
            hexagonos: _hexagonos,
            naoLadroes: _naoLadroes,
            comSobrecarga: _sobrecarga.clamp(0, _naoLadroes),
            andares: _andares,
            atalho: _atalho,
            procurando: _procurando,
            dados: _dados,
          ),
        ],
      ),
    },
    resultados: _fichas,
    documento: (rs) => documentoDeFichas(
      nome: 'Telhados',
      subtitulo: 'Telhados, Guia de Campanha Urbana',
      fichas: rs,
    ),
  );
}
