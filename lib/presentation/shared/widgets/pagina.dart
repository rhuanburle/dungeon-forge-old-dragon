import 'package:flutter/material.dart';

/// Página rolável com largura máxima e margens de livro.
class Pagina extends StatelessWidget {
  final Widget capa;
  final Widget corpo;
  final double larguraMaxima;

  /// Barra presa ao pé da tela, fora da rolagem (ex.: o relógio de turnos).
  final Widget? rodape;

  const Pagina({
    super.key,
    required this.capa,
    required this.corpo,
    this.larguraMaxima = 1240,
    this.rodape,
  });

  @override
  Widget build(BuildContext context) {
    final estreito = MediaQuery.sizeOf(context).width < 760;
    final pagina = SelectionArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          estreito ? 16 : 40,
          estreito ? 16 : 32,
          estreito ? 16 : 40,
          48,
        ),
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: larguraMaxima),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [capa, SizedBox(height: estreito ? 24 : 36), corpo],
            ),
          ),
        ),
      ),
    );
    // Sempre o mesmo Column: o rodapé que aparece ou some não recria a
    // página (nem perde a rolagem e o que está em edição).
    return Column(children: [Expanded(child: pagina), ?rodape]);
  }
}
