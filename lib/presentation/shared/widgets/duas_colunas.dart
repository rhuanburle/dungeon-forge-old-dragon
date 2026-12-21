import 'package:flutter/material.dart';

/// Coluna lateral de largura fixa ao lado da coluna principal; abaixo de
/// [quebra] pixels, uma sobre a outra.
///
/// Cada parte vive sob uma [GlobalKey], que o Flutter move de pai em vez
/// de recriar: girar o tablet não apaga o texto em edição, a rolagem de
/// uma lista nem o mapa que está baixando.
class DuasColunas extends StatefulWidget {
  final Widget lateral;
  final Widget principal;
  final double larguraLateral;

  /// Lado a lado, a lateral fica à direita (o mapa do covil vem antes).
  final bool lateralADireita;

  /// Uma sobre a outra, a lateral vem primeiro.
  final bool lateralEmCima;

  /// Alinhamento das partes quando uma fica sobre a outra.
  final CrossAxisAlignment alinhamentoEmpilhado;

  final double quebra;

  const DuasColunas({
    super.key,
    required this.lateral,
    required this.principal,
    required this.larguraLateral,
    this.lateralADireita = false,
    this.lateralEmCima = false,
    this.alinhamentoEmpilhado = CrossAxisAlignment.center,
    this.quebra = 900,
  });

  /// Se, com a largura [largura], as partes ficam uma sobre a outra.
  static bool empilha(double largura, {double quebra = 900}) =>
      largura < quebra;

  @override
  State<DuasColunas> createState() => _DuasColunasState();
}

class _DuasColunasState extends State<DuasColunas> {
  final _lateral = GlobalKey(debugLabel: 'lateral');
  final _principal = GlobalKey(debugLabel: 'principal');

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        final lateral = KeyedSubtree(key: _lateral, child: widget.lateral);
        final principal = KeyedSubtree(
          key: _principal,
          child: widget.principal,
        );
        if (DuasColunas.empilha(c.maxWidth, quebra: widget.quebra)) {
          final partes = widget.lateralEmCima
              ? [lateral, principal]
              : [principal, lateral];
          return Column(
            crossAxisAlignment: widget.alinhamentoEmpilhado,
            children: [partes[0], const SizedBox(height: 24), partes[1]],
          );
        }
        final lado = SizedBox(width: widget.larguraLateral, child: lateral);
        final meio = Expanded(child: principal);
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: widget.lateralADireita
              ? [meio, const SizedBox(width: 24), lado]
              : [lado, const SizedBox(width: 24), meio],
        );
      },
    );
  }
}
