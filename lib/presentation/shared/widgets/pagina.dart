import 'package:flutter/material.dart';

/// Página rolável com largura máxima e margens de livro.
class Pagina extends StatelessWidget {
  final Widget capa;
  final Widget corpo;
  final double larguraMaxima;

  const Pagina({
    super.key,
    required this.capa,
    required this.corpo,
    this.larguraMaxima = 1240,
  });

  @override
  Widget build(BuildContext context) {
    final estreito = MediaQuery.sizeOf(context).width < 760;
    return SelectionArea(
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
  }
}
