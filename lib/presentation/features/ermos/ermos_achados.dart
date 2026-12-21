import 'dart:math';

import '../../../constants/image_path.dart';
import '../../../data/monstros_lb3.dart';
import '../../../enums/exploration_enums.dart';
import '../../../models/documento.dart';
import '../../../models/exploration.dart';
import '../../../models/receita_mapa.dart';
import '../../../services/exploration_service.dart';

/// Vinheta de cada terreno do Hex.
String vinhetaDoHex(HexTerrain t) => Ilustracoes.terreno(switch (t) {
  HexTerrain.ocean => 'oceanos',
  HexTerrain.glacier => 'geleiras',
  HexTerrain.swamp => 'pantanos',
  HexTerrain.forest => 'florestas',
  HexTerrain.plain => 'planicies',
  HexTerrain.desert => 'desertos',
  HexTerrain.hill => 'colinas',
  HexTerrain.mountain => 'montanhas',
});

/// "na floresta", "no oceano".
String noTerreno(HexTerrain t) => switch (t) {
  HexTerrain.ocean => 'no oceano',
  HexTerrain.glacier => 'na geleira',
  HexTerrain.swamp => 'no pântano',
  HexTerrain.forest => 'na floresta',
  HexTerrain.plain => 'na planície',
  HexTerrain.desert => 'no deserto',
  HexTerrain.hill => 'na colina',
  HexTerrain.mountain => 'na montanha',
};

/// "1 sala", "3 salas".
String _qtd(int n, String singular, String plural) =>
    n == 1 ? singular : plural;

/// Uma rolagem mostrada como "1d6: 4".
class Rolagem {
  final String tabela;
  final int lados;
  final int valor;

  const Rolagem(this.tabela, this.lados, this.valor);

  String get texto => '1d$lados: $valor';

  Map<String, dynamic> toJson() => {
    'tabela': tabela,
    'lados': lados,
    'valor': valor,
  };

  factory Rolagem.fromJson(Map<String, dynamic> j) =>
      Rolagem(j['tabela'] as String, j['lados'] as int, j['valor'] as int);
}

/// O que o grupo encontrou, pronto para mostrar e exportar.
class Achado {
  final DiscoveryType tipo;
  final String titulo;
  final String resumo;
  final String imagem;
  final HexTerrain terreno;
  final List<(String, String)> marcadores;
  final List<Bloco> blocos;

  /// Rio ou estrada que o grupo pode seguir pela coluna Continuação.
  final RiversRoadsIslandsType? curso;

  /// Trechos seguidos depois do primeiro Hex.
  final List<String> trechos = [];

  /// O rio ou a estrada acabou (lago, ermo, ruína, aldeia).
  bool encerrado = false;

  /// Planta de cada nível de um covil que dá para explorar como masmorra
  /// (masmorra da 4.14 ou caverna da 4.16); vazia nos demais achados.
  final List<ReceitaMapa> plantas;

  /// Ocupação do covil (Tabela 4.13), para o dono voltar no relógio.
  final LairOccupation? ocupacao;

  Achado({
    required this.tipo,
    required this.titulo,
    required this.resumo,
    required this.imagem,
    required this.terreno,
    this.marcadores = const [],
    this.blocos = const [],
    this.curso,
    this.plantas = const [],
    this.ocupacao,
  });

  Map<String, dynamic> toJson() => {
    'tipo': tipo.name,
    'titulo': titulo,
    'resumo': resumo,
    'imagem': imagem,
    'terreno': terreno.name,
    'marcadores': [
      for (final (valor, legenda) in marcadores) [valor, legenda],
    ],
    'blocos': [for (final b in blocos) b.toJson()],
    'curso': curso?.name,
    'trechos': trechos,
    'encerrado': encerrado,
    if (plantas.isNotEmpty) 'plantas': [for (final p in plantas) p.toJson()],
    if (ocupacao != null) 'ocupacao': ocupacao!.name,
  };

  factory Achado.fromJson(Map<String, dynamic> j) {
    final a = Achado(
      tipo: DiscoveryType.values.byName(j['tipo'] as String),
      titulo: j['titulo'] as String,
      resumo: j['resumo'] as String,
      imagem: j['imagem'] as String,
      terreno: HexTerrain.values.byName(j['terreno'] as String),
      marcadores: [
        for (final m in j['marcadores'] as List)
          ((m as List)[0] as String, m[1] as String),
      ],
      blocos: [
        for (final b in j['blocos'] as List) Bloco.fromJson(_mapaJson(b)),
      ],
      curso: j['curso'] == null
          ? null
          : RiversRoadsIslandsType.values.byName(j['curso'] as String),
      plantas: [
        for (final p in j['plantas'] as List? ?? const [])
          ReceitaMapa.fromJson(_mapaJson(p)),
      ],
      ocupacao: j['ocupacao'] == null
          ? null
          : LairOccupation.values.byName(j['ocupacao'] as String),
    );
    a.trechos.addAll([for (final t in j['trechos'] as List) t as String]);
    a.encerrado = j['encerrado'] as bool;
    return a;
  }
}

/// "o rio" ou "a estrada".
String artigoDoCurso(Achado a) =>
    a.curso == RiversRoadsIslandsType.road ? 'a estrada' : 'o rio';

/// Um Hex explorado na sessão.
class HexExplorado {
  final int numero;
  final HexTerrain terreno;
  final bool selvagem;
  final Rolagem teste;
  final Rolagem? tipo;
  final Achado? achado;

  /// O que a viagem rolou para chegar aqui: Tabela 4.2, navegação, custo em
  /// pontos de jornada e o teste de encontro. Vazio quando o Mestre só
  /// explorou o Hex.
  final List<String> jornada;

  /// Vegetação e solo da Tabela 4.2A (p.48); nulo quando não foi rolado.
  final String? paisagem;

  const HexExplorado({
    required this.numero,
    required this.terreno,
    required this.selvagem,
    required this.teste,
    this.tipo,
    this.achado,
    this.jornada = const [],
    this.paisagem,
  });

  String get resumo => achado == null
      ? 'Nada encontrado'
      : '${achado!.tipo.description}: ${achado!.titulo}';

  Map<String, dynamic> toJson() => {
    'numero': numero,
    'terreno': terreno.name,
    'selvagem': selvagem,
    'teste': teste.toJson(),
    'tipo': tipo?.toJson(),
    'achado': achado?.toJson(),
    'jornada': jornada,
    'paisagem': paisagem,
  };

  factory HexExplorado.fromJson(Map<String, dynamic> j) => HexExplorado(
    numero: j['numero'] as int,
    terreno: HexTerrain.values.byName(j['terreno'] as String),
    selvagem: j['selvagem'] as bool,
    teste: Rolagem.fromJson(_mapaJson(j['teste'])),
    tipo: j['tipo'] == null ? null : Rolagem.fromJson(_mapaJson(j['tipo'])),
    achado: j['achado'] == null
        ? null
        : Achado.fromJson(_mapaJson(j['achado'])),
    jornada: [for (final t in j['jornada'] as List? ?? const []) t as String],
    paisagem: j['paisagem'] as String?,
  );
}

Map<String, dynamic> _mapaJson(dynamic o) =>
    Map<String, dynamic>.from(o as Map);

/// Lê as linhas "• Rótulo: valor" que o serviço escreve nos detalhes.
/// Linhas de tabela ("• Tabela 4.30: ...") ficam de fora.
List<Campo> camposDosDetalhes(String texto, {Set<String> ignorar = const {}}) {
  final lista = <Campo>[];
  for (final bruta in texto.split('\n')) {
    final linha = bruta.trim();
    if (!linha.startsWith('• ')) continue;
    final corpo = linha.substring(2);
    if (corpo.startsWith('Tabela')) continue;
    final i = corpo.indexOf(': ');
    if (i <= 0) continue;
    final rotulo = corpo.substring(0, i);
    if (ignorar.contains(rotulo)) continue;
    lista.add(Campo(rotulo, corpo.substring(i + 2).trim()));
  }
  return lista;
}

/// Linhas "• texto" sem rótulo, como as instruções de rios e estradas.
List<String> notasDosDetalhes(String texto) => [
  for (final bruta in texto.split('\n'))
    if (bruta.trim().startsWith('• ') && !bruta.contains(': '))
      bruta.trim().substring(2),
];

/// Tabelas citadas nos detalhes, por exemplo "Tabela 4.30: Castelos e Fortes".
List<String> tabelasDosDetalhes(String texto) => [
  for (final bruta in texto.split('\n'))
    if (bruta.trim().startsWith('• Tabela')) bruta.trim().substring(2),
];

/// Gera os achados do Guia de Campanha Ermos e os converte em fichas.
class GeradorDeAchados {
  final ExplorationService servico;

  GeradorDeAchados([ExplorationService? servico])
    : servico = servico ?? ExplorationService();

  /// Teste de Explorar: 1 em 1d6 sempre; o tipo usa 1d6 nos ermos e 1d8
  /// onde há civilização (tabela 4.3).
  HexExplorado explorar({
    required int numero,
    required HexTerrain terreno,
    required bool selvagem,
    required bool comRio,
    List<String> jornada = const [],
    String? paisagem,
  }) {
    final teste = Rolagem('Teste de Explorar', 6, servico.dados.rollDice(1, 6));
    if (teste.valor != 1) {
      return HexExplorado(
        numero: numero,
        terreno: terreno,
        selvagem: selvagem,
        teste: teste,
        jornada: jornada,
        paisagem: paisagem,
      );
    }
    final lados = selvagem ? 6 : 8;
    final tipo = Rolagem('Tabela 4.3', lados, servico.dados.rollDice(1, lados));
    final resultado = servico.exploreHexWithRolls(
      isWilderness: selvagem,
      explorationRoll: teste.valor,
      discoveryRoll: tipo.valor,
    );
    return HexExplorado(
      numero: numero,
      terreno: terreno,
      selvagem: selvagem,
      teste: teste,
      tipo: tipo,
      achado: gerar(resultado.discoveryType!, terreno, comRio: comRio),
      jornada: jornada,
      paisagem: paisagem,
    );
  }

  Achado gerar(DiscoveryType tipo, HexTerrain terreno, {bool comRio = false}) {
    return comFichas(switch (tipo) {
      DiscoveryType.ancestralDiscoveries => ancestral(
        servico.generateAncestralDiscovery(),
        terreno,
      ),
      DiscoveryType.lairs => covil(terreno),
      DiscoveryType.riversRoadsIslands => curso(
        servico.generateRiversRoadsIslands(
          isOcean: terreno == HexTerrain.ocean,
          hasRiver: comRio,
          terrain: terreno,
        ),
        terreno,
      ),
      DiscoveryType.castlesForts => castelo(
        servico.generateCastleFort(terrain: terreno),
        terreno,
      ),
      DiscoveryType.templesSanctuaries => templo(
        servico.generateTempleSanctuary(),
        terreno,
      ),
      DiscoveryType.naturalDangers => perigo(
        servico.generateNaturalDanger(terreno),
        terreno,
      ),
      DiscoveryType.civilization => civilizacao(
        servico.generateCivilization(),
        terreno,
      ),
    });
  }

  /// Linhas que podem citar criaturas: guardiões, moradores e donos de
  /// covis, povos, ocupantes de castelos e templos.
  static const _rotulosComCriaturas = {
    'Guardião',
    'Guardiões',
    'Morador',
    'Ocupante',
    'Ocupantes',
    'Dono',
    'Quem está lá',
    'Povo',
    'Especiais',
    'Especial',
    'Lorde',
    'Guarnição',
    'Habitantes',
  };

  /// Põe em cada bloco uma linha "Ficha" com a página do Livro III das
  /// criaturas que ele cita, e outra com o XP de cada uma.
  static Achado comFichas(Achado a) {
    Bloco comFicha(Bloco b) {
      final textos = [
        for (final c in b.campos)
          if (_rotulosComCriaturas.contains(c.rotulo)) c.valor,
      ];
      final ficha = fichaLb3(textos);
      if (ficha == null) return b;
      final xp = xpLb3(textos);
      return Bloco(
        b.titulo,
        campos: [
          ...b.campos,
          Campo('Ficha', ficha),
          if (xp != null) Campo('XP', xp),
        ],
        paragrafos: b.paragrafos,
      );
    }

    return Achado(
      tipo: a.tipo,
      titulo: a.titulo,
      resumo: a.resumo,
      imagem: a.imagem,
      terreno: a.terreno,
      marcadores: a.marcadores,
      blocos: [for (final b in a.blocos) comFicha(b)],
      curso: a.curso,
      plantas: a.plantas,
      ocupacao: a.ocupacao,
    );
  }

  /// Próximo trecho de um rio ou estrada, pela coluna Continuação. Depois
  /// que o curso acaba, não há mais o que seguir.
  String? seguir(Achado achado) {
    if (achado.encerrado) return null;
    final trecho = servico.continueCourse(achado.curso!);
    achado.trechos.add(trecho.text);
    achado.encerrado = trecho.ended;
    return trecho.text;
  }

  // -------------------------------------------------------------------------
  // Descobertas ancestrais (tabelas 4.4 a 4.12)
  // -------------------------------------------------------------------------

  Achado ancestral(AncestralDiscovery a, HexTerrain terreno) {
    final linhas = <Campo>[];
    for (final linha in a.description.split('\n')) {
      final i = linha.indexOf(': ');
      if (i <= 0) continue;
      final rotulo = linha.substring(0, i);
      final valor = linha.substring(i + 2).trim();
      if (rotulo == 'Tipo') continue;
      if (valor.isEmpty) continue;
      linhas.add(Campo(rotulo, valor));
    }
    // Cada tabela de 4.5 a 4.12 dá uma coisa diferente: o rótulo segue o
    // que a coluna sorteada traz.
    final (especifico, item) = switch (a.type) {
      AncestralThingType.ruins => (
        campos({'Tipo': a.specificType, 'Construção': a.specificSize}),
        a.specificType == null
            ? null
            : 'Ruínas de ${_artigoRuina(a.specificType!)} '
                  '${a.specificType!.toLowerCase()}',
      ),
      AncestralThingType.relics => (
        campos({'Tipo': a.specificType, 'Item': a.specificCondition}),
        a.specificCondition,
      ),
      AncestralThingType.objects => (
        campos({'Tipo': a.specificType, 'Item': a.specificSubtype}),
        a.specificSubtype,
      ),
      AncestralThingType.vestiges => (
        campos({'Tipo': a.specificType, 'Item': a.specificSubtype}),
        a.specificSubtype,
      ),
      AncestralThingType.ossuaries => (
        campos({'Tipo': a.specificType, 'Ossadas': a.specificSize}),
        a.specificSize,
      ),
      AncestralThingType.magicalItems => (
        campos({'Tipo': a.specificType, 'Item': a.specificPower}),
        a.specificPower,
      ),
    };
    return Achado(
      tipo: DiscoveryType.ancestralDiscoveries,
      titulo: a.type.description,
      resumo: item == null
          ? 'Algo deixado por quem passou antes.'
          : '${_resumoAncestral(a.type, item)}.',
      imagem: vinhetaDoHex(terreno),
      terreno: terreno,
      blocos: [
        Bloco('A descoberta', campos: linhas),
        if (especifico.isNotEmpty)
          Bloco('${a.type.description} em detalhe', campos: especifico),
      ],
    );
  }

  /// "Ossadas de halfling", "Escudo de prata".
  String _resumoAncestral(AncestralThingType tipo, String item) {
    if (tipo != AncestralThingType.ossuaries) return item;
    if (item.startsWith('Só')) return item;
    const especiais = {
      'Revestidas de metal',
      'De humanoides com asas',
      'Dentro de armaduras',
      'Incompletas',
      'Com tesouro do tipo B',
    };
    final baixo = '${item[0].toLowerCase()}${item.substring(1)}';
    return especiais.contains(item)
        ? 'Ossadas $baixo'
        : 'Ossadas de ${item.toLowerCase()}';
  }

  String _artigoRuina(String tipo) =>
      const {'Forte', 'Castelo', 'Templo'}.contains(tipo) ? 'um' : 'uma';

  // -------------------------------------------------------------------------
  // Covis (tabelas 4.13 a 4.24)
  // -------------------------------------------------------------------------

  /// Semente do traçado da planta: fora dos dados, para não mudar as
  /// rolagens das tabelas.
  final _tracado = Random();
  int _semente() => _tracado.nextInt(1 << 30);

  Achado covil(HexTerrain terreno) {
    final (tipoDoCovil, ocupacaoDoCovil) = servico.lairTypeAndOccupation(
      servico.dados.rollDice(1, 6),
      servico.dados.rollDice(1, 6),
    );
    final ocupacao = Bloco(
      'O covil',
      campos: [Campo('Ocupação', ocupacaoDoCovil.description)],
    );
    final base = (
      tipo: DiscoveryType.lairs,
      titulo: tipoDoCovil.singular,
      imagem: Ilustracoes.salaCovil,
    );

    switch (tipoDoCovil) {
      case LairType.dungeons:
        final d = servico.generateDungeon();
        return Achado(
          tipo: base.tipo,
          titulo: base.titulo,
          resumo: 'Entrada: ${d.entry.toLowerCase()}.',
          imagem: base.imagem,
          terreno: terreno,
          ocupacao: ocupacaoDoCovil,
          plantas: plantasDaMasmorra(d.roomDetails ?? '', _semente),
          marcadores: [
            ('${d.floors}', _qtd(d.floors, 'nível', 'níveis')),
            ('${d.rooms}', _qtd(d.rooms, 'sala', 'salas')),
          ],
          blocos: [
            ocupacao,
            Bloco(
              'A masmorra',
              campos: campos({
                'Entrada': d.entry,
                'Andares': d.floorsDescription,
                'Salas por nível': d.roomsPerFloor.join(', '),
                'Guardião': d.guardianDetails.isEmpty
                    ? d.guardian
                    : d.guardianDetails,
              }),
            ),
            Bloco(
              'Salas',
              paragrafos: (d.roomDetails ?? '')
                  .split('\n')
                  .where((l) => l.trim().isNotEmpty)
                  .toList(),
            ),
          ],
        );
      case LairType.caves:
        final c = servico.generateCave();
        return Achado(
          tipo: base.tipo,
          titulo: base.titulo,
          resumo: 'Habitada por ${c.inhabitant}.',
          imagem: base.imagem,
          terreno: terreno,
          ocupacao: ocupacaoDoCovil,
          plantas: [
            if (c.planta.isNotEmpty)
              ReceitaMapa(
                salas: c.planta.length,
                porte: 'Média',
                secretas: const [],
                semente: _semente(),
                camaras: c.planta,
              ),
          ],
          marcadores: [
            (
              '${c.chambers.where((t) => !t.contains('por explorar')).length}',
              _qtd(
                c.chambers.where((t) => !t.contains('por explorar')).length,
                'câmara',
                'câmaras',
              ),
            ),
          ],
          blocos: [
            ocupacao,
            Bloco(
              'A caverna',
              campos: campos({'Entrada': c.entry, 'Morador': c.inhabitant}),
            ),
            Bloco(
              'Câmaras',
              paragrafos: [
                for (var i = 0; i < c.chambers.length; i++)
                  _camara(i + 1, c.chambers[i]),
              ],
            ),
          ],
        );
      case LairType.burrows:
        final b = servico.generateBurrow();
        return Achado(
          tipo: base.tipo,
          titulo: base.titulo,
          resumo: 'Ocupada por ${b.occupant}.',
          imagem: base.imagem,
          terreno: terreno,
          blocos: [
            ocupacao,
            Bloco(
              'A toca',
              campos: campos({
                'Entrada': b.entry,
                'Ocupante': b.occupant,
                'Tesouro no fundo': b.treasure,
              }),
            ),
          ],
        );
      case LairType.nests:
        final n = servico.generateNest();
        return Achado(
          tipo: base.tipo,
          titulo: base.titulo,
          resumo: 'Ninho de ${n.owner}.',
          imagem: base.imagem,
          terreno: terreno,
          blocos: [
            ocupacao,
            Bloco(
              'O ninho',
              campos: campos({
                'Dono': n.owner,
                'Característica': n.characteristic,
              }),
            ),
          ],
        );
      case LairType.camps:
        final a = servico.generateCamp(terrain: terreno);
        return Achado(
          tipo: base.tipo,
          titulo: base.titulo,
          resumo: 'Acampamento de ${a.type}.',
          imagem: base.imagem,
          terreno: terreno,
          blocos: [
            ocupacao,
            Bloco(
              'O acampamento',
              campos: campos({
                'Quem está lá': _maiuscula(a.type),
                'Tendas': a.tents,
                'Vigília': a.watch,
                'Defesas': a.defenses,
              }),
            ),
          ],
        );
      case LairType.tribes:
        final t = servico.generateTribe(terreno);
        final religiosos = t.religious == 0
            ? ''
            : t.religiousTitle.isEmpty
            ? '${t.religious}'
            : '${t.religious} ${t.religiousTitle.toLowerCase()}'
                  '${t.religious == 1 ? '' : 's'}';
        return Achado(
          tipo: base.tipo,
          titulo: 'Tribo de ${ExplorationService.tribePeoplePlural(t.type)}',
          resumo: '${t.members} membros vivendo ${noTerreno(terreno)}.',
          imagem: base.imagem,
          terreno: terreno,
          marcadores: [
            ('${t.members}', _qtd(t.members, 'membro', 'membros')),
            ('${t.soldiers}', _qtd(t.soldiers, 'soldado', 'soldados')),
          ],
          blocos: [
            ocupacao,
            Bloco(
              'A tribo',
              campos: campos({
                'Povo': t.type,
                'Membros': '${t.members}',
                'Soldados': '${t.soldiers}',
                'Líderes': t.leaders == 0 ? 'Nenhum' : '${t.leaders}',
                'Religiosos': religiosos,
                'Especiais': t.specialDescription,
              }),
            ),
          ],
        );
    }
  }

  String _camara(int n, String texto) {
    final limpo = texto.startsWith('• ') ? texto.substring(2) : texto;
    if (limpo.startsWith('Ainda há')) return limpo;
    final partes = limpo.split(' | ');
    final tipo = partes.first.replaceFirst('Tipo de Câmara: ', '');
    final conteudo = partes.length > 1
        ? partes[1].replaceFirst('Conteúdo: ', '')
        : '';
    return conteudo.isEmpty
        ? 'Câmara $n: $tipo.'
        : 'Câmara $n: $tipo. $conteudo.';
  }

  // -------------------------------------------------------------------------
  // Rios, estradas e ilhas (tabelas 4.25 a 4.29)
  // -------------------------------------------------------------------------

  Achado curso(RiversRoadsIslands r, HexTerrain terreno) {
    final segue = r.type == RiversRoadsIslandsType.island ? null : r.type;
    return Achado(
      tipo: DiscoveryType.riversRoadsIslands,
      titulo: r.type.description,
      resumo: segue == null
          ? 'Terra firme no meio da água.'
          : 'Corre do lado ${r.direction.replaceFirst(' para ', ' para o lado ')} do Hex.',
      imagem: vinhetaDoHex(terreno),
      terreno: terreno,
      curso: segue,
      blocos: [
        Bloco(
          r.type.description,
          campos: camposDosDetalhes(r.details),
          paragrafos: notasDosDetalhes(r.details),
        ),
      ],
    );
  }

  // -------------------------------------------------------------------------
  // Castelos e fortes (tabelas 4.30 a 4.32)
  // -------------------------------------------------------------------------

  Achado castelo(CastleFort c, HexTerrain terreno) => Achado(
    tipo: DiscoveryType.castlesForts,
    titulo: c.type.description,
    resumo: '${c.condition}. ${c.age}.',
    imagem: vinhetaDoHex(terreno),
    terreno: terreno,
    blocos: [
      Bloco(
        'A fortificação',
        campos: campos({
          'Tamanho': c.size,
          'Defesas': c.defenses,
          'Idade': c.age,
          'Condições': c.condition,
        }),
      ),
      Bloco(
        'Quem está lá',
        campos: campos({
          'Ocupantes': c.occupants,
          'Lorde': c.lord,
          'Guarnição': c.garrison,
          'Especial': c.special,
          'Rumores': c.rumors,
        }),
      ),
    ],
  );

  // -------------------------------------------------------------------------
  // Templos e santuários (tabelas 4.33 a 4.37)
  // -------------------------------------------------------------------------

  Achado templo(TempleSanctuary t, HexTerrain terreno) {
    final divindade = t.deity.split('\n');
    final deusAntigo = <Campo>[];
    for (final linha in divindade.skip(1)) {
      final i = linha.indexOf(': ');
      if (i > 0) {
        deusAntigo.add(Campo(linha.substring(0, i), linha.substring(i + 2)));
      }
    }
    return Achado(
      tipo: DiscoveryType.templesSanctuaries,
      titulo: t.type.description,
      resumo: '${servico.templeDedication(t)}.',
      imagem: vinhetaDoHex(terreno),
      terreno: terreno,
      blocos: [
        Bloco(
          'O templo',
          campos: [
            ...camposDosDetalhes(
              t.details,
              ignorar: {
                'Tipo',
                'Divindade',
                'Ocupantes',
                'Seguidores',
                'Liderança',
                'Guardião',
              },
            ),
            Campo('Divindade', divindade.first),
          ],
        ),
        if (deusAntigo.isNotEmpty) Bloco('O deus antigo', campos: deusAntigo),
        Bloco('Ocupação', campos: camposDosDetalhes(t.occupants)),
      ],
    );
  }

  // -------------------------------------------------------------------------
  // Perigos naturais (tabela 4.38 e Apêndice B)
  // -------------------------------------------------------------------------

  Achado perigo(NaturalDanger p, HexTerrain terreno) {
    final descricao = p.details.split('\n').first;
    return Achado(
      tipo: DiscoveryType.naturalDangers,
      titulo: p.type.description,
      resumo: descricao,
      imagem: vinhetaDoHex(terreno),
      terreno: terreno,
      marcadores: [
        (
          '+${p.journeyPoints}',
          p.journeyPoints == 1 ? 'ponto de jornada' : 'pontos de jornada',
        ),
      ],
      blocos: [
        Bloco(
          'O perigo',
          campos: campos({
            'Efeitos': p.effects,
            'Ocorre em': p.occurs,
            'Contramedidas': p.countermeasures,
          }),
          paragrafos: [
            'Transpor o perigo custa ${p.journeyPoints} ponto'
                '${p.journeyPoints == 1 ? '' : 's'} de jornada a mais. Sem '
                'pontos, o dia de viagem acaba aqui.',
          ],
        ),
        if (p.unfoldings.isNotEmpty)
          Bloco('Desdobramentos', paragrafos: p.unfoldings),
      ],
    );
  }

  // -------------------------------------------------------------------------
  // Civilização (tabelas 4.39 a 4.42)
  // -------------------------------------------------------------------------

  Achado civilizacao(Civilization c, HexTerrain terreno) {
    final povoado = c.government != 'Não se aplica';
    final nome = c.settlementType == null
        ? c.type.description
        : c.settlementType == SettlementType.settlement
        ? 'Povoado'
        : c.settlementType!.description;
    return Achado(
      tipo: DiscoveryType.civilization,
      titulo: nome,
      resumo: povoado ? '${c.population}.' : '${c.settlementDetail}.',
      imagem: vinhetaDoHex(terreno),
      terreno: terreno,
      blocos: [
        Bloco(
          povoado ? 'O povoado' : 'O assentamento',
          campos: camposDosDetalhes(c.details, ignorar: {'Tipo'}),
        ),
      ],
    );
  }
}

String _maiuscula(String s) =>
    s.isEmpty ? s : '${s[0].toUpperCase()}${s.substring(1)}';

/// Tamanho, em quadrados de 1,5 m, de cada Tipo de Sala da Tabela 4.15. O
/// livro não dá medidas: são as nossas, só para a planta.
const tamanhosDaTabela415 = {
  'Sala quadrada normal': (4, 4),
  'Corredor reto': (1, 6),
  'Corredor em curva para a esquerda': (1, 5),
  'Corredor em curva para a direita': (1, 5),
  'Sala retangular': (4, 6),
  'Grande salão': (7, 9),
};

/// Uma planta por nível da masmorra da 4.14, a partir das linhas da 4.15
/// ("Nível 1, Sala 2: tipo; conteúdo: ...; ocorrência: ..."). Porta
/// secreta na ocorrência põe a porta secreta naquela sala.
List<ReceitaMapa> plantasDaMasmorra(String salas, int Function() semente) {
  final linha = RegExp(r'^Nível (\d+), Sala (\d+): ([^;]+); (.*)$');
  final porNivel = <int, List<(String, bool)>>{};
  for (final l in salas.split('\n')) {
    final m = linha.firstMatch(l.trim());
    if (m == null) continue;
    porNivel.putIfAbsent(int.parse(m.group(1)!), () => []).add((
      m.group(3)!,
      m.group(4)!.contains('Porta secreta'),
    ));
  }
  return [
    for (final nivel in porNivel.keys.toList()..sort())
      ReceitaMapa(
        salas: porNivel[nivel]!.length,
        porte: 'Média',
        secretas: [
          for (var i = 0; i < porNivel[nivel]!.length; i++)
            if (porNivel[nivel]![i].$2) i + 1,
        ],
        semente: semente(),
        tamanhos: [
          for (final (tipo, _) in porNivel[nivel]!)
            tamanhosDaTabela415[tipo] ?? (4, 4),
        ],
      ),
  ];
}
