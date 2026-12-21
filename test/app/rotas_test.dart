import 'package:dungeon_forge/app/rotas.dart';
import 'package:dungeon_forge/app/secoes.dart';
import 'package:dungeon_forge/constants/image_path.dart';
import 'package:dungeon_forge/enums/exploration_enums.dart';
import 'package:dungeon_forge/models/receita_mapa.dart';
import 'package:dungeon_forge/presentation/features/ermos/covil_page.dart';
import 'package:dungeon_forge/presentation/features/ermos/ermos_achados.dart';
import 'package:dungeon_forge/presentation/features/salvos/salvos_page.dart';
import 'package:dungeon_forge/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Secao.porCaminho', () {
    test('caminho exato', () {
      expect(Secao.porCaminho('/solo'), Secao.solo);
      expect(Secao.porCaminho('/cidades'), Secao.urbano);
      expect(Secao.porCaminho('/mesa'), Secao.mesa);
    });

    test('ignora query string e barra no fim', () {
      expect(Secao.porCaminho('/solo?fbclid=abc'), Secao.solo);
      expect(Secao.porCaminho('/ermos/'), Secao.ermos);
      expect(Secao.porCaminho('/urbano'), Secao.urbano);
    });

    test('desconhecido cai em Masmorras', () {
      expect(Secao.porCaminho('/'), Secao.masmorras);
      expect(Secao.porCaminho(null), Secao.masmorras);
      expect(Secao.porCaminho('/xyz'), Secao.masmorras);
    });
  });

  test('o roteador lê e escreve a seção no endereço', () async {
    const leitor = LeitorDeSecao();
    final s = await leitor.parseRouteInformation(
      RouteInformation(uri: Uri.parse('/encontros?utm_source=x')),
    );
    expect(s, const Endereco(Secao.encontros));
    expect(
      leitor.restoreRouteInformation(const Endereco(Secao.salvos)).uri.path,
      '/salvos',
    );

    final rotas = RotasSecao();
    var avisos = 0;
    rotas.addListener(() => avisos++);
    await rotas.setNewRoutePath(const Endereco(Secao.ermos));
    expect(rotas.currentConfiguration, const Endereco(Secao.ermos));
    rotas.ir(Secao.ermos);
    expect(avisos, 1, reason: 'ir para a mesma seção não muda o histórico');
  });

  testWidgets('o voltar do navegador fecha a tela de cima e fica na seção', (
    tester,
  ) async {
    final rotas = RotasSecao();
    // A fonte dos testes é mais larga: o nome do app transborda na barra.
    final erroDeAntes = FlutterError.onError;
    FlutterError.onError = (d) {
      if (!d.exceptionAsString().contains('overflowed')) erroDeAntes?.call(d);
    };
    tester.view.physicalSize = const Size(2600, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp.router(
        theme: AppTheme.light,
        routerDelegate: rotas,
        routeInformationParser: const LeitorDeSecao(),
      ),
    );
    await tester.pump();
    rotas.ir(Secao.ermos);
    await tester.pump();
    rotas.navegador.currentState!.push(
      PageRouteBuilder<void>(
        pageBuilder: (_, _, _) =>
            const Text('covil', textDirection: TextDirection.ltr),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('covil'), findsOneWidget);

    var avisos = 0;
    rotas.addListener(() => avisos++);
    await rotas.setNewRoutePath(const Endereco(Secao.masmorras));
    await tester.pumpAndSettle();
    expect(find.text('covil'), findsNothing);
    expect(rotas.currentConfiguration, const Endereco(Secao.ermos));
    expect(avisos, 1, reason: 'o endereço volta a mostrar os Ermos');

    // Sem tela por cima, o voltar troca de seção.
    await rotas.setNewRoutePath(const Endereco(Secao.masmorras));
    expect(rotas.currentConfiguration, const Endereco(Secao.masmorras));
    await tester.pumpAndSettle();
    FlutterError.onError = erroDeAntes;
  });

  group('Endereço das telas de cima', () {
    test('item dos Salvos e covil dos Ermos', () {
      expect(
        Endereco.porCaminho('/salvos/1700000000000'),
        const Endereco(Secao.salvos, salvo: '1700000000000'),
      );
      expect(
        Endereco.porCaminho('/ermos/covil?x=1'),
        const Endereco(Secao.ermos, covil: true),
      );
      expect(Endereco.porCaminho('/ermos/'), const Endereco(Secao.ermos));
      expect(
        Endereco.porCaminho('/masmorras/x'),
        const Endereco(Secao.masmorras),
      );
      for (final e in const [
        Endereco(Secao.salvos, salvo: '17-arquivo'),
        Endereco(Secao.ermos, covil: true),
        Endereco(Secao.urbano),
      ]) {
        expect(Endereco.porCaminho(e.uri.toString()), e);
      }
      expect(const Endereco(Secao.ermos, covil: true).uri.path, '/ermos/covil');
    });

    Future<RotasSecao> app(
      WidgetTester tester, {
      Achado? Function()? covil,
    }) async {
      final rotas = RotasSecao(covilGuardado: covil ?? () => null);
      final erroDeAntes = FlutterError.onError;
      FlutterError.onError = (d) {
        if (!d.exceptionAsString().contains('overflowed')) erroDeAntes?.call(d);
      };
      addTearDown(() => FlutterError.onError = erroDeAntes);
      tester.view.physicalSize = const Size(2600, 1600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp.router(
          theme: AppTheme.light,
          routerDelegate: rotas,
          routeInformationParser: const LeitorDeSecao(),
        ),
      );
      await tester.pump();
      return rotas;
    }

    testWidgets('o item aberto tem endereço e o voltar o fecha', (
      tester,
    ) async {
      final rotas = await app(tester);
      rotas.abrirSalvo('42');
      await tester.pumpAndSettle();
      expect(find.byType(LeitorSalvo), findsOneWidget);
      expect(rotas.currentConfiguration.uri.path, '/salvos/42');
      expect(
        find.text('Este item não está nos Salvos deste navegador.'),
        findsOne,
      );

      // Voltar do navegador: o endereço anterior é o da lista.
      await rotas.setNewRoutePath(const Endereco(Secao.salvos));
      await tester.pumpAndSettle();
      expect(find.byType(LeitorSalvo), findsNothing);

      // Seta da barra de cima, ou voltar do Android.
      rotas.abrirSalvo('42');
      await tester.pumpAndSettle();
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(find.byType(LeitorSalvo), findsNothing);
      expect(rotas.currentConfiguration, const Endereco(Secao.salvos));

      rotas.abrirSalvo('42');
      await tester.pumpAndSettle();
      expect(await rotas.popRoute(), isTrue);
      await tester.pumpAndSettle();
      expect(rotas.currentConfiguration, const Endereco(Secao.salvos));
    });

    testWidgets('o link do covil abre o guardado; sem ele, fica nos Ermos', (
      tester,
    ) async {
      final guardado = Achado(
        tipo: DiscoveryType.lairs,
        titulo: 'Toca dos Ogros',
        resumo: 'Habitada por ogros.',
        imagem: Ilustracoes.salaCovil,
        terreno: HexTerrain.forest,
        ocupacao: LairOccupation.occupied,
        plantas: const [
          ReceitaMapa(salas: 3, porte: 'Média', secretas: [], semente: 3),
        ],
      );
      var rotas = await app(tester, covil: () => guardado);
      await rotas.setNewRoutePath(const Endereco(Secao.ermos, covil: true));
      await tester.pumpAndSettle();
      expect(find.byType(CovilPage), findsOneWidget);
      expect(rotas.currentConfiguration.uri.path, '/ermos/covil');
      await rotas.setNewRoutePath(const Endereco(Secao.ermos));
      await tester.pumpAndSettle();
      expect(find.byType(CovilPage), findsNothing);

      await tester.pumpWidget(const SizedBox());
      rotas = await app(tester);
      var avisos = 0;
      rotas.addListener(() => avisos++);
      await rotas.setNewRoutePath(const Endereco(Secao.ermos, covil: true));
      await tester.pumpAndSettle();
      expect(find.byType(CovilPage), findsNothing);
      expect(rotas.currentConfiguration, const Endereco(Secao.ermos));
      expect(avisos, 1, reason: 'o endereço é corrigido para /ermos');
    });

    testWidgets(
      'link direto para o item abre sem erro e o voltar fica no app',
      (tester) async {
        final rotas = RotasSecao(covilGuardado: () => null);
        // A fonte dos testes é mais larga: o nome do app transborda.
        final erroDeAntes = FlutterError.onError;
        FlutterError.onError = (d) {
          if (!d.exceptionAsString().contains('overflowed')) {
            erroDeAntes?.call(d);
          }
        };
        tester.view.physicalSize = const Size(2600, 1600);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(
          MaterialApp.router(
            theme: AppTheme.light,
            routerDelegate: rotas,
            routeInformationParser: const LeitorDeSecao(),
            routeInformationProvider: PlatformRouteInformationProvider(
              initialRouteInformation: RouteInformation(
                uri: Uri.parse('/salvos/xyz'),
              ),
            ),
          ),
        );
        for (var i = 0; i < 5; i++) {
          await tester.pump(const Duration(milliseconds: 200));
        }
        expect(find.byType(LeitorSalvo), findsOneWidget);
        expect(rotas.currentConfiguration.uri.path, '/salvos/xyz');
        // Voltar mostra a lista dos Salvos, que já está por baixo.
        expect(await rotas.popRoute(), isTrue);
        for (var i = 0; i < 5; i++) {
          await tester.pump(const Duration(milliseconds: 200));
        }
        expect(find.byType(LeitorSalvo), findsNothing);
        expect(rotas.currentConfiguration, const Endereco(Secao.salvos));
        FlutterError.onError = erroDeAntes;
      },
    );
  });

  group('Histórico do navegador', () {
    var voltas = 0;
    int? entrada;
    RotasSecao? rotasDoTeste;
    setUp(() {
      voltas = 0;
      entrada = null;
    });

    /// Abre o app no [endereco] e devolve as entradas que ele escreve no
    /// histórico: (caminho, troca a entrada atual).
    Future<(RotasSecao, List<(String, bool)>, PlatformRouteInformationProvider)>
    abrir(WidgetTester tester, String endereco) async {
      final historico = <(String, bool)>[];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.navigation,
        (chamada) async {
          if (chamada.method == 'routeInformationUpdated') {
            final a = chamada.arguments as Map;
            historico.add((a['uri'] as String, a['replace'] as bool));
          }
          return null;
        },
      );
      late PlatformRouteInformationProvider provedor;
      final rotas = RotasSecao(
        covilGuardado: () => null,
        // O navegador volta uma entrada: a de baixo é a da seção.
        voltarNoNavegador: () {
          voltas++;
          final secao = rotasDoTeste!.currentConfiguration.secao;
          provedor.didPushRouteInformation(
            RouteInformation(uri: Endereco(secao).uri),
          );
          return true;
        },
        entradaAtual: () => entrada,
      );
      rotasDoTeste = rotas;
      provedor = PlatformRouteInformationProvider(
        initialRouteInformation: RouteInformation(uri: Uri.parse(endereco)),
      );
      tester.view.physicalSize = const Size(2600, 1600);
      tester.view.devicePixelRatio = 1;
      await tester.pumpWidget(
        MaterialApp.router(
          theme: AppTheme.light,
          routerDelegate: rotas,
          routeInformationParser: const LeitorDeSecao(),
          routeInformationProvider: provedor,
        ),
      );
      await quadros(tester);
      return (rotas, historico, provedor);
    }

    Future<void> comFonteLarga(
      WidgetTester tester,
      Future<void> Function() corpo,
    ) async {
      final erroDeAntes = FlutterError.onError;
      FlutterError.onError = (d) {
        if (!d.exceptionAsString().contains('overflowed')) {
          erroDeAntes?.call(d);
        }
      };
      await corpo();
      FlutterError.onError = erroDeAntes;
      tester.view.reset();
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.navigation,
        null,
      );
    }

    testWidgets('link direto: a seção troca o link e o item entra por cima', (
      tester,
    ) async {
      await comFonteLarga(tester, () async {
        final (_, historico, _) = await abrir(tester, '/salvos/xyz');
        expect(historico, [('/salvos', true), ('/salvos/xyz', false)]);
      });
    });

    testWidgets('recarregar com o item aberto não empilha a seção de novo', (
      tester,
    ) async {
      await comFonteLarga(tester, () async {
        // A entrada recarregada já tem número: a seção está embaixo dela.
        entrada = 2;
        final (rotas, historico, _) = await abrir(tester, '/salvos/xyz');
        expect(find.byType(LeitorSalvo), findsOneWidget);
        expect(historico, isNotEmpty);
        expect(historico, everyElement(('/salvos/xyz', true)));
        expect(rotas.currentConfiguration.uri.path, '/salvos/xyz');
      });
    });

    testWidgets('fechar o item pela seta é o voltar do navegador', (
      tester,
    ) async {
      await comFonteLarga(tester, () async {
        final (rotas, historico, provedor) = await abrir(tester, '/salvos');
        historico.clear();
        rotas.abrirSalvo('42');
        await quadros(tester);
        await tester.tap(find.byType(BackButton));
        await quadros(tester);
        // O navegador volta uma entrada, para a da seção: nada se empilha
        // e o voltar seguinte já sai dos Salvos.
        expect(voltas, 1);
        expect(historico.first, ('/salvos/42', false));
        expect(historico.skip(1), everyElement(('/salvos', true)));
        expect(find.byType(LeitorSalvo), findsNothing);
        expect(rotas.currentConfiguration, const Endereco(Secao.salvos));

        // O voltar do navegador que fecha o item não volta de novo.
        rotas.abrirSalvo('42');
        await quadros(tester);
        provedor.didPushRouteInformation(
          RouteInformation(uri: Uri.parse('/salvos')),
        );
        await quadros(tester);
        expect(find.byType(LeitorSalvo), findsNothing);
        expect(voltas, 1);
      });
    });

    testWidgets('covil que não abre troca a entrada: o voltar não prende', (
      tester,
    ) async {
      await comFonteLarga(tester, () async {
        final (rotas, historico, provedor) = await abrir(
          tester,
          '/ermos/covil',
        );
        expect(historico, isNotEmpty);
        expect(historico, everyElement(('/ermos', true)));
        expect(rotas.currentConfiguration, const Endereco(Secao.ermos));

        // O voltar do navegador leva a uma entrada /ermos/covil antiga.
        historico.clear();
        provedor.didPushRouteInformation(
          RouteInformation(uri: Uri.parse('/ermos/covil')),
        );
        await quadros(tester);
        expect(historico, isNotEmpty);
        expect(historico, everyElement(('/ermos', true)));
      });
    });

    testWidgets('endereço desconhecido troca a entrada pela de Masmorras', (
      tester,
    ) async {
      await comFonteLarga(tester, () async {
        final (_, historico, _) = await abrir(tester, '/xyz');
        expect(historico, [('/masmorras', true)]);
      });
    });
  });
}

Future<void> quadros(WidgetTester tester) async {
  for (var i = 0; i < 6; i++) {
    await tester.pump(const Duration(milliseconds: 200));
  }
}
