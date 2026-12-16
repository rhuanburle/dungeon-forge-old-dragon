import '../../../constants/image_path.dart';
import '../../../data/monstros_lb3.dart';
import '../../../models/documento.dart';
import '../../../models/dungeon.dart';
import '../../../models/room.dart';
import '../../shared/widgets/edicao.dart';

/// Masmorra em forma de documento, para salvar e exportar, já com o que
/// o Mestre reescreveu.
Documento dungeonParaDocumento(Dungeon d, [EdicoesMasmorra? edicoes]) {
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
        campos: [for (final c in ficha) Campo(c.rotulo, c.textoCompleto)],
      ),
      for (final s in d.rooms) salaParaBloco(s, e),
    ],
  );
}

Bloco salaParaBloco(Room s, [EdicoesMasmorra? edicoes]) {
  final e = edicoes ?? EdicoesMasmorra();
  return Bloco(
    'Sala ${s.index}: ${e.tipoSala(s)}',
    campos: [for (final c in e.sala(s)) Campo(c.rotulo, c.textoCompleto)],
  );
}

/// O que o Mestre reescreveu na masmorra, por cima do que saiu nas
/// tabelas. Texto vazio apaga a linha.
class EdicoesMasmorra {
  final Map<String, String> _textos = {};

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

  bool get vazia => _textos.isEmpty;
  bool salaEditada(int n) => _textos.keys.any((k) => k.startsWith('s$n|'));
  bool get fichaEditada => _textos.keys.any((k) => k.startsWith('m|'));

  void limpar() => _textos.clear();
  void limparSala(int n) => _textos.removeWhere((k, _) => k.startsWith('s$n|'));
  void limparFicha() => _textos.removeWhere((k, _) => k.startsWith('m|'));

  String tituloFicha(Dungeon d) => _textos[_chaveFicha(_titulo)] ?? d.type;
  String tipoSala(Room s) => _textos[_chaveSala(s.index, _titulo)] ?? s.type;

  List<CampoSala> ficha(Dungeon d) =>
      _aplicar(camposDaMasmorra(d), _chaveFicha, extrasDaFicha);

  List<CampoSala> sala(Room s) =>
      _aplicar(camposDaSala(s), (r) => _chaveSala(s.index, r), extrasDaSala);

  /// Campos para o formulário: o que está na ficha agora e as linhas
  /// extras ainda vazias. "Salas" fica de fora porque o mapa depende dela.
  List<CampoEditavel> editaveisFicha(Dungeon d) =>
      _editaveis(camposDaMasmorra(d), ficha(d), extrasDaFicha);

  List<CampoEditavel> editaveisSala(Room s) =>
      _editaveis(camposDaSala(s), sala(s), extrasDaSala);

  void gravarFicha(
    Dungeon d,
    String? titulo,
    List<CampoEditavel> campos,
    List<String> valores,
  ) => _gravar(
    _chaveFicha,
    d.type,
    titulo,
    {for (final c in camposDaMasmorra(d)) c.rotulo: c.textoCompleto},
    {for (var i = 0; i < campos.length; i++) campos[i].rotulo: valores[i]},
  );

  void gravarSala(
    Room s,
    String? titulo,
    List<CampoEditavel> campos,
    List<String> valores,
  ) => _gravar(
    (r) => _chaveSala(s.index, r),
    s.type,
    titulo,
    {for (final c in camposDaSala(s)) c.rotulo: c.textoCompleto},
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

/// Uma linha da ficha. [nota] é o texto do livro que explica a linha
/// (armadilhas); [destaque] é o trecho do começo da nota que o livro põe em
/// negrito (o nome da armadilha).
class CampoSala {
  final String rotulo;
  final String valor;
  final String? nota;
  final String? destaque;

  const CampoSala(this.rotulo, this.valor, {this.nota, this.destaque});

  /// Valor e nota juntos, para o documento exportado.
  String get textoCompleto => nota ?? valor;
}

/// Linhas da ficha da masmorra, na ordem da tela e do documento.
List<CampoSala> camposDaMasmorra(Dungeon d) {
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
    CampoSala('Ficha', fichaLb3([d.occupant1, d.occupant2, d.leader]) ?? ''),
    CampoSala('Rumor', d.rumor1),
  ]);
}

/// Linhas da ficha de uma sala, sem repetir o que o título já diz.
///
/// A mesma lista serve para a tela e para o documento exportado.
List<CampoSala> camposDaSala(Room s) {
  final armadilha = s.trap.trim().isNotEmpty ? s.trap : s.specialTrap;
  final descricao = descricaoArmadilha(armadilha);
  final monstros = [
    s.monster1,
    s.monster2,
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

/// Texto das armadilhas da Tabela 9.2 como o livro imprime (LB1 p. 148):
/// começa pelo nome, que no livro vem em negrito.
String? descricaoArmadilha(String nome) =>
    nome.trim().isEmpty ? null : _armadilhas[nome.trim()];

const Map<String, String> _armadilhas = {
  'Alarme':
      'Alarme dispara sinetas escondidas e amarradas com cordões por toda a extensão da sala, alertando a todos num raio de 50 metros e impedindo que todos nesta área sejam surpreendidos pelos personagens.',
  'Bloco que Cai':
      'Bloco que Cai do teto da masmorra. Causa 1d10 de dano aos atingidos.',
  'Dardos Envenenados':
      'Dardos Envenenados: 1d6 dardos são expelidos por buracos nas paredes e causam 1d4 pontos de dano cada. Você determina o efeito do veneno.',
  'Desmoronamento':
      'Desmoronamento de pedras soltas causou a interrupção do caminho atual. Ou os jogadores decidem remover todas as pedras do caminho (levando 3d6+10 turnos) ou simplesmente dão meia volta e tentam outro caminho para explorar.',
  'Fosso':
      'Fosso é um buraco no chão que se abre revelando a armadilha, formada por estacas afiadas causando 2d6 de dano a todos que caírem dentro do fosso. Há 1-2 chances em 1d6 de não haver estacas, e sim uma passagem levando quem caiu a um nível inferior da masmorra.',
  'Guilhotina Oculta':
      'Guilhotina Oculta corta com uma rápida lâmina escondida. Causa 1d8 pontos de dano.',
  'Poço de Água':
      'Poço de Água suspeita no centro da sala, jorrando inexplicavelmente. Pode ser desde uma fonte inofensiva de água potável a até mesmo água profana, benta ou envenenada.',
  'Porta Secreta':
      'Porta Secreta escondida em algum ponto da sala. Só revele este resultado caso algum personagem descubra a existência da porta. Caso contrário, aja como se a sala estivesse vazia.',
  'Portal Dimensional':
      'Portal Dimensional pode levar os personagens para outras salas aleatórias da mesma masmorra, acabando de vez com os planos de mapear corretamente o ambiente.',
  'Spray Ácido':
      'Spray Ácido atinge todos até 6 m da armadilha. Causa 1d4 de dano ácido aos atingidos.',
  'Teto Retrátil':
      'Teto Retrátil faz o teto da sala descer até esmagar todos dentro da mesma. Um Desarmar Armadilhas precisa ser realizado por um Ladrão ou todos morrerão em até 1d8 turnos.',
};
