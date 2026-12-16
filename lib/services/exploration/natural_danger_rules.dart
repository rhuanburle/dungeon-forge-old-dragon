part of '../exploration_service.dart';

/// Um desdobramento ou variação do Apêndice B: nome, chances em 1d6 e efeito.
typedef _DangerOption = (String name, int chances, String effect);

/// Regras de um perigo natural (Apêndice B, Guia Ermos p. 77-85).
class _DangerRule {
  const _DangerRule({
    required this.occurs,
    required this.details,
    required this.effects,
    this.countermeasures = '',
    this.unfoldings = const [],
    this.variations = const [],
    this.journeyPoints = 1,
  });

  final String occurs;
  final String details;
  final String effects;
  final String countermeasures;

  /// Testados um a um; podem ocorrer vários.
  final List<_DangerOption> unfoldings;

  /// Testadas na ordem; a primeira que ocorrer encerra os testes.
  final List<_DangerOption> variations;
  final int journeyPoints;
}

/// Tabela 4.38 (Guia Ermos p. 73): uma coluna por terreno.
const Map<HexTerrain, List<NaturalDangerType>> _naturalDangerTable = {
  HexTerrain.ocean: [
    NaturalDangerType.softSand,
    NaturalDangerType.softSand,
    NaturalDangerType.quicksand,
    NaturalDangerType.suddenTide,
    NaturalDangerType.mirage,
    NaturalDangerType.tsunami,
  ],
  HexTerrain.glacier: [
    NaturalDangerType.avalanches,
    NaturalDangerType.thinIce,
    NaturalDangerType.softSnow,
    NaturalDangerType.smoothIce,
    NaturalDangerType.mirage,
    NaturalDangerType.earthquake,
  ],
  HexTerrain.swamp: [
    NaturalDangerType.flooded,
    NaturalDangerType.quicksand,
    NaturalDangerType.thornyBushes,
    NaturalDangerType.thermalSprings,
    NaturalDangerType.bog,
    NaturalDangerType.earthquake,
  ],
  HexTerrain.forest: [
    NaturalDangerType.thornyBushes,
    NaturalDangerType.thermalSprings,
    NaturalDangerType.tarPit,
    NaturalDangerType.forestFire,
    NaturalDangerType.bog,
    NaturalDangerType.earthquake,
  ],
  HexTerrain.plain: [
    NaturalDangerType.flooded,
    NaturalDangerType.thornyBushes,
    NaturalDangerType.thermalSprings,
    NaturalDangerType.fumaroles,
    NaturalDangerType.tarPit,
    NaturalDangerType.earthquake,
  ],
  HexTerrain.desert: [
    NaturalDangerType.softSand,
    NaturalDangerType.thornyBushes,
    NaturalDangerType.sandstorm,
    NaturalDangerType.sandPit,
    NaturalDangerType.mirage,
    NaturalDangerType.earthquake,
  ],
  HexTerrain.hill: [
    NaturalDangerType.flooded,
    NaturalDangerType.avalanches,
    NaturalDangerType.thornyBushes,
    NaturalDangerType.fumaroles,
    NaturalDangerType.mudVolcano,
    NaturalDangerType.earthquake,
  ],
  HexTerrain.mountain: [
    NaturalDangerType.altitude,
    NaturalDangerType.avalanches,
    NaturalDangerType.volcanicEruptions,
    NaturalDangerType.thermalSprings,
    NaturalDangerType.mudVolcano,
    NaturalDangerType.earthquake,
  ],
};

const _softGroundCountermeasures =
    'Calçados com raquetes próprias para neve ou areia fofa elevam o '
    'deslocamento para 2/3 do normal.';

/// Apêndice B (Guia Ermos p. 77-85).
const Map<NaturalDangerType, _DangerRule> _naturalDangerRules = {
  NaturalDangerType.flooded: _DangerRule(
    occurs: 'Planícies, Colinas, Pântanos e corpos de água',
    details:
        'Áreas alagadas por enchentes, ou um rio, lago ou braço de mar que '
        'precisa ser atravessado. O efeito varia com a altura da água.',
    effects:
        'Submerso permite apenas movimento de natação (ver Combate '
        'Subaquático no LB2).',
  ),
  NaturalDangerType.altitude: _DangerRule(
    occurs: 'Montanhas',
    details:
        'Altitudes acima de 2.000 metros. A cada hora, JPC; na falha o '
        'personagem fica exausto (testes de atributo e ataque com '
        'desvantagem). A 5.000 m ou mais, qualquer personagem fica exausto '
        'após mais de uma hora.',
    effects: 'Falta de oxigênio causa exaustão.',
    countermeasures:
        'Descer abaixo de 2.000 m e descansar. Um mês de aclimatação evita '
        'os efeitos entre 2.000 e 5.000 m; acima de 5.000 m não há '
        'aclimatação possível.',
    journeyPoints: 2,
  ),
  NaturalDangerType.quicksand: _DangerRule(
    occurs: 'Pântanos e Oceanos',
    details:
        'Poça de areia e água que se comporta como material granuloso no '
        'qual as coisas afundam lentamente.',
    effects:
        'Só ajuda externa (galhos ou cordas) tira a vítima. Afunda 20% do '
        'corpo por turno; após 5 turnos, morte. Quem se debate fica '
        'submerso em 1d4 turnos.',
  ),
  NaturalDangerType.bog: _DangerRule(
    occurs: 'Pântanos e Florestas',
    details:
        'Terra encharcada, lama e água; o excesso de água e lama pode '
        'esconder perigos mais mortais.',
    effects: 'Movimento cai à metade do normal. Impossível marchar ou correr.',
    unfoldings: [
      (
        'Buracos escondidos',
        2,
        'buraco pequeno: 1 ponto de dano e JPC para não ter o deslocamento '
            'reduzido à metade; buraco grande pode submergir e afogar',
      ),
      (
        'Gases naturais',
        1,
        'bolhas de gás inflamável: com fogo por perto, explosão de 1d6 de '
            'dano a até 6 m',
      ),
    ],
  ),
  NaturalDangerType.avalanches: _DangerRule(
    occurs: 'Geleiras, Colinas e Montanhas',
    details:
        'Enormes deslizamentos de terra, pedras, neve ou lama, muitas vezes '
        'iniciados por ruídos altos (gritos, explosões, batalhas).',
    effects:
        'JPD bem-sucedida: 10d6 de dano e soterramento parcial (teste de '
        'Força ou ajuda externa para sair). Falha: morte por soterramento.',
  ),
  NaturalDangerType.volcanicEruptions: _DangerRule(
    occurs: 'Montanhas e qualquer terreno próximo a um vulcão',
    details:
        'Vulcão em erupção, com explosão de lava, cinzas e pedras, tremores '
        'e nuvens de fumaça.',
    effects:
        'Lava, cinzas, pedras, tremores e fumaça alcançam uma extensa área em '
        'torno do vulcão.',
    unfoldings: [
      ('Chuva de pedras', 2, 'JPD ou 1d6 de dano'),
      ('Cinzas', 3, 'podem soterrar em menos de uma hora quem não se afastar'),
      ('Fluxo de lava', 2, 'rios de lava de 1 a 15 m por turno'),
      ('Fumaça', 4, 'gases sufocantes; 1d4 de dano por turno de exposição'),
      (
        'Jorro de lava',
        1,
        '1d10 de dano por rodada e incendeia os atingidos (2 rodadas para '
            'apagar)',
      ),
      ('Incêndios', 3, '1d10 de dano por rodada'),
      ('Tremores', 1, 'desabamentos com 1-2 chances em 1d6'),
    ],
  ),
  NaturalDangerType.thornyBushes: _DangerRule(
    // Guia Ermos p. 79-80.
    occurs: 'Pântanos, Florestas, Planícies, Colinas e Desertos',
    details:
        'Mata cerrada de plantas retorcidas e espinhos pontiagudos, que '
        'esconde barrancos, fossos e despenhadeiros à frente.',
    effects:
        '1 ponto de dano a cada 1,5 m de avanço; deslocamento a 2/3 do '
        'normal. Impossível marchar ou correr.',
    unfoldings: [('Urticária', 2, 'o dano sobe para 2 pontos a cada 1,5 m')],
  ),
  NaturalDangerType.thermalSprings: _DangerRule(
    occurs: 'Pântanos, Florestas, Planícies e Montanhas',
    details: 'Fontes de água quente subterrânea que jorram na superfície.',
    effects: 'Fonte comum: água quente e vapores, sem dano.',
    variations: [
      (
        'Ferventes',
        3,
        '1d3 de dano por rodada com imersão parcial, 1d6 por rodada com '
            'imersão total',
      ),
      (
        'Sulfurosas',
        2,
        '1d3 de dano por rodada com imersão parcial, 1d6 com imersão total; '
            'dano regressivo pelo ácido',
      ),
      (
        'Gêiseres',
        1,
        'jorram a cada 1d12 turnos: 4d6 de dano em quem estiver dentro da '
            'fonte e 1d6 em quem estiver a até 3 m da margem (JPD reduz à '
            'metade)',
      ),
      ('Negras', 1, 'água contaminada: JPC ou 1d6 de dano por intoxicação'),
    ],
  ),
  NaturalDangerType.sandPit: _DangerRule(
    occurs: 'Desertos',
    // Guia Ermos p. 80.
    details:
        'Fosso na areia em forma de cone, com paredes íngremes e quase '
        'sempre camuflado. Quem passa perto tem 1-3 chances em 1d6 de '
        'notá-lo antes da borda; se não notar, JPD ou cai.',
    effects:
        'Só ajuda externa, com galhos ou cordas, tira a vítima. Afunda 25% '
        'por turno; após 4 turnos, é arrastada para o fundo e '
        'morre. Quem se debate ou tenta sair sozinho fica soterrado em 1d4 '
        'turnos.',
  ),
  NaturalDangerType.fumaroles: _DangerRule(
    occurs: 'Planícies, Colinas e Montanhas',
    details: 'Colunas de vapor e gases que saem de fendas no solo.',
    effects: '1d4 de dano pelo vapor.',
    variations: [
      ('Sulfataras', 2, 'gases sulfurosos: 1d4 de dano regressivo'),
      ('Mofetas', 1, 'gases venenosos: 1d4 de dano a quem respirar; JPC evita'),
    ],
  ),
  NaturalDangerType.thinIce: _DangerRule(
    occurs: 'Geleiras',
    details: 'Camadas muito finas de gelo sobre corpos de água.',
    effects:
        'Quem caminha sobre ele quebra o gelo e afunda na água gelada; sair '
        'sem ajuda é muito difícil. Resiste rodadas iguais à Constituição, '
        'depois morre. Impossível marchar ou correr.',
  ),
  NaturalDangerType.smoothIce: _DangerRule(
    occurs: 'Geleiras',
    details: 'Camada de gelo lisa e escorregadia.',
    effects:
        'Sem botas com pregos ou aparatos de fixação, atravessar é '
        'praticamente impossível. Com eles, JPD a cada turno para andar a 1/3 '
        'do normal; na falha, movimento 1 no turno. Impossível marchar ou '
        'correr.',
  ),
  NaturalDangerType.forestFire: _DangerRule(
    occurs: 'Florestas',
    details: 'Fogo se espalhando pela mata.',
    // Guia Ermos p. 82.
    effects:
        'O fogo alcança o grupo em 1d4+1 rodadas: 2d6 de dano por rodada '
        'nas chamas e 1d4 por turno na fumaça até ficar a mais de 30 m da '
        'linha de fogo. Acampamentos são destruídos e há 1-2 chances em 1d6 '
        'de fadiga. Depois, navegação com -4 e, no Hex, impossível '
        'forragear, caçar ou pescar; rios e lagos ficam impróprios.',
    countermeasures: 'Fugir no sentido contrário ao da linha do fogo.',
    unfoldings: [
      (
        'Estouro de manadas',
        3,
        'animais em fuga causam 1d6 de dano e derrubam todos na área (JPD '
            'evita o dano, não a queda); o grupo perde 1 rodada de fuga',
      ),
    ],
  ),
  NaturalDangerType.suddenTide: _DangerRule(
    occurs: 'Oceanos',
    details: 'Maré que sobe até 15 metros em até 10 minutos.',
    effects:
        'Submerso, só se move nadando. Cada item solto tem 1-4 chances em '
        '1d6 de ser levado; fogueiras, tochas e lanternas se apagam; '
        'acampamentos são destruídos, com 1-2 chances em 1d6 de fadiga.',
  ),
  NaturalDangerType.mirage: _DangerRule(
    occurs: 'Oceanos, Geleiras e Desertos',
    details: 'Imagens ilusórias formadas naturalmente no horizonte.',
    effects:
        'Uma JPS fácil desacredita; personagens vulneráveis (sedentos, '
        'exaustos) acreditam nela.',
  ),
  NaturalDangerType.softSand: _DangerRule(
    occurs: 'Oceanos, Geleiras e Desertos',
    details: 'Camada de areia não compactada sobre o solo.',
    effects: 'Movimento reduzido à metade. Impossível marchar ou correr.',
    countermeasures: _softGroundCountermeasures,
  ),
  NaturalDangerType.softSnow: _DangerRule(
    occurs: 'Oceanos, Geleiras e Desertos',
    details: 'Camada de neve não compactada sobre o solo.',
    effects: 'Movimento reduzido à metade. Impossível marchar ou correr.',
    countermeasures: _softGroundCountermeasures,
  ),
  NaturalDangerType.tarPit: _DangerRule(
    occurs: 'Florestas e Planícies',
    // Guia Ermos p. 83-84.
    details:
        'Piche borbulhando na superfície, quase sempre escondido por galhos, '
        'folhas, sedimentos e até água. Quem passa perto tem 1-5 chances em '
        '1d6 de notá-lo antes da borda; se não notar, JPD ou cai.',
    effects:
        'Só ajuda externa, com galhos ou cordas, tira a vítima. Afunda 20% '
        'por turno; após 5 turnos, é arrastada para o fundo e '
        'morre. Quem se debate ou tenta sair sozinho afunda de vez em 1d4 '
        'turnos.',
    variations: [
      ('Poço de Lama', 2, 'afunda 25% por turno; 1d6 de dano por turno'),
      (
        'Poço de Betume',
        1,
        'afunda 15% por turno (7 turnos); inflamável: 2d6 de dano por '
            'rodada em todos no poço se pegar fogo, e o fogo não se apaga '
            'por meios naturais',
      ),
    ],
  ),
  NaturalDangerType.sandstorm: _DangerRule(
    occurs: 'Desertos',
    details: 'Nuvens de areia carregadas por ventos fortes; dura 2+1d4 turnos.',
    effects:
        '1d4 de dano por turno; cegueira por 1d3 dias com 1-3 chances em '
        '1d6; sufocamento; impossível atacar ou usar magia; itens perdidos '
        'com 1-5 chances em 1d6; fogueiras apagadas; exaustão com 1-2 '
        'chances em 1d6; navegação com -4. Impossível marchar ou correr.',
    countermeasures:
        'Procurar abrigo. Cobrir olhos, boca e nariz evita cegueira e '
        'sufocamento; roupas de tecido grosso ou armaduras de couro protegem '
        'das rajadas, armaduras metálicas não.',
  ),
  NaturalDangerType.earthquake: _DangerRule(
    occurs: 'Qualquer terreno',
    details:
        'Tremor de terra, de um incômodo a força capaz de destruir uma cidade.',
    // Guia Ermos p. 84-85. Demolições e desabamentos são regra fixa; só
    // as Fendas são desdobramento com chance.
    effects:
        'Nos tremores fortes, JPD para se manter de pé; deslocamento a 1/3 '
        'do normal. Construções pequenas e frágeis viram escombros com 1-5 '
        'chances em 1d6, as resistentes com 1-2; em locais fechados, como '
        'prédios e cavernas, pode haver desabamentos.',
    countermeasures:
        'Procurar um abrigo realmente sólido, ou um local aberto como um '
        'pasto, e não tentar se mover.',
    unfoldings: [
      (
        'Fendas',
        3,
        'o solo se abre e engole uma pessoa: JPD para se segurar, ou cai e '
            'morre',
      ),
    ],
  ),
  NaturalDangerType.tsunami: _DangerRule(
    occurs: 'Oceanos',
    details: 'Onda gigante de força descomunal que entra pela terra.',
    effects:
        'JPD: sucesso sofre 10d6 de dano; falha é morte por afogamento. '
        'Não há como nadar para evitar.',
  ),
  NaturalDangerType.mudVolcano: _DangerRule(
    occurs: 'Colinas e Montanhas',
    details:
        'Cones de lama endurecida que expelem gases e lama ácida em '
        'erupções imprevisíveis.',
    effects: 'Lama ácida: 1d4 de dano regressivo.',
    unfoldings: [
      (
        'Vulcão inflamável',
        2,
        'gases inflamáveis: com fogo presente, 1-4 chances em 1d6 de '
            'explosão de 4d6 a até 18 m',
      ),
    ],
  ),
};
