import 'package:flutter/material.dart';

import '../../../app/secoes.dart';
import '../../../models/ficha.dart';
import '../../../services/urban/briga_de_taverna.dart';
import '../../../services/urban/urban_results.dart';
import '../../../utils/dice_roller.dart';
import '../../shared/widgets/cartao_gerador.dart';

/// Briga de taverna: a multidão, o nocaute e o fim (pp. 73–76).
class CartaoBriga extends StatefulWidget {
  /// Rumor confirmado para os vencedores, das tabelas de rumores.
  final RumorGerado Function() rumorConfirmado;
  final DiceRoller? dados;

  const CartaoBriga({super.key, required this.rumorConfirmado, this.dados});

  @override
  State<CartaoBriga> createState() => _CartaoBrigaState();
}

class _CartaoBrigaState extends State<CartaoBriga> {
  late final _briga = GeradorDeBriga(widget.dados);
  final Map<Brigao, int> _brigoes = {for (final b in Brigao.values) b: 0};
  int _forca = 0;
  bool _armaImprovisada = false;
  bool _improvisouAntes = false;
  InicioDaBriga? _inicio;
  Ficha? _ultimo;

  void _mostrar(Ficha f) => setState(() => _ultimo = f);

  @override
  Widget build(BuildContext context) {
    final fichas = [?_inicio, ?_ultimo];
    return CartaoGerador(
      secao: Secao.urbano,
      titulo: 'Briga de taverna',
      fonte: 'Regras não escritas, nocaute e guarda, p. 73 a 76',
      controles: [
        for (final b in Brigao.values)
          Contador(
            texto: '${b.rotulo} (CA ${b.ca}): ${_brigoes[b]}',
            valor: _brigoes[b]!,
            maximo: 30,
            oQue: b.rotulo.toLowerCase(),
            aoMudar: (v) => setState(() => _brigoes[b] = v),
          ),
        const Divider(height: 20),
        Contador(
          texto:
              'Força de quem acertou: '
              '${_forca > 0 ? '+' : ''}$_forca',
          valor: _forca,
          minimo: -3,
          maximo: 4,
          oQue: 'Força',
          aoMudar: (v) => setState(() => _forca = v),
        ),
        ChaveRotulada(
          'Com arma improvisada (+1)',
          _armaImprovisada,
          (v) => setState(() => _armaImprovisada = v),
        ),
        ChaveRotulada(
          'Improvisou a arma na rodada anterior (+1)',
          _improvisouAntes,
          (v) => setState(() => _improvisouAntes = v),
        ),
      ],
      botoes: {
        'Começar a briga': () => setState(() {
          _inicio = _briga.comecar(_brigoes);
          _ultimo = null;
        }),
        'Golpe certeiro': () => _mostrar(
          _briga.golpe(
            forca: _forca,
            armaImprovisada: _armaImprovisada,
            improvisouAntes: _improvisouAntes,
          ),
        ),
        'Fim da briga': () =>
            _mostrar(_briga.terminar(widget.rumorConfirmado())),
        'Sacaram armas': () => _mostrar(_briga.armasSacadas()),
      },
      resultados: fichas.isEmpty ? null : fichas,
      documento: (rs) => documentoDeFichas(
        nome: 'Briga de taverna',
        subtitulo: 'Briga de taverna, Guia de Campanha Urbana',
        fichas: rs,
      ),
    );
  }
}
