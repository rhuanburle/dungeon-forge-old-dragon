import 'package:dungeon_forge/app/rotas.dart';
import 'package:dungeon_forge/app/secoes.dart';
import 'package:flutter/widgets.dart';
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
}
