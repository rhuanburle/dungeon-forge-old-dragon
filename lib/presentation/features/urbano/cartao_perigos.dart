import 'package:flutter/material.dart';

import '../../../app/secoes.dart';
import '../../../models/ficha.dart';
import '../../../services/urban/perigos.dart';
import '../../../utils/dice_roller.dart';
import '../../shared/widgets/cartao_gerador.dart';
import '../../shared/widgets/parchment.dart';

/// Desastres, revoltas e invasões (apêndice A, pp. 102–107).
class CartaoPerigos extends StatefulWidget {
  final DiceRoller? dados;

  const CartaoPerigos({super.key, this.dados});

  @override
  State<CartaoPerigos> createState() => _CartaoPerigosState();
}

class _CartaoPerigosState extends State<CartaoPerigos> {
  late final _dados = widget.dados ?? DiceRoller();
  late final _gerador = GeradorDePerigos(_dados);
  late final _monstro = AtaqueDeMonstroGigante(_dados);
  PerigoUrbano _perigo = PerigoUrbano.incendio;
  bool _rendicao = false;
  int _vizinhos = 2;
  int _fechados = 1;
  int _distritos = 5;
  List<Ficha>? _fichas;

  Widget _contador(
    String texto,
    int valor,
    String oQue,
    ValueChanged<int> aoMudar, {
    int minimo = 0,
  }) => Contador(
    texto: '$texto: $valor',
    valor: valor,
    minimo: minimo,
    maximo: 30,
    oQue: oQue,
    aoMudar: (v) => setState(() => aoMudar(v)),
  );

  void _rolar() => setState(
    () => _fichas = [
      _gerador.rolar(
        _perigo,
        rendicao: _rendicao,
        vizinhos: _vizinhos,
        fechados: _fechados,
        distritos: _distritos,
      ),
    ],
  );

  @override
  Widget build(BuildContext context) => CartaoGerador(
    secao: Secao.urbano,
    titulo: 'Perigos urbanos',
    fonte: 'Desastres, revoltas e invasões, apêndice A, p. 102 a 107',
    controles: [
      Seletor<PerigoUrbano>(
        rotulo: 'O que ameaça a cidade',
        valor: _perigo,
        opcoes: PerigoUrbano.values,
        nome: (p) => p.rotulo,
        aoMudar: (v) => setState(() {
          _perigo = v;
          _fichas = null;
        }),
      ),
      if (_perigo == PerigoUrbano.invasao)
        ChaveRotulada(
          'A cidade se rendeu antes',
          _rendicao,
          (v) => setState(() => _rendicao = v),
        ),
      if (_perigo == PerigoUrbano.peste) ...[
        const SizedBox(height: 6),
        _contador(
          'Distritos vizinhos aos fechados',
          _vizinhos,
          'vizinhos',
          (v) => _vizinhos = v,
        ),
        _contador(
          'Distritos fechados',
          _fechados,
          'fechados',
          (v) => _fechados = v.clamp(1, _distritos),
          minimo: 1,
        ),
        _contador('Distritos na cidade', _distritos, 'distritos', (v) {
          _distritos = v;
          if (_fechados > v) _fechados = v;
        }, minimo: 1),
      ],
    ],
    botoes: {
      'Rolar perigo': _rolar,
      if (_perigo == PerigoUrbano.monstro) ...{
        'Rodada do monstro': () => setState(() {
          if (_monstro.abandonada) _monstro.recomecar();
          _fichas = [_monstro.rodada()];
        }),
        'Nova luta': () => setState(() {
          _monstro.recomecar();
          _fichas = null;
        }),
      },
    },
    resultados: _fichas,
    documento: (rs) => documentoDeFichas(
      nome: 'Perigos urbanos',
      subtitulo: 'Perigos urbanos, Guia de Campanha Urbana',
      fichas: rs,
    ),
  );
}
