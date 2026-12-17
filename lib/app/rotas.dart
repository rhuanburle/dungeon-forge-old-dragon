import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../presentation/features/main/main_page.dart';
import 'secoes.dart';

/// Lê a seção da barra de endereço e escreve de volta. Cada troca de seção
/// vira uma entrada no histórico, então o voltar do navegador volta de aba.
class LeitorDeSecao extends RouteInformationParser<Secao> {
  const LeitorDeSecao();

  @override
  Future<Secao> parseRouteInformation(RouteInformation routeInformation) =>
      SynchronousFuture(Secao.porCaminho(routeInformation.uri.toString()));

  @override
  RouteInformation restoreRouteInformation(Secao configuration) =>
      RouteInformation(uri: Uri(path: configuration.caminho));
}

/// Uma página só (a moldura do app); a seção atual vem do endereço.
class RotasSecao extends RouterDelegate<Secao> with ChangeNotifier {
  Secao _atual = Secao.masmorras;

  Secao get atual => _atual;

  @override
  Secao get currentConfiguration => _atual;

  void ir(Secao s) {
    if (s == _atual) return;
    _atual = s;
    notifyListeners();
  }

  /// Navegador do app: as telas abertas por cima da seção (item salvo no
  /// celular, covil dos Ermos, diálogos) ficam nele.
  final navegador = GlobalKey<NavigatorState>();

  /// O voltar do navegador fecha primeiro a tela aberta por cima, sem
  /// trocar de seção; o endereço volta a mostrar a seção em que se está.
  @override
  Future<void> setNewRoutePath(Secao configuration) {
    final nav = navegador.currentState;
    if (nav != null && nav.canPop()) {
      nav.pop();
      if (configuration != _atual) notifyListeners();
      return SynchronousFuture(null);
    }
    ir(configuration);
    return SynchronousFuture(null);
  }

  @override
  Future<bool> popRoute() => SynchronousFuture(false);

  @override
  Widget build(BuildContext context) {
    return Navigator(
      key: navegador,
      pages: [
        MaterialPage(
          key: const ValueKey('dungeon-forge'),
          child: MainPage(inicial: _atual, aoEscolher: ir),
        ),
      ],
      onDidRemovePage: (_) {},
    );
  }
}
