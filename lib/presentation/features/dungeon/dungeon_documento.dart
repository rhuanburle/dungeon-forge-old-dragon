import '../../../constants/image_path.dart';
import '../../../data/monstros_lb3.dart';
import '../../../models/documento.dart';
import '../../../models/dto/dungeon_generation_dto.dart';
import '../../../models/dungeon.dart';
import '../../../models/room.dart';
import '../../shared/widgets/edicao.dart';

/// Masmorra em forma de documento, para salvar e exportar, já com o que
/// o Mestre reescreveu.
/// [salaPrincipal] é a sala que o mapa destacou (LB1 p.144).
Documento dungeonParaDocumento(
  Dungeon d, [
  EdicoesMasmorra? edicoes,
  int? salaPrincipal,
]) {
  final e = edicoes ?? EdicoesMasmorra();
  final ficha = e.ficha(d);
  String valor(String rotulo) =>
      ficha.where((c) => c.rotulo == rotulo).map((c) => c.valor).join();
  return Documento(
    titulo: e.tituloFicha(d),
    subtitulo: [
      valor('Objetivo'),
      valor('Localização'),
    ].where((s) => s.trim().isNotEmpty).join(', '),
    blocos: [
      Bloco(
        'A masmorra',
        campos: [
          for (final c in ficha) Campo(c.rotulo, c.textoCompleto),
          if (salaPrincipal != null)
            Campo('Sala principal', 'Sala $salaPrincipal'),
        ],
      ),
      for (final s in d.rooms)
        salaParaBloco(
          s,
          e,
          s.index == salaPrincipal ? e.liderDaFicha(d) : null,
        ),
    ],
  );
}

/// Com [lider], a sala é a principal e leva o Líder (LB1 p.144).
Bloco salaParaBloco(Room s, [EdicoesMasmorra? edicoes, String? lider]) {
  final e = edicoes ?? EdicoesMasmorra();
  return Bloco(
    lider == null
        ? 'Sala ${s.index}: ${e.tipoSala(s)}'
        : 'Sala ${s.index}, sala principal: ${e.tipoSala(s)}',
    campos: [
      for (final c in e.sala(s)) Campo(c.rotulo, c.textoCompleto),
      if (lider != null && lider.isNotEmpty) Campo('Líder', lider),
    ],
  );
}

/// O que o Mestre reescreveu na masmorra, por cima do que saiu nas
/// tabelas. Texto vazio apaga a linha.
class EdicoesMasmorra {
  final Map<String, String> _textos = {};

  /// Nomes que o Mestre trocou em Ocupantes e Líder ("Orcs" → "Gnolls").
  /// As salas, o rumor e a linha "Ficha" seguem a troca.
  Map<String, String> _trocas = const {};

  static const _titulo = 'título';

  /// Linhas que dá para preencher mesmo quando a tabela não trouxe nada.
  static const extrasDaSala = ['Monstros', 'Item', 'Tesouro', rotuloAnotacoes];

  /// Ordem das linhas da sala, para as extras entrarem no lugar certo.
  static const _ordemSala = [
    'Ar',
    'Cheiro',
    'Som',
    'Detalhe',
    'Sala especial',
    'Detalhe especial',
    'Item',
    'Item especial',
    'Monstros',
    'Armadilha',
    'Tesouro',
    'Tesouro especial',
    'Item mágico',
    rotuloAnotacoes,
  ];

  /// Põe [extra] antes da primeira linha que vem depois dele na ficha.
  static void _inserir<T>(List<T> lista, T extra, String Function(T) rotulo) {
    final pos = _ordemSala.indexOf(rotulo(extra));
    final i = lista.indexWhere((c) => _ordemSala.indexOf(rotulo(c)) > pos);
    if (pos < 0 || i < 0) {
      lista.add(extra);
    } else {
      lista.insert(i, extra);
    }
  }

  static const extrasDaFicha = [rotuloAnotacoes];

  static String _chaveFicha(String rotulo) => 'm|$rotulo';
  static String _chaveSala(int n, String rotulo) => 's$n|$rotulo';

  Map<String, dynamic> toJson() => {'textos': _textos, 'trocas': _trocas};

  /// Volta às edições guardadas em [j], no lugar das atuais.
  void restaurar(Map<String, dynamic> j) {
    _textos
      ..clear()
      ..addAll(Map<String, String>.from(j['textos'] as Map));
    _trocas = Map<String, String>.from(j['trocas'] as Map);
  }

  /// Linha Líder da ficha, com as trocas e reescritas do Mestre.
  String liderDaFicha(Dungeon d) => ficha(
    d,
  ).where((c) => c.rotulo == 'Líder').map((c) => c.textoCompleto).join();

  bool get vazia => _textos.isEmpty;
  bool salaEditada(int n) => _textos.keys.any((k) => k.startsWith('s$n|'));
  bool get fichaEditada => _textos.keys.any((k) => k.startsWith('m|'));

  void limpar() {
    _textos.clear();
    _trocas = const {};
  }

  void limparSala(int n) => _textos.removeWhere((k, _) => k.startsWith('s$n|'));

  void limparFicha() {
    _textos.removeWhere((k, _) => k.startsWith('m|'));
    _trocas = const {};
  }

  /// Salas que têm porta secreta, depois do que o Mestre reescreveu: o
  /// mapa desenha a porta onde a linha Armadilha começa por ela ("não há
  /// porta secreta" não conta).
  List<int> salasComPortaSecreta(List<Room> salas) => [
    for (final s in salas)
      if (sala(s).any(
        (c) =>
            c.rotulo == 'Armadilha' &&
            c.valor.trim().toLowerCase().startsWith('porta secreta'),
      ))
        s.index,
  ];

  String tituloFicha(Dungeon d) => _textos[_chaveFicha(_titulo)] ?? d.type;
  String tipoSala(Room s) => _textos[_chaveSala(s.index, _titulo)] ?? s.type;

  List<CampoSala> ficha(Dungeon d) =>
      _aplicar(camposDaMasmorra(d, _trocas), _chaveFicha, extrasDaFicha);

  List<CampoSala> sala(Room s) => _aplicar(
    camposDaSala(s, _trocas),
    (r) => _chaveSala(s.index, r),
    extrasDaSala,
  );

  /// Campos para o formulário: o que está na ficha agora e as linhas
  /// extras ainda vazias. "Salas" fica de fora porque o mapa depende dela.
  List<CampoEditavel> editaveisFicha(Dungeon d) =>
      _editaveis(camposDaMasmorra(d, _trocas), ficha(d), extrasDaFicha);

  List<CampoEditavel> editaveisSala(Room s) =>
      _editaveis(camposDaSala(s, _trocas), sala(s), extrasDaSala);

  void gravarFicha(
    Dungeon d,
    String? titulo,
    List<CampoEditavel> campos,
    List<String> valores,
  ) {
    _gravar(
      _chaveFicha,
      d.type,
      titulo,
      {for (final c in camposDaMasmorra(d, _trocas)) c.rotulo: c.textoCompleto},
      {for (var i = 0; i < campos.length; i++) campos[i].rotulo: valores[i]},
    );
    _trocas = _trocasDeNome(d);
  }

  /// Compara Ocupantes e Líder reescritos com os nomes sorteados, na mesma
  /// ordem: "Orcs, 1d6 × 10: 40 e Kobolds" virou "Gnolls, 30 e Kobolds"
  /// dá Orcs → Gnolls. Se o Mestre mudou o formato (mais ou menos nomes),
  /// não dá para saber quem virou quem, e nada é trocado.
  Map<String, String> _trocasDeNome(Dungeon d) {
    final trocas = <String, String>{};
    void comparar(List<String> sorteados, String? editado) {
      final nomes = sorteados.where((n) => n.trim().isNotEmpty).toList();
      if (editado == null || nomes.isEmpty) return;
      final partes = nomes.length == 1 ? [editado] : editado.split(' e ');
      if (partes.length != nomes.length) return;
      for (var i = 0; i < nomes.length; i++) {
        final novo = nomeSemQuantidade(partes[i]);
        if (novo.isNotEmpty && novo != nomes[i]) trocas[nomes[i]] = novo;
      }
    }

    comparar([d.occupant1, d.occupant2], _textos[_chaveFicha('Ocupantes')]);
    comparar([d.leader], _textos[_chaveFicha('Líder')]);
    return trocas;
  }

  void gravarSala(
    Room s,
    String? titulo,
    List<CampoEditavel> campos,
    List<String> valores,
  ) => _gravar(
    (r) => _chaveSala(s.index, r),
    s.type,
    titulo,
    {for (final c in camposDaSala(s, _trocas)) c.rotulo: c.textoCompleto},
    {for (var i = 0; i < campos.length; i++) campos[i].rotulo: valores[i]},
  );

  void _gravar(
    String Function(String) chave,
    String tituloOriginal,
    String? titulo,
    Map<String, String> originais,
    Map<String, String> valores,
  ) {
    if (titulo != null) {
      if (titulo.isEmpty || titulo == tituloOriginal) {
        _textos.remove(chave(_titulo));
      } else {
        _textos[chave(_titulo)] = titulo;
      }
    }
    for (final e in valores.entries) {
      final original = originais[e.key] ?? '';
      if (e.value == original.trim()) {
        _textos.remove(chave(e.key));
      } else {
        _textos[chave(e.key)] = e.value;
      }
    }
  }

  List<CampoSala> _aplicar(
    List<CampoSala> campos,
    String Function(String) chave,
    List<String> extras,
  ) {
    final saida = <CampoSala>[];
    for (final c in campos) {
      final novo = _textos[chave(c.rotulo)];
      if (novo == null) {
        saida.add(c);
      } else if (novo.isNotEmpty) {
        saida.add(CampoSala(c.rotulo, novo));
      }
    }
    for (final r in extras) {
      if (campos.any((c) => c.rotulo == r)) continue;
      final novo = _textos[chave(r)];
      if (novo != null && novo.isNotEmpty) {
        _inserir(saida, CampoSala(r, novo), (c) => c.rotulo);
      }
    }
    return saida;
  }

  List<CampoEditavel> _editaveis(
    List<CampoSala> originais,
    List<CampoSala> atuais,
    List<String> extras,
  ) {
    String atual(String r) =>
        atuais.where((c) => c.rotulo == r).map((c) => c.textoCompleto).join();
    final lista = [
      for (final c in originais)
        if (c.rotulo != 'Salas') CampoEditavel(c.rotulo, atual(c.rotulo)),
    ];
    for (final r in extras) {
      if (originais.any((c) => c.rotulo == r)) continue;
      _inserir(lista, CampoEditavel(r, atual(r)), (c) => c.rotulo);
    }
    return lista;
  }
}

/// Uma linha da ficha. [nota] resume a regra da linha (armadilhas);
/// [destaque] é o começo da nota, com o nome da armadilha.
class CampoSala {
  final String rotulo;
  final String valor;
  final String? nota;
  final String? destaque;

  const CampoSala(this.rotulo, this.valor, {this.nota, this.destaque});

  /// Valor e nota juntos, para o documento exportado.
  String get textoCompleto => nota ?? valor;
}

/// O nome de um rótulo como [Dungeon.withQuantity] escreve: "Orcs, 1d6 ×
/// 10: 40" dá "Orcs", "Lobo (solitário)" dá "Lobo" e "Hidra (5 cabeças,
/// solitária)" dá "Hidra (5 cabeças)". Aceita também "Gnolls, 12", como o
/// Mestre costuma escrever.
String nomeSemQuantidade(String rotulo) {
  final t = rotulo.trim();
  final dentro = RegExp(r'^(.*\(.*?), (?:\d+|solitári[oa])\)$').firstMatch(t);
  if (dentro != null) return '${dentro[1]})';
  return t
      .replaceFirst(
        RegExp(r'(?:, [^,]*: \d+|, \d+| \((?:\d+|solitári[oa]|grupo[^)]*)\))$'),
        '',
      )
      .trim();
}

/// O rumor com os nomes trocados pelo Mestre. O sujeito é montado como na
/// geração ("Um dos Orcs" vira "Um dos Gnolls"), e as palavras que
/// concordam com ele mudam junto quando muda o gênero. O rumor tem um
/// sujeito só, então a primeira troca encerra (e uma inversão, Orcs ↔
/// Kobolds, não se desfaz).
String rumorComTrocas(String rumor, Map<String, String> trocas) {
  var r = rumor;
  for (final e in trocas.entries) {
    final (velho, femininoVelho) = DungeonGenerationDto.alguem(e.key);
    final (novo, femininoNovo) = DungeonGenerationDto.alguem(e.value);
    var achou = false;
    for (final (a, b) in [
      (velho, novo),
      (_minuscula(velho), _minuscula(novo)),
    ]) {
      if (r.contains(a)) {
        r = r.replaceFirst(a, b);
        achou = true;
        break;
      }
    }
    if (!achou) continue;
    if (femininoVelho == femininoNovo) break;
    for (final (m, f) in const [
      ('O líder', 'A líder'),
      ('decapitado', 'decapitada'),
      ('visto', 'vista'),
      ('capturado', 'capturada'),
      ('morto por', 'morta por'),
    ]) {
      r = femininoNovo ? r.replaceFirst(m, f) : r.replaceFirst(f, m);
    }
    break;
  }
  return r;
}

/// Linhas da ficha da masmorra, na ordem da tela e do documento. Com
/// [trocas], o rumor e a linha "Ficha" seguem os nomes que o Mestre deu.
List<CampoSala> camposDaMasmorra(
  Dungeon d, [
  Map<String, String> trocas = const {},
]) {
  String nome(String n) => trocas[n] ?? n;
  final construtores = d.builderOrInhabitant.trim();
  return _semVazios([
    CampoSala('Porte', d.size),
    CampoSala('Construída ou habitada por', construtores),
    // Coluna 3 da Tabela 9.1 ("QUE ESTÃO"): fala dos construtores.
    CampoSala('Os construtores estão', _minuscula(d.status)),
    CampoSala('Objetivo', d.objective),
    CampoSala('Localização', d.location),
    CampoSala('Entrada', d.entry),
    CampoSala('Salas', d.roomsCount > 0 ? '${d.roomsCount}' : ''),
    CampoSala(
      'Ocupantes',
      [
        d.occupant1Label,
        d.occupant2Label,
      ].where((o) => o.trim().isNotEmpty).join(' e '),
    ),
    CampoSala('Líder', d.leaderLabel),
    // Onde estão as fichas dos ocupantes e do líder no Livro III.
    CampoSala(
      'Ficha',
      fichaLb3([nome(d.occupant1), nome(d.occupant2), nome(d.leader)]) ?? '',
    ),
    CampoSala(
      'XP',
      xpLb3([nome(d.occupant1), nome(d.occupant2), nome(d.leader)]) ?? '',
    ),
    CampoSala('Rumor', rumorComTrocas(d.rumor1, trocas)),
  ]);
}

/// Linhas da ficha de uma sala, sem repetir o que o título já diz.
///
/// A mesma lista serve para a tela e para o documento exportado. [trocas]
/// põe nos Monstros os nomes que o Mestre deu aos ocupantes.
List<CampoSala> camposDaSala(Room s, [Map<String, String> trocas = const {}]) {
  final armadilha = s.trap.trim().isNotEmpty ? s.trap : s.specialTrap;
  final descricao = descricaoArmadilha(armadilha);
  final monstros = [
    trocas[s.monster1] ?? s.monster1,
    trocas[s.monster2] ?? s.monster2,
  ].where((m) => m.trim().isNotEmpty).join(' e ');

  // O tesouro da coluna 13 só repete o nome quando o valor vem nas
  // colunas 14 e 15 ("Tesouro Especial…", "Item Mágico").
  final tesouroSoRotulo =
      (s.treasure == 'Tesouro Especial' && s.specialTreasure.isNotEmpty) ||
      (s.treasure == 'Item Mágico' && s.magicItem.isNotEmpty);

  final detalhes = <String>[];
  final campos = <CampoSala>[
    CampoSala('Ar', s.air),
    CampoSala('Cheiro', s.smell),
    CampoSala('Som', s.sound),
  ];
  for (final (rotulo, valor) in [
    ('Detalhe', s.roomCommon),
    ('Sala especial', s.roomSpecial),
    ('Detalhe especial', s.roomSpecial2),
  ]) {
    final v = valor.trim();
    if (v.isEmpty || _repete(s.type, v) || detalhes.contains(v)) continue;
    detalhes.add(v);
    campos.add(CampoSala(rotulo, v));
  }
  campos.addAll([
    CampoSala('Item', s.item),
    CampoSala('Item especial', s.specialItem),
    CampoSala('Monstros', monstros),
    if (armadilha.trim().isNotEmpty)
      CampoSala(
        'Armadilha',
        armadilha,
        nota: descricao,
        destaque: descricao == null ? null : armadilha.trim(),
      ),
    if (!tesouroSoRotulo) CampoSala('Tesouro', s.treasure),
    CampoSala('Tesouro especial', s.specialTreasure),
    CampoSala('Item mágico', s.magicItem),
  ]);
  return _semVazios(campos);
}

List<CampoSala> _semVazios(List<CampoSala> campos) => [
  for (final c in campos)
    if (c.valor.trim().isNotEmpty) c,
];

/// O tipo da sala às vezes já traz o detalhe entre parênteses.
bool _repete(String tipo, String detalhe) =>
    detalhe.trim().isNotEmpty &&
    tipo.toLowerCase().contains('(${detalhe.trim().toLowerCase()})');

String _minuscula(String s) =>
    s.isEmpty ? s : s[0].toLowerCase() + s.substring(1);

/// Vinheta que combina com o tipo da sala.
String vinhetaDaSala(Room s) {
  final tipo = s.type.toLowerCase();
  if (tipo.contains('armadilha')) return Ilustracoes.salaArmadilha;
  if (tipo.contains('encontro') || tipo.contains('monstro')) {
    return Ilustracoes.salaCovil;
  }
  final tesouro = '${s.treasure} ${s.specialTreasure} ${s.magicItem}'
      .toLowerCase();
  if (tesouro.trim().isNotEmpty && !tesouro.contains('nenhum')) {
    return Ilustracoes.salaTesouro;
  }
  return Ilustracoes.salaVazia;
}

/// Resumo das armadilhas da Tabela 9.2 (LB1 p. 148), com as regras de
/// cada uma. O texto começa pelo nome, que a tela destaca.
String? descricaoArmadilha(String nome) =>
    nome.trim().isEmpty ? null : _armadilhas[nome.trim()];

const Map<String, String> _armadilhas = {
  'Alarme':
      'Alarme: cordões espalhados pela sala tocam sinetas escondidas. Tudo num raio de 50 m fica alerta e não pode ser surpreendido pelo grupo.',
  'Bloco que Cai':
      'Bloco que Cai: uma pedra despenca do teto. 1d10 de dano em quem estiver embaixo.',
  'Dardos Envenenados':
      'Dardos Envenenados: 1d6 dardos saem das paredes, 1d4 de dano cada. O veneno faz o que o Mestre decidir.',
  'Desmoronamento':
      'Desmoronamento: pedras soltas fecharam a passagem. Limpar leva 3d6+10 turnos; a outra saída é voltar e achar outro caminho.',
  'Fosso':
      'Fosso: o piso se abre sobre estacas, 2d6 de dano em quem cair. Com 1-2 em 1d6 não há estacas, e o buraco leva a um nível de baixo.',
  'Guilhotina Oculta':
      'Guilhotina Oculta: uma lâmina escondida desce rápido. 1d8 de dano.',
  'Poço de Água':
      'Poço de Água: jorra no meio da sala sem explicação. Pode ser água boa de beber, benta, profana ou envenenada.',
  'Porta Secreta':
      'Porta Secreta: há uma porta oculta na sala. Se ninguém a encontrar, trate a sala como vazia.',
  'Portal Dimensional':
      'Portal Dimensional: joga o grupo numa sala qualquer desta masmorra e bagunça o mapa que fizeram.',
  'Spray Ácido': 'Spray Ácido: 1d4 de dano ácido em todos até 6 m.',
  'Teto Retrátil':
      'Teto Retrátil: o teto começa a descer. Se um Ladrão não Desarmar Armadilhas, todos na sala morrem esmagados em até 1d8 turnos.',
};
