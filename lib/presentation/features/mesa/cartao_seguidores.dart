import 'package:flutter/material.dart';

import '../../../services/mesa/seguidores.dart';
import '../../../utils/dice_roller.dart';
import '../../shared/widgets/cartao_gerador.dart';
import '../../shared/widgets/parchment.dart';
import 'cartao_da_mesa.dart';

/// Seguidores do Modo Legado por classe (Livro II, Tabelas 6.4 a 6.11).
class CartaoSeguidores extends StatefulWidget {
  final DiceRoller? dados;
  const CartaoSeguidores({super.key, this.dados});

  @override
  State<CartaoSeguidores> createState() => _CartaoSeguidoresState();
}

class _CartaoSeguidoresState extends State<CartaoSeguidores> {
  late final _gerador = GeradorDeSeguidores(widget.dados ?? DiceRoller());
  ClasseDoPatrono _classe = ClasseDoPatrono.guerreiro;
  int _carisma = 10;
  SeguidoresDoPatrono? _seguidores;

  @override
  Widget build(BuildContext context) {
    final c = _classe;
    return cartaoDaMesa(
      titulo: 'Seguidores',
      fonte: 'Modo Legado, 11º nível, Livro II, Tabelas 6.4 a 6.11, p. 62 a 70',
      controles: [
        Seletor<ClasseDoPatrono>(
          rotulo: 'Classe do patrono',
          valor: c,
          opcoes: ClasseDoPatrono.values,
          nome: (x) => '${x.rotulo} (Tabela ${x.tabela}, p. ${x.pagina})',
          aoMudar: (v) => setState(() => _classe = v),
        ),
        Contador(
          texto: 'Carisma do patrono: $_carisma',
          valor: _carisma,
          minimo: 3,
          maximo: 18,
          oQue: 'Carisma',
          aoMudar: (v) => setState(() => _carisma = v),
        ),
        NotaDaMesa(
          c.basica != null
              ? 'Um 2d6 no ${c.basica!.nomeDoChefe.toLowerCase()} e um em '
                    '${c.basica!.nomeDoGrupo}, mais um em '
                    '${c.basica!.nomeDoGrupo} por ponto de bônus de Carisma. '
                    'Repetidos não contam.'
              : 'Dois 2d6, mais um por ponto de bônus de Carisma. '
                    'Repetidos não contam.',
        ),
      ],
      botoes: {
        'Rolar seguidores': () =>
            setState(() => _seguidores = _gerador.gerar(c, _carisma)),
      },
      resultados: switch (_seguidores) {
        final s? => [s],
        null => null,
      },
      rodape: _seguidores == null
          ? null
          : const Text(
              'Leais ao patrono; ficam nas terras dele e só vão a aventuras '
              'se convidados. Quem morre é substituído por outro igual.',
            ),
    );
  }
}
