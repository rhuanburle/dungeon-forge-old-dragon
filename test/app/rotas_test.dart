import 'package:dungeon_forge/app/rotas.dart';
import 'package:dungeon_forge/app/secoes.dart';
import 'package:dungeon_forge/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Secao.porCaminho', () {
    test('caminho exato', () {
      expect(Secao.porCaminho('/solo'), Secao.solo);
      expect(Secao.porCaminho('/cidades'), Secao.urbano);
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
    expect(s, Secao.encontros);
    expect(leitor.restoreRouteInformation(Secao.salvos).uri.path, '/salvos');

    final rotas = RotasSecao();
    var avisos = 0;
    rotas.addListener(() => avisos++);
    await rotas.setNewRoutePath(Secao.ermos);
    expect(rotas.currentConfiguration, Secao.ermos);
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
    await rotas.setNewRoutePath(Secao.masmorras);
    await tester.pumpAndSettle();
    expect(find.text('covil'), findsNothing);
    expect(rotas.currentConfiguration, Secao.ermos);
    expect(avisos, 1, reason: 'o endereço volta a mostrar os Ermos');

    // Sem tela por cima, o voltar troca de seção.
    await rotas.setNewRoutePath(Secao.masmorras);
    expect(rotas.currentConfiguration, Secao.masmorras);
    await tester.pumpAndSettle();
    FlutterError.onError = erroDeAntes;
  });
}
