import 'package:flutter/material.dart';

import '../../../app/secoes.dart';
import '../../../models/ficha.dart';
import '../../../theme/app_colors.dart';
import '../../shared/widgets/cartao_gerador.dart';

/// O cartão de uma tabela da Mesa, que guarda o documento na seção Mesa.
Widget cartaoDaMesa({
  required String titulo,
  required String fonte,
  List<Widget> controles = const [],
  required Map<String, VoidCallback> botoes,
  required List<Ficha>? resultados,
  Widget? rodape,
}) => CartaoGerador(
  secao: Secao.mesa,
  titulo: titulo,
  fonte: fonte,
  controles: controles,
  botoes: botoes,
  resultados: resultados,
  rodape: rodape,
  documento: (fs) =>
      documentoDeFichas(nome: titulo, subtitulo: fonte, fichas: fs),
);

/// Uma nota curta embaixo dos controles.
class NotaDaMesa extends StatelessWidget {
  final String texto;
  const NotaDaMesa(this.texto, {super.key});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 4),
    child: Text(
      texto,
      style: Theme.of(
        context,
      ).textTheme.bodySmall?.copyWith(color: AppColors.textSecondary),
    ),
  );
}
