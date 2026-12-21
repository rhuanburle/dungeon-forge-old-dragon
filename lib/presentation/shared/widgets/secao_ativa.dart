import 'package:flutter/widgets.dart';

/// Diz a uma seção do app se ela é a que está à vista. As seções ficam
/// vivas, escondidas num IndexedStack, e o Flutter tira o foco das
/// escondidas: quem precisa do foco (os atalhos do relógio) o pede de
/// volta quando a seção reaparece.
class SecaoAtiva extends InheritedWidget {
  final bool ativa;

  const SecaoAtiva({super.key, required this.ativa, required super.child});

  /// Fora de uma seção (uma tela por cima, um teste), conta como à vista.
  static bool de(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<SecaoAtiva>()?.ativa ?? true;

  @override
  bool updateShouldNotify(SecaoAtiva antigo) => ativa != antigo.ativa;
}
