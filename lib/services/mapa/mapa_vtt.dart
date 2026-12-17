import 'dart:convert';
import 'dart:math' as math;


import '../../models/documento.dart';
import '../exportacao.dart';
import 'mapa_masmorra.dart';

/// Um quadrado do mapa na mesa: 1,5 m, como o Mestre usa à mesa.
const metrosPorQuadrado = 1.5;

/// Raio de luz de uma tocha (LB1 p.70).
const raioDaTochaEmMetros = 9.0;

/// Raio da tocha em quadrados do mapa.
double get raioDaTochaEmQuadrados => raioDaTochaEmMetros / metrosPorQuadrado;

/// Meio lado da caixa que tapa a visão em volta de uma coluna, em quadrados
/// (o mesmo raio do desenho da coluna).
const _meiaColuna = 0.17;

/// Iluminação da masmorra na mesa virtual: escura ou clara, e as salas com
/// uma luz acesa no meio.
class IluminacaoVtt {
  final bool escura;
  final Set<int> salasComLuz;
  const IluminacaoVtt({this.escura = false, this.salasComLuz = const {}});
}

/// Centro das salas com luz, em quadrados.
List<(double, double)> _pontosDeLuz(MapaMasmorra m, IluminacaoVtt luz) => [
  for (final s in m.salas)
    if (luz.salasComLuz.contains(s.numero)) (s.centroX, s.centroY),
];

/// Caixas em volta das colunas, em quadrados: x1, y1, x2, y2.
List<(double, double, double, double)> _caixasDasColunas(MapaMasmorra m) => [
  for (final s in m.salas)
    for (final (px, py) in s.colunas)
      (px - _meiaColuna, py - _meiaColuna, px + _meiaColuna, py + _meiaColuna),
];

/// Arquivo Universal VTT (.dd2vtt): imagem, paredes e portas num JSON só.
///
/// O Foundry abre com o módulo Universal Battlemap Importer; outras mesas
/// virtuais também leem o formato. Coordenadas em quadrados.
///
/// Porta secreta vai como parede: quando o grupo a encontrar, o Mestre
/// troca a parede por porta na mesa virtual. As colunas tapam a visão; na
/// masmorra escura, cada sala marcada ganha a luz de uma tocha.
Map<String, dynamic> mapaUniversalVtt(
  MapaMasmorra m, {
  required List<int> png,
  required int pixelsPorQuadrado,
  IluminacaoVtt iluminacao = const IluminacaoVtt(),
}) {
  Map<String, double> ponto(double x, double y) => {'x': x, 'y': y};
  return {
    'format': 0.3,
    'resolution': {
      'map_origin': ponto(0, 0),
      'map_size': ponto(m.largura.toDouble(), m.altura.toDouble()),
      'pixels_per_grid': pixelsPorQuadrado,
    },
    'line_of_sight': [
      for (final w in m.paredes) [ponto(w.x1, w.y1), ponto(w.x2, w.y2)],
    ],
    'objects_line_of_sight': [
      for (final (x1, y1, x2, y2) in _caixasDasColunas(m))
        [ponto(x1, y1), ponto(x2, y1), ponto(x2, y2), ponto(x1, y2), ponto(x1, y1)],
    ],
    'portals': [
      for (final p in m.portas.where((p) => p.tipo == TipoPorta.porta))
        {
          'position': p.vertical
              ? ponto(p.x.toDouble(), p.y + 0.5)
              : ponto(p.x + 0.5, p.y.toDouble()),
          'bounds': p.vertical
              ? [ponto(p.x.toDouble(), p.y.toDouble()), ponto(p.x.toDouble(), p.y + 1.0)]
              : [ponto(p.x.toDouble(), p.y.toDouble()), ponto(p.x + 1.0, p.y.toDouble())],
          'rotation': p.vertical ? math.pi / 2 : 0.0,
          'closed': true,
          'freestanding': false,
        },
    ],
    'environment': iluminacao.escura
        ? {'baked_lighting': false, 'ambient_light': 'ff000000'}
        : {'baked_lighting': true, 'ambient_light': 'ffffffff'},
    'lights': [
      if (iluminacao.escura)
        for (final (x, y) in _pontosDeLuz(m, iluminacao))
          {
            'position': ponto(x, y),
            'range': raioDaTochaEmQuadrados,
            'intensity': 1.0,
            'color': 'ffffb46b',
            'shadows': true,
          },
    ],
    'image': base64Encode(png),
  };
}

String mapaUniversalVttTexto(
  MapaMasmorra m, {
  required List<int> png,
  required int pixelsPorQuadrado,
  IluminacaoVtt iluminacao = const IluminacaoVtt(),
}) => jsonEncode(
  mapaUniversalVtt(m, png: png, pixelsPorQuadrado: pixelsPorQuadrado, iluminacao: iluminacao),
);

/// Paredes sem as arestas das portas secretas, que no Foundry viram porta
/// secreta (só o Mestre vê) em vez de parede.
List<Parede> paredesSemSecretas(MapaMasmorra m) {
  final secretas = {
    for (final p in m.portas.where((p) => p.tipo == TipoPorta.secreta))
      (p.x, p.y, p.vertical),
  };
  if (secretas.isEmpty) return m.paredes;
  final saida = <Parede>[];
  for (final w in m.paredes) {
    final vertical = w.x1 == w.x2;
    final fixo = (vertical ? w.x1 : w.y1).round();
    final ini = (vertical ? w.y1 : w.x1).round();
    final fim = (vertical ? w.y2 : w.x2).round();
    int? comeco;
    void fechar(int ate) {
      if (comeco == null) return;
      final a = comeco!.toDouble(), b = ate.toDouble(), k = fixo.toDouble();
      saida.add(vertical ? Parede(k, a, k, b) : Parede(a, k, b, k));
      comeco = null;
    }

    for (var i = ini; i < fim; i++) {
      final ehSecreta = vertical
          ? secretas.contains((fixo, i, true))
          : secretas.contains((i, fixo, false));
      if (ehSecreta) {
        fechar(i);
      } else {
        comeco ??= i;
      }
    }
    fechar(fim);
  }
  return saida;
}

/// Cena do Foundry VTT (v12 e v13): paredes, portas comuns e secretas,
/// colunas, grade de 1,5 m e, na masmorra escura, as luzes das salas
/// marcadas. A imagem não vai dentro: [imagem] é o caminho dela nos dados
/// do Foundry.
Map<String, dynamic> cenaFoundry(
  MapaMasmorra m, {
  required String nome,
  required String imagem,
  required int pixelsPorQuadrado,
  IluminacaoVtt iluminacao = const IluminacaoVtt(),
}) {
  final q = pixelsPorQuadrado.toDouble();
  // Sentidos de parede do Foundry: 20 é o normal (bloqueia).
  Map<String, dynamic> parede(double x1, double y1, double x2, double y2, {int porta = 0}) => {
    'c': [x1 * q, y1 * q, x2 * q, y2 * q],
    'move': 20,
    'sight': 20,
    'light': 20,
    'sound': 20,
    'door': porta,
    'ds': 0,
  };
  return {
    'name': nome,
    'width': m.largura * pixelsPorQuadrado,
    'height': m.altura * pixelsPorQuadrado,
    'padding': 0,
    'background': {'src': imagem},
    'grid': {'type': 1, 'size': pixelsPorQuadrado, 'distance': metrosPorQuadrado, 'units': 'm'},
    'tokenVision': true,
    'fog': {'exploration': true},
    // Escura só para os jogadores: sem luz global, o token só vê o que uma
    // luz ilumina ou o alcance da própria visão. A escuridão fica em 0
    // porque ela também escurece a tela do Mestre.
    'environment': {
      'darknessLevel': 0,
      'globalLight': {'enabled': !iluminacao.escura},
    },
    'walls': [
      for (final w in paredesSemSecretas(m)) parede(w.x1, w.y1, w.x2, w.y2),
      for (final p in m.portas.where((p) => p.tipo != TipoPorta.aberta))
        parede(
          p.x.toDouble(),
          p.y.toDouble(),
          p.vertical ? p.x.toDouble() : p.x + 1.0,
          p.vertical ? p.y + 1.0 : p.y.toDouble(),
          porta: p.tipo == TipoPorta.secreta ? 2 : 1,
        ),
      for (final (x1, y1, x2, y2) in _caixasDasColunas(m)) ...[
        parede(x1, y1, x2, y1),
        parede(x2, y1, x2, y2),
        parede(x2, y2, x1, y2),
        parede(x1, y2, x1, y1),
      ],
    ],
    'lights': [
      if (iluminacao.escura)
        for (final (x, y) in _pontosDeLuz(m, iluminacao))
          {
            'x': x * q,
            'y': y * q,
            'config': {
              // O LB1 dá um raio só para a tocha: luz plena até 9 m.
              'bright': raioDaTochaEmMetros,
              'dim': raioDaTochaEmMetros,
              'color': '#ffb46b',
              'alpha': 0.4,
              'animation': {'type': 'torch', 'speed': 5, 'intensity': 5},
            },
          },
    ],
  };
}

/// Texto de cada sala, pelo número dela no mapa. Lê as salas da masmorra
/// (blocos "Sala 3: ..."), as do covil (parágrafos "Nível 1, Sala 3: ...",
/// só as do [nivel]) e as câmaras da caverna ("Câmara 3: ...").
Map<int, Bloco> salasDoDocumento(List<Bloco> blocos, {int nivel = 1}) {
  final saida = <int, Bloco>{};
  final cabeca = RegExp(r'^(?:Sala|Câmara) (\d+)\b');
  final linha = RegExp(r'^((?:Sala|Câmara) (\d+)):\s*(.*)$', dotAll: true);
  for (final b in blocos) {
    final m = cabeca.firstMatch(b.titulo);
    if (m != null) {
      saida[int.parse(m.group(1)!)] = b;
      continue;
    }
    if (b.titulo != 'Salas' && b.titulo != 'Câmaras') continue;
    final doNivel = 'Nível $nivel, ';
    for (var p in b.paragrafos) {
      if (p.startsWith('Nível ')) {
        if (!p.startsWith(doNivel)) continue;
        p = p.substring(doNivel.length);
      }
      final l = linha.firstMatch(p);
      if (l == null) continue;
      final resto = l.group(3)!;
      saida[int.parse(l.group(2)!)] = Bloco(
        l.group(1)!,
        paragrafos: [
          if (resto.isNotEmpty) resto[0].toUpperCase() + resto.substring(1),
        ],
      );
    }
  }
  return saida;
}

String _html(String t) => t
    .replaceAll('&', '&amp;')
    .replaceAll('<', '&lt;')
    .replaceAll('>', '&gt;')
    .replaceAll('"', '&quot;')
    .replaceAll('\n', '<br>');

/// Página do diário do Foundry com o texto de uma sala.
String blocoEmHtml(Bloco b) => [
  for (final c in b.campos)
    if (c.valor.trim().isNotEmpty)
      '<p><strong>${_html(c.rotulo)}:</strong> ${_html(c.valor)}</p>',
  for (final p in b.paragrafos) '<p>${_html(p)}</p>',
].join('\n');

/// Pasta dos dados do Foundry onde vai a imagem do mapa.
const pastaNoFoundry = 'dungeon-forge';

/// Marca do arquivo que a [macroImportarFoundry] lê.
const formatoFoundry = 'dungeon-forge-foundry';

/// Arquivo único para o Foundry (v12 a v14): a imagem para os jogadores,
/// a cena (paredes, portas comuns e secretas, colunas, grade de 1,5 m e
/// luzes) e o texto das [salas], que vira um diário com uma página por
/// sala e um alfinete em cada uma, como no One Page Dungeon.
///
/// Quem importa é a [macroImportarFoundry]. O texto não cabe no .dd2vtt,
/// e "Importar dados" daria outro id ao diário, deixando os alfinetes sem
/// a página deles.
Map<String, dynamic> mapaFoundry(
  MapaMasmorra m, {
  required String titulo,
  required List<int> png,
  required int pixelsPorQuadrado,
  IluminacaoVtt iluminacao = const IluminacaoVtt(),
  Map<int, Bloco> salas = const {},
}) {
  final q = pixelsPorQuadrado;
  return {
    'formato': formatoFoundry,
    'versao': 1,
    'pasta': pastaNoFoundry,
    // A semente no nome: duas masmorras de mesmo título não trocam de imagem.
    'imagem': {
      'nome': Exportacao.nomeArquivo('$titulo ${m.semente}', 'png'),
      'png': base64Encode(png),
    },
    'cena': cenaFoundry(
      m,
      nome: titulo,
      imagem: '',
      pixelsPorQuadrado: q,
      iluminacao: iluminacao,
    ),
    'diario': titulo,
    'icone': math.max(32, (q * 0.6).round()),
    'salas': [
      for (final s in m.salas)
        if (salas[s.numero] case final b?)
          {
            'nome': b.titulo,
            'html': blocoEmHtml(b),
            'x': (s.centroX * q).round(),
            'y': (s.centroY * q).round(),
          },
    ],
  };
}

String mapaFoundryTexto(
  MapaMasmorra m, {
  required String titulo,
  required List<int> png,
  required int pixelsPorQuadrado,
  IluminacaoVtt iluminacao = const IluminacaoVtt(),
  Map<int, Bloco> salas = const {},
}) => jsonEncode(
  mapaFoundry(
    m,
    titulo: titulo,
    png: png,
    pixelsPorQuadrado: pixelsPorQuadrado,
    iluminacao: iluminacao,
    salas: salas,
  ),
);

/// Macro do Foundry (v12 a v14) que importa o arquivo de [mapaFoundry]:
/// o Mestre a cria uma vez e, a cada mapa, executa e escolhe o arquivo.
const macroImportarFoundry = r'''
// Dungeon Forge: importa um mapa baixado em "Baixar para o Foundry".
// Crie esta macro uma vez, do tipo Script. Para cada mapa, execute-a e
// escolha o arquivo .json: ela envia a imagem, cria a cena com paredes,
// portas e luzes, e um diário com uma página por sala, ligada a um
// alfinete na sala. O diário e os alfinetes ficam só para o Mestre.
const FP = foundry.applications?.apps?.FilePicker?.implementation ?? FilePicker;
const arquivo = await new Promise((ok) => {
  const input = document.createElement("input");
  input.type = "file";
  input.accept = ".json,application/json";
  input.addEventListener("change", () => ok(input.files[0] ?? null));
  input.addEventListener("cancel", () => ok(null));
  input.click();
});
if (arquivo) {
  try {
    const dados = JSON.parse(await arquivo.text());
    if (dados.formato !== "dungeon-forge-foundry") {
      throw new Error("este arquivo não é um mapa do Dungeon Forge para o Foundry.");
    }
    ui.notifications.info("Dungeon Forge: importando o mapa...");
    const bytes = Uint8Array.from(atob(dados.imagem.png), (c) => c.charCodeAt(0));
    const imagem = new File([bytes], dados.imagem.nome, { type: "image/png" });
    await FP.createDirectory("data", dados.pasta).catch(() => {});
    const envio = await FP.upload("data", dados.pasta, imagem, {}, { notify: false });
    if (!envio?.path) throw new Error("não deu para enviar a imagem do mapa.");
    // Até o v13 a imagem fica na cena; no v14, no nível dela (o primeiro é
    // o inicial).
    const cena = { ...dados.cena };
    delete cena.background;
    if ((game.release?.generation ?? 0) >= 14) {
      cena.levels = [{ name: dados.cena.name, background: { src: envio.path } }];
    } else {
      cena.background = { ...dados.cena.background, src: envio.path };
    }
    // Cada quadrado vale a medida do mundo (2 m no Dragonbane, 5 ft no
    // D&D...). As luzes vêm em metros: num mundo em pés, viram pés.
    const mundo = game.system?.grid ?? {};
    if (mundo.distance) {
      const unidade = mundo.units || cena.grid.units;
      const fator = /^(ft|feet|p[ée]s?)\.?$/i.test(unidade) ? 3.28084 : 1;
      cena.grid = { ...cena.grid, distance: mundo.distance, units: unidade };
      cena.lights = (cena.lights ?? []).map((l) => ({
        ...l,
        config: {
          ...l.config,
          bright: Math.round(l.config.bright * fator * 10) / 10,
          dim: Math.round(l.config.dim * fator * 10) / 10,
        },
      }));
    }
    if (dados.salas.length) {
      const diario = await JournalEntry.create({
        name: dados.diario,
        pages: dados.salas.map((s, i) => ({
          name: s.nome,
          type: "text",
          sort: (i + 1) * 1000,
          text: { content: s.html, format: 1 },
        })),
      });
      const paginas = diario.pages.contents.sort((a, b) => a.sort - b.sort);
      cena.notes = dados.salas.map((s, i) => ({
        entryId: diario.id,
        pageId: paginas[i].id,
        x: s.x,
        y: s.y,
        text: s.nome,
        iconSize: dados.icone,
      }));
    }
    const nova = await Scene.create(cena);
    try {
      const miniatura = await nova.createThumbnail();
      await nova.update({ thumb: miniatura.thumb });
    } catch (e) {}
    await nova.view();
    ui.notifications.info(`Dungeon Forge: cena "${nova.name}" criada com ${dados.salas.length} salas no diário.`);
  } catch (erro) {
    console.error(erro);
    ui.notifications.error(`Dungeon Forge: ${erro.message}`);
  }
}
''';
