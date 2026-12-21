import 'package:flutter/material.dart';

import '../../../app/secoes.dart';
import '../../../models/ficha.dart';
import '../../../services/urban/perseguicao_urbana.dart';
import '../../../utils/dice_roller.dart';
import '../../shared/widgets/cartao_gerador.dart';
import '../../shared/widgets/parchment.dart';

/// Movimentos escritos como "9, 9, 6"; ignora o que não é número.
List<int> lerMovimentos(String texto) => [
  for (final m in RegExp(r'\d+').allMatches(texto))
    if (int.parse(m.group(0)!) case final n when n > 0) n,
];

/// Perseguição pela Matriz de Perseguição (pp. 68–71, Tabela 3.2).
class CartaoPerseguicaoUrbana extends StatefulWidget {
  final DiceRoller? dados;

  const CartaoPerseguicaoUrbana({super.key, this.dados});

  @override
  State<CartaoPerseguicaoUrbana> createState() =>
      _CartaoPerseguicaoUrbanaState();
}

class _CartaoPerseguicaoUrbanaState extends State<CartaoPerseguicaoUrbana> {
  late final _perseguicao = PerseguicaoUrbana(
    dados: widget.dados,
    perseguidos: [9, 9],
    perseguidores: [9, 9],
  );
  final _campoPerseguidos = TextEditingController(text: '9, 9');
  final _campoPerseguidores = TextEditingController(text: '9, 9');
  List<Ficha>? _fichas;

  @override
  void dispose() {
    _campoPerseguidos.dispose();
    _campoPerseguidores.dispose();
    super.dispose();
  }

  Widget _campo(TextEditingController c, String rotulo) => Padding(
    padding: const EdgeInsets.only(top: 10),
    child: TextField(
      controller: c,
      decoration: InputDecoration(
        labelText: rotulo,
        helperText: 'Movimento de cada um, como 9, 9, 6',
      ),
    ),
  );

  /// Lê os campos; um campo sem números fica com o que já valia.
  void _lerCampos() {
    final p = _perseguicao;
    final dos = lerMovimentos(_campoPerseguidos.text);
    final dores = lerMovimentos(_campoPerseguidores.text);
    if (dos.isNotEmpty) p.perseguidos = dos;
    if (dores.isNotEmpty) p.perseguidores = dores;
  }

  @override
  Widget build(BuildContext context) {
    final p = _perseguicao;
    final pendentes = p.pendentes;
    return CartaoGerador(
      secao: Secao.urbano,
      titulo: 'Perseguição urbana',
      fonte: 'Matriz de Perseguição e obstáculos, p. 68 a 71',
      controles: [
        Seletor<AmbienteDaPerseguicao>(
          rotulo: 'Onde',
          valor: p.ambiente,
          opcoes: AmbienteDaPerseguicao.values,
          nome: (a) => a.rotulo,
          aoMudar: (v) => setState(() => p.ambiente = v),
        ),
        _campo(_campoPerseguidos, 'Perseguidos'),
        _campo(_campoPerseguidores, 'Perseguidores'),
      ],
      botoes: {
        'Correr uma rodada': () => setState(() {
          _lerCampos();
          _fichas = [p.rodada()];
        }),
        'Casa de obstáculo': () => setState(() {
          _lerCampos();
          _fichas = [...?_fichas, p.obstaculo()];
        }),
        'Nova perseguição': () => setState(() {
          p.recomecar();
          _fichas = null;
        }),
      },
      resultados: _fichas,
      rodape: Text(
        pendentes.isEmpty
            ? 'Sem a matriz, a regra do Livro II (p. 85) serve igual nas '
                  'ruas, nos esgotos e nos telhados: cartão Fuga e '
                  'perseguição, na Mesa.'
            : 'Valem na próxima rodada: '
                  '${pendentes.map((e) => e.descricao.replaceFirst('Na próxima rodada, ', '')).join(' ')}',
        style: Theme.of(context).textTheme.bodySmall,
      ),
      documento: (rs) => documentoDeFichas(
        nome: 'Perseguição urbana',
        subtitulo: 'Perseguição urbana, Guia de Campanha Urbana',
        fichas: rs,
      ),
    );
  }
}
