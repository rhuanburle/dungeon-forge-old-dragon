import 'package:flutter/material.dart';

import '../../../services/mesa/modo_legado.dart';
import '../../../utils/dice_roller.dart';
import '../../shared/widgets/cartao_gerador.dart';
import '../../shared/widgets/parchment.dart';
import 'cartao_da_mesa.dart';

// Modo Legado: aventuras e Turnos de Legado (Livro II, Tabelas 9.10 a
// 9.14, p. 135 a 139).

class CartaoAventuraDeLegado extends StatefulWidget {
  final DiceRoller? dados;
  const CartaoAventuraDeLegado({super.key, this.dados});

  @override
  State<CartaoAventuraDeLegado> createState() => _CartaoAventuraDeLegadoState();
}

class _CartaoAventuraDeLegadoState extends State<CartaoAventuraDeLegado> {
  late final _gerador = GeradorDeLegado(widget.dados ?? DiceRoller());
  AventuraDeLegado? _aventura;
  int _objetivos = 5;
  int _cumpridos = 0;

  @override
  Widget build(BuildContext context) {
    final vence = _cumpridos >= pontosParaVencer(_objetivos);
    return cartaoDaMesa(
      titulo: 'Aventura do Modo Legado',
      fonte: 'Livro II, Tabela 9.10, p. 135 e 136',
      controles: [
        Contador(
          texto: 'Miniobjetivos: $_objetivos',
          valor: _objetivos,
          minimo: 3,
          maximo: 5,
          oQue: 'miniobjetivos',
          aoMudar: (v) => setState(() {
            _objetivos = v;
            _cumpridos = _cumpridos.clamp(0, v);
          }),
        ),
        Contador(
          texto: 'Cumpridos: $_cumpridos',
          valor: _cumpridos,
          maximo: _objetivos,
          oQue: 'cumpridos',
          aoMudar: (v) => setState(() => _cumpridos = v),
        ),
        NotaDaMesa(
          '${vence ? 'Vitória' : 'Falha'}: vence com '
          '${pontosParaVencer(_objetivos)} cumpridos. '
          '${xpDeLegado(_cumpridos)} XP para dividir.',
        ),
      ],
      botoes: {
        'Rolar aventura': () => setState(() => _aventura = _gerador.aventura()),
      },
      resultados: switch (_aventura) {
        final a? => [a],
        null => null,
      },
    );
  }
}

class CartaoTurnoDeLegado extends StatefulWidget {
  final DiceRoller? dados;
  const CartaoTurnoDeLegado({super.key, this.dados});

  @override
  State<CartaoTurnoDeLegado> createState() => _CartaoTurnoDeLegadoState();
}

class _CartaoTurnoDeLegadoState extends State<CartaoTurnoDeLegado> {
  late final _gerador = GeradorDeLegado(widget.dados ?? DiceRoller());
  TemaDoTurno _tema = TemaDoTurno.dominio;
  SituacaoPessoal _situacao = SituacaoPessoal.cortejando;
  int _filhos = 1;
  TurnoDeLegado? _turno;

  @override
  Widget build(BuildContext context) {
    return cartaoDaMesa(
      titulo: 'Turno de Legado',
      fonte: 'Livro II, Tabelas 9.11 a 9.14, p. 137 a 139',
      controles: [
        Seletor<TemaDoTurno>(
          rotulo: 'Tema',
          valor: _tema,
          opcoes: TemaDoTurno.values,
          nome: (t) => '${t.rotulo} (Tabela ${t.tabela})',
          aoMudar: (v) => setState(() => _tema = v),
        ),
        if (_tema == TemaDoTurno.pessoal) ...[
          const SizedBox(height: 10),
          Seletor<SituacaoPessoal>(
            rotulo: 'Situação',
            valor: _situacao,
            opcoes: SituacaoPessoal.values,
            nome: (s) => s.rotulo,
            aoMudar: (v) => setState(() => _situacao = v),
          ),
          if (_situacao == SituacaoPessoal.casadoComFilhos)
            Contador(
              texto: 'Filhos: $_filhos',
              valor: _filhos,
              minimo: 1,
              maximo: 12,
              oQue: 'filhos',
              aoMudar: (v) => setState(() => _filhos = v),
            ),
        ],
        NotaDaMesa(
          _tema == TemaDoTurno.dominio
              ? 'Sem domínio, construção ou negócio, troque por dois turnos '
                    'de Missão ou Solitário. Um turno por nível do 11º ao '
                    '15º, no máximo um por ano.'
              : 'Um turno por nível do 11º ao 15º, no máximo um por ano.',
        ),
      ],
      botoes: {
        'Rolar turno': () => setState(
          () => _turno = _gerador.turno(
            _tema,
            situacao: _situacao,
            filhos: _filhos,
          ),
        ),
      },
      resultados: switch (_turno) {
        final t? => [t],
        null => null,
      },
    );
  }
}
