import '../../../constants/image_path.dart';
import '../../../data/monstros_lb3.dart';
import '../../../models/documento.dart';
import '../../../models/dungeon.dart';
import '../../../models/room.dart';

/// Masmorra em forma de documento, para salvar e exportar.
Documento dungeonParaDocumento(Dungeon d) => Documento(
  titulo: d.type,
  subtitulo: [
    d.objective,
    d.location,
  ].where((s) => s.trim().isNotEmpty).join(', '),
  blocos: [
    Bloco(
      'A masmorra',
      campos: [for (final c in camposDaMasmorra(d)) Campo(c.rotulo, c.valor)],
    ),
    for (final s in d.rooms) salaParaBloco(s),
  ],
);

Bloco salaParaBloco(Room s) => Bloco(
  'Sala ${s.index}: ${s.type}',
  campos: [for (final c in camposDaSala(s)) Campo(c.rotulo, c.textoCompleto)],
);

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
