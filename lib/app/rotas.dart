import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../presentation/features/ermos/covil_page.dart';
import '../presentation/features/ermos/ermos_achados.dart';
import '../presentation/features/main/main_page.dart';
import '../presentation/features/salvos/salvos_page.dart';
import 'historico/voltar.dart';
import 'secoes.dart';

/// O que a barra de endereço mostra: a seção e, quando há, a tela aberta
/// por cima dela (um item dos Salvos, o covil dos Ermos).
@immutable
class Endereco {
  final Secao secao;

  /// Id do item dos Salvos aberto numa tela só dele (`/salvos/<id>`).
  final String? salvo;

  /// O covil dos Ermos aberto por cima (`/ermos/covil`).
  final bool covil;

  const Endereco(this.secao, {this.salvo, this.covil = false});

  static Endereco porCaminho(String? caminho) {
    final uri = Uri.tryParse(caminho ?? '');
    final partes = [
      for (final p in uri?.pathSegments ?? const <String>[])
        if (p.isNotEmpty) p,
    ];
    if (partes.length == 2) {
      final secao = Secao.porCaminho('/${partes[0]}');
      if (secao == Secao.salvos) return Endereco(secao, salvo: partes[1]);
      if (secao == Secao.ermos && partes[1] == 'covil') {
        return const Endereco(Secao.ermos, covil: true);
      }
    }
    return Endereco(Secao.porCaminho(caminho));
  }

  Uri get uri {
    final base = secao.caminho.substring(1);
    if (salvo != null) return Uri(pathSegments: ['', base, salvo!]);
    if (covil) return Uri(path: '${secao.caminho}/covil');
    return Uri(path: secao.caminho);
  }

  @override
  bool operator ==(Object other) =>
      other is Endereco &&
      other.secao == secao &&
      other.salvo == salvo &&
      other.covil == covil;

  @override
  int get hashCode => Object.hash(secao, salvo, covil);

  @override
  String toString() => uri.toString();
}

/// Lê o endereço da barra e escreve de volta. Cada troca de seção, e cada
/// tela aberta por cima, vira uma entrada no histórico: o voltar do
/// navegador (ou do celular, num app instalado) volta um passo.
class LeitorDeSecao extends RouteInformationParser<Endereco> {
  const LeitorDeSecao();

  @override
  Future<Endereco> parseRouteInformation(RouteInformation routeInformation) =>
      SynchronousFuture(Endereco.porCaminho(routeInformation.uri.toString()));

  @override
  RouteInformation restoreRouteInformation(Endereco configuration) =>
      RouteInformation(uri: configuration.uri);
}

/// A moldura do app e, por cima, a tela aberta da seção; tudo vem do
/// endereço.
class RotasSecao extends RouterDelegate<Endereco> with ChangeNotifier {
  Secao _atual = Secao.masmorras;
  String? _salvo;
  Achado? _covil;

  /// Lê o covil guardado na sessão, para o endereço `/ermos/covil` abrir
  /// depois de recarregar a página. Os testes trocam.
  final Achado? Function() covilGuardado;

  /// Volta uma entrada no histórico do navegador; falso fora dele. Os
  /// testes trocam.
  final bool Function() voltarNoNavegador;

  /// Número da entrada do histórico ao abrir o app: maior que zero numa
  /// página recarregada. Os testes trocam.
  final int? Function() entradaAtual;

  RotasSecao({
    this.covilGuardado = CovilPage.achadoGuardado,
    this.voltarNoNavegador = voltarNoHistorico,
    this.entradaAtual = numeroDaEntrada,
  });

  /// A tela de cima espera um quadro antes de aparecer (ver
  /// [setInitialRoutePath]).
  bool _cimaAdiada = false;

  /// O roteador do app, quando a tela está debaixo dele (fora dos testes).
  static RotasSecao? de(BuildContext context) {
    final delegate = Router.maybeOf(context)?.routerDelegate;
    return delegate is RotasSecao ? delegate : null;
  }

  Secao get atual => _atual;

  @override
  Endereco get currentConfiguration => Endereco(
    _atual,
    salvo: _atual == Secao.salvos ? _salvo : null,
    covil: _atual == Secao.ermos && _covil != null,
  );

  /// Troca de seção; a tela que estava por cima fecha.
  void ir(Secao s) {
    if (s == _atual) return;
    _atual = s;
    _salvo = null;
    _covil = null;
    notifyListeners();
  }

  /// Abre um item dos Salvos numa tela só dele, com endereço próprio.
  void abrirSalvo(String id) {
    _atual = Secao.salvos;
    _salvo = id;
    notifyListeners();
  }

  /// Abre o covil por cima dos Ermos, com endereço próprio.
  void abrirCovil(Achado achado) {
    _atual = Secao.ermos;
    _covil = achado;
    notifyListeners();
  }

  /// Navegador do app: as telas abertas por cima da seção e os diálogos.
  final navegador = GlobalKey<NavigatorState>();

  /// Diálogos e menus abertos agora (rotas sem página).
  final _soltas = _ContaSoltas();

  /// O voltar do navegador fecha primeiro um diálogo aberto, sem mudar de
  /// tela; o endereço volta a mostrar a tela em que se está.
  @override
  Future<void> setNewRoutePath(Endereco configuration) {
    final nav = navegador.currentState;
    if (nav != null && _soltas.abertas > 0) {
      nav.pop();
      if (configuration != currentConfiguration) notifyListeners();
      return SynchronousFuture(null);
    }
    final antes = currentConfiguration;
    _atual = configuration.secao;
    _salvo = configuration.salvo;
    if (!configuration.covil) {
      _covil = null;
    } else {
      // Sem covil na memória (link direto, página recarregada), abre o
      // guardado; sem ele, fica nos Ermos.
      _covil ??= covilGuardado();
    }
    if (currentConfiguration != configuration) {
      // O endereço pedido não abre (covil que não está guardado): troca a
      // entrada do histórico em vez de empilhar outra, senão o voltar cai
      // de novo nele e o Mestre não sai da página.
      _avisarSemHistorico();
    } else if (currentConfiguration != antes) {
      notifyListeners();
    }
    return SynchronousFuture(null);
  }

  /// Avisa o roteador para trocar a entrada atual do histórico, sem criar
  /// outra.
  void _avisarSemHistorico() {
    final contexto = navegador.currentContext;
    if (contexto == null) {
      notifyListeners();
    } else {
      Router.neglect(contexto, notifyListeners);
    }
  }

  /// Primeiro endereço, ao abrir ou recarregar a página.
  ///
  /// A seção aparece sozinha no primeiro quadro e a tela de cima
  /// (`/salvos/<id>`, `/ermos/covil`) só no seguinte: a seção por baixo
  /// precisa ter sido desenhada uma vez, senão a seleção de texto dela
  /// quebra ao ordenar o que nunca foi posto na tela.
  ///
  /// O primeiro informe troca a entrada do link em vez de empilhar outra
  /// (`/xyz` vira `/masmorras`, `/ermos/covil` sem covil vira `/ermos`).
  /// Num link aberto agora, a tela de cima entra no histórico por cima da
  /// seção, e o voltar a fecha sem sair do app. Na página recarregada a
  /// seção já está na entrada de baixo, e nada se empilha.
  @override
  Future<void> setInitialRoutePath(Endereco configuration) {
    final secao = Endereco(configuration.secao);
    final recarregada = (entradaAtual() ?? 0) > 0;
    final binding = WidgetsBinding.instance;
    // Agendado antes de mudar a seção: roda antes do informe que o
    // roteador agenda ao ser avisado, e o transforma em troca.
    binding.addPostFrameCallback((_) {
      final contexto = navegador.currentContext;
      if (contexto != null) Router.neglect(contexto, () {});
      if (_cimaAdiada) {
        _cimaAdiada = false;
        notifyListeners();
      } else if (configuration != secao) {
        binding.addPostFrameCallback((_) => setNewRoutePath(configuration));
        binding.scheduleFrame();
      }
    });
    if (recarregada) {
      setNewRoutePath(configuration);
      _cimaAdiada = currentConfiguration != secao;
    } else {
      setNewRoutePath(secao);
    }
    return SynchronousFuture(null);
  }

  /// O voltar do Android: fecha o diálogo ou a tela de cima.
  @override
  Future<bool> popRoute() =>
      navegador.currentState?.maybePop() ?? SynchronousFuture(false);

  /// A tela de cima fechou por dentro do app (seta, item apagado). No
  /// navegador, é o mesmo que o voltar: a entrada de baixo é sempre a da
  /// seção, porque a tela de cima só entra no histórico por cima dela
  /// (aberta no app, por link direto ou recarregada). O voltar seguinte já
  /// leva à entrada de antes; o avançar reabre a tela, como num site.
  void _removida(Page<Object?> pagina) {
    final chave = pagina.key;
    if (chave == const ValueKey('covil') && _covil != null) {
      _covil = null;
    } else if (chave is ValueKey<String> &&
        chave.value == 'salvo:$_salvo' &&
        _salvo != null) {
      _salvo = null;
    } else {
      return;
    }
    // Fora do navegador (testes), só troca o endereço.
    if (!voltarNoNavegador()) _avisarSemHistorico();
  }

  @override
  Widget build(BuildContext context) {
    final salvo = _atual == Secao.salvos && !_cimaAdiada ? _salvo : null;
    final covil = _atual == Secao.ermos && !_cimaAdiada ? _covil : null;
    return Navigator(
      key: navegador,
      observers: [_soltas],
      pages: [
        MaterialPage(
          key: const ValueKey('dungeon-forge'),
          child: MainPage(inicial: _atual, aoEscolher: ir),
        ),
        if (salvo != null)
          MaterialPage(
            key: ValueKey('salvo:$salvo'),
            child: LeitorSalvo(id: salvo),
          ),
        if (covil != null)
          MaterialPage(
            key: const ValueKey('covil'),
            child: CovilPage(achado: covil),
          ),
      ],
      onDidRemovePage: _removida,
    );
  }
}

/// Conta as rotas sem página (diálogos, menus), que o voltar fecha antes.
class _ContaSoltas extends NavigatorObserver {
  int abertas = 0;

  static bool _solta(Route<dynamic> r) => r.settings is! Page;

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    if (_solta(route)) abertas++;
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    if (_solta(route)) abertas--;
  }

  @override
  void didRemove(Route<dynamic> route, Route<dynamic>? previousRoute) {
    if (_solta(route)) abertas--;
  }

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) {
    if (oldRoute != null && _solta(oldRoute)) abertas--;
    if (newRoute != null && _solta(newRoute)) abertas++;
  }
}
