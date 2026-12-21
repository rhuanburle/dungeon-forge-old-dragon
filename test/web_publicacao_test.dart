// O que o site publica além do app: sitemap, robots, manifest, a página
// inicial e os cabeçalhos do Firebase. As seções saem do enum, para uma
// seção nova não ficar de fora.

import 'dart:convert';
import 'dart:io';

import 'package:dungeon_forge/app/secoes.dart';
import 'package:test/test.dart';

const _site = 'https://dungeon-forge-1ca19.web.app';

/// Seções públicas: os Salvos ficam no aparelho de cada um.
final _publicas = Secao.values.where((s) => s != Secao.salvos).toList();

void main() {
  test('uma fonte se chama Roboto, e o site não pede a do Google', () {
    // Sem família "Roboto" no app, o motor do Flutter na web baixa a Roboto
    // do fonts.gstatic.com ao abrir, entregando o IP de quem visita.
    final pubspec = File('pubspec.yaml').readAsStringSync();
    final bloco = RegExp(
      r'- family: Roboto\n\s+fonts:\n\s+- asset: (\S+)',
    ).firstMatch(pubspec);
    expect(bloco, isNotNull);
    expect(File(bloco!.group(1)!).existsSync(), isTrue);
  });

  test('sitemap.xml traz as seções públicas e não os Salvos', () {
    final xml = File('web/sitemap.xml').readAsStringSync();
    for (final s in _publicas) {
      expect(xml, contains('<loc>$_site${s.caminho}</loc>'), reason: s.name);
    }
    expect(xml, isNot(contains('/salvos')));
    expect(RegExp('<url>').allMatches(xml), hasLength(_publicas.length));
  });

  test('robots.txt aponta o sitemap e deixa os Salvos de fora', () {
    final robots = File('web/robots.txt').readAsStringSync();
    expect(robots, contains('Sitemap: $_site/sitemap.xml'));
    expect(robots, contains('Disallow: /salvos'));
  });

  test('manifest.json: id, língua, escopo, atalhos e capturas', () {
    final m =
        jsonDecode(File('web/manifest.json').readAsStringSync())
            as Map<String, dynamic>;
    expect(m['id'], '/');
    expect(m['lang'], 'pt-BR');
    expect(m['scope'], '/');
    final atalhos = (m['shortcuts'] as List).cast<Map<String, dynamic>>();
    expect(atalhos.map((a) => a['url']), _publicas.map((s) => s.caminho));
    for (final a in atalhos) {
      final s = _publicas.firstWhere((s) => s.caminho == a['url']);
      expect(a['name'], s.titulo);
    }
    final capturas = (m['screenshots'] as List).cast<Map<String, dynamic>>();
    expect(
      capturas.map((c) => c['form_factor']),
      containsAll(['wide', 'narrow']),
    );
    for (final c in capturas) {
      expect(File('web/${c['src']}').existsSync(), isTrue, reason: c['src']);
    }
  });

  test('index.html avisa sem JavaScript e diz a língua', () {
    final html = File('web/index.html').readAsStringSync();
    expect(html, contains('<html lang="pt-BR">'));
    expect(html, contains('<noscript>'));
    expect(html, contains('<meta property="og:locale" content="pt_BR">'));
  });

  test('firebase.json manda nosniff e Referrer-Policy em tudo', () {
    final f =
        jsonDecode(File('firebase.json').readAsStringSync())
            as Map<String, dynamic>;
    final regras = (f['hosting']['headers'] as List)
        .cast<Map<String, dynamic>>();
    final tudo = regras.firstWhere((r) => r['source'] == '**');
    final cabecalhos = {
      for (final h in (tudo['headers'] as List).cast<Map<String, dynamic>>())
        h['key']: h['value'],
    };
    expect(cabecalhos['X-Content-Type-Options'], 'nosniff');
    expect(cabecalhos['Referrer-Policy'], 'strict-origin-when-cross-origin');
  });

  test('o wasm do CanvasKit não fica um dia no cache sem versão no nome', () {
    final f =
        jsonDecode(File('firebase.json').readAsStringSync())
            as Map<String, dynamic>;
    final regras = (f['hosting']['headers'] as List)
        .cast<Map<String, dynamic>>();
    String? cacheDe(String extensao) {
      for (final r in regras.reversed) {
        final fonte = r['source'] as String;
        final m = RegExp(r'\.@\(([^)]*)\)').firstMatch(fonte);
        if (m != null && m.group(1)!.split('|').contains(extensao)) {
          for (final h in (r['headers'] as List).cast<Map<String, dynamic>>()) {
            if (h['key'] == 'Cache-Control') return h['value'] as String;
          }
        }
      }
      return null;
    }

    expect(cacheDe('wasm'), 'no-cache');
    expect(cacheDe('js'), 'no-cache');
  });
}
