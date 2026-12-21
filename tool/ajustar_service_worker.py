#!/usr/bin/env python3
"""Deixa o service worker do Flutter abrir qualquer seção sem rede.

O flutter_service_worker.js só responde do cache os endereços da lista
dele; /ermos, /mesa e os atalhos do manifest ficam de fora, e sem rede
recarregar uma seção dá erro. Este ajuste, rodado depois do
`flutter build web`, faz duas coisas:

1. toda navegação para uma seção (sem extensão no caminho) conta como a
   página inicial;
2. sem rede, a página inicial guardada ('/' ou 'index.html') serve para
   qualquer seção;
3. logo que assume a página, e de novo a cada abertura do app, guarda o
   que falta das fontes, dos shaders e das ilustrações; o CanvasKit que a
   página usou vem numa mensagem dela (web/index.html);
4. navegações só entram no cache com resposta boa e em HTML, e sob '/'.

Se o Flutter mudar o arquivo e um dos trechos não aparecer, o script
falha, para o ajuste não sumir em silêncio.

Uso: python3 tool/ajustar_service_worker.py [build/web/flutter_service_worker.js]
"""

import sys

ARQUIVO = sys.argv[1] if len(sys.argv) > 1 else "build/web/flutter_service_worker.js"

TROCAS = [
    (
        "if (event.request.url == origin || ",
        "if (ehSecao(event.request) || event.request.url == origin || ",
    ),
    (
        """          if (response != null) {
            return response;
          }
          throw error;""",
        """          if (response != null) {
            return response;
          }
          // Uma seção que não foi aberta com rede: serve a página inicial,
          // guardada como '/' ou como 'index.html' (esta vem na instalação).
          return cache.match('/').then((inicial) =>
            inicial || cache.match('index.html')
          ).then((inicial) => {
            if (inicial != null) {
              return inicial;
            }
            throw error;
          });""",
    ),
]

# Guarda sem esperar o que o app usa: fontes, shaders e ilustrações. Na
# primeira visita o app pode ter baixado tudo isso antes de o service worker
# valer, e aí nada entraria no cache. Roda ao assumir a página e a cada
# abertura do app, fora da instalação para não atrasá-la. As partes
# (main.dart.js_N.part.js, o PDF) ficam de fora: o app as pede logo ao abrir
# (Exportacao.preparar), e o service worker guarda esse pedido; buscadas
# daqui, depois de um deploy, viriam da versão nova ao lado do main.dart.js
# antigo. O CanvasKit tem duas variantes e
# quem sabe qual vale é a página: ela manda a lista (web/index.html) numa
# mensagem 'guardar'.
AQUECER = """
// Ajuste do Dungeon Forge (tool/ajustar_service_worker.py).
// Uma navegação para uma seção (/ermos, /salvos/<id>), e não para um
// arquivo como /sitemap.xml ou uma imagem aberta numa aba.
function ehSecao(pedido) {
  return pedido.mode === 'navigate' &&
      !/\\.[a-z0-9]+$/i.test(new URL(pedido.url).pathname);
}

var filaDeAquecer = Promise.resolve();
function aquecer(extras) {
  var fora = ['/', 'og-image.jpg', 'assets/NOTICES', 'sitemap.xml',
      'robots.txt', 'version.json'];
  var arquivos = Object.keys(RESOURCES).filter((k) =>
      !k.startsWith('canvaskit/') && !k.startsWith('capturas/') &&
      !k.endsWith('.part.js') && !fora.includes(k));
  for (var e of (extras || [])) {
    if (RESOURCES[e] && !arquivos.includes(e)) arquivos.push(e);
  }
  // Uma rodada por vez; cada uma só busca o que ainda falta. 'no-cache'
  // confere com o servidor: um 304 reaproveita o que o navegador já baixou,
  // e um deploy novo não deixa cópia velha.
  filaDeAquecer = filaDeAquecer.then(() => caches.open(CACHE_NAME)).then(
    (cache) => Promise.all(arquivos.map((a) => cache.match(a).then((tem) =>
      tem || fetch(new Request(a, {'cache': 'no-cache'})).then((r) => {
        if (r.ok) return cache.put(a, r);
        console.warn('Sem guardar para usar sem rede: ' + a + ' (' + r.status + ')');
      })).catch((erro) =>
        console.warn('Sem guardar para usar sem rede: ' + a, erro))))
  ).catch(() => null);
  return filaDeAquecer;
}

self.addEventListener('message', (event) => {
  if (event.data && Array.isArray(event.data.guardar)) {
    event.waitUntil(aquecer(event.data.guardar));
  }
});
"""

TROCAS.append(("self.clients.claim();", "self.clients.claim();\n        aquecer();", 2))
# E a cada abertura do app, presa à navegação para o service worker não
# parar no meio; se a primeira rodada caiu, esta completa o que faltou.
TROCAS.append(
    (
        """  if (key == '/') {
    return onlineFirst(event);""",
        """  if (key == '/') {
    event.waitUntil(aquecer());
    return onlineFirst(event);""",
    )
)
# Navegações entram no cache só com resposta boa e em HTML, e sob '/': um 503
# passageiro não vira a página guardada da seção, e /ermos?fbclid=... não
# guarda mais uma cópia do index.html.
TROCAS.append(
    (
        """      return caches.open(CACHE_NAME).then((cache) => {
        cache.put(event.request, response.clone());
        return response;
      });""",
        """      return caches.open(CACHE_NAME).then((cache) => {
        var tipo = response.headers.get('content-type') || '';
        if (response.ok && tipo.startsWith('text/html')) {
          cache.put('/', response.clone());
        }
        return response;
      });""",
    )
)

texto = open(ARQUIVO, encoding="utf-8").read()
if "ehSecao(event.request)" in texto:
    print("service worker já ajustado")
    sys.exit(0)
for antes, depois, *esperado in TROCAS:
    esperado = esperado[0] if esperado else 1
    vezes = texto.count(antes)
    if vezes != esperado:
        sys.exit(
            f"trecho visto {vezes} vez(es), esperado {esperado}, em {ARQUIVO}: "
            f"{antes[:50]!r}"
        )
    texto = texto.replace(antes, depois)
open(ARQUIVO, "w", encoding="utf-8").write(texto + AQUECER)
print("service worker ajustado")
