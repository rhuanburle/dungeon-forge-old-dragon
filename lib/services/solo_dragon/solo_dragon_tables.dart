// Tabelas do Solo Dragon (LB2, Apêndice V, p.157-167).
// Números de página citados são os impressos no livro.

import 'solo_dragon_models.dart';

/// Uma coluna "X em 1d6 para ..." da A5.6.
class TreasureChance {
  final int chanceIn6;

  /// Dados da quantidade (ex.: '3d6'), para PO/PP.
  final String? dice;

  /// Recompensa fixa (ex.: '1 poção'); null usa o nome da coluna.
  final String? fixedReward;

  const TreasureChance(this.chanceIn6, {this.dice, this.fixedReward});
}

/// Colunas de chance da A5.6.
enum TreasureColumn { gold, silver, gems, art, magic }

/// Linha da A5.6 Tesouros em Cômodos (LB2 p.165).
///
/// Leitura adotada (a mais literal do texto da p.165): "determine o tipo de
/// tesouro encontrado lançando na primeira coluna e depois na
/// correspondente". O 2d6 dá o tipo, e só a(s) coluna(s) desse tipo são
/// roladas: "Gemas" rola a coluna Gemas, "Peças de Ouro + Peças de Prata"
/// rola as duas. As demais células da linha ficam registradas aqui, como no
/// livro, mas não entram no sorteio.
class TreasureRow {
  final String type;
  final TreasureChance? gold;
  final TreasureChance? silver;
  final TreasureChance? gems;
  final TreasureChance? art;
  final TreasureChance? magic;

  const TreasureRow(
    this.type, {
    this.gold,
    this.silver,
    this.gems,
    this.art,
    this.magic,
  });

  /// Colunas que correspondem ao tipo sorteado.
  List<TreasureColumn> get columnsForType => switch (type) {
    'Itens Mágicos' => const [TreasureColumn.magic],
    'Objetos de Arte' => const [TreasureColumn.art],
    'Gemas' => const [TreasureColumn.gems],
    'Peças de Ouro + Peças de Prata' => const [
      TreasureColumn.gold,
      TreasureColumn.silver,
    ],
    _ => const [TreasureColumn.gold],
  };

  TreasureChance? chanceFor(TreasureColumn column) => switch (column) {
    TreasureColumn.gold => gold,
    TreasureColumn.silver => silver,
    TreasureColumn.gems => gems,
    TreasureColumn.art => art,
    TreasureColumn.magic => magic,
  };
}

class SoloDragonTables {
  SoloDragonTables._();

  /// A5.1 O Oráculo (1d6), LB2 p.158.
  static const Map<int, String> oracle = {
    1: 'Não, e...',
    2: 'Não',
    3: 'Não, mas...',
    4: 'Sim, mas...',
    5: 'Sim',
    6: 'Sim, e...',
  };

  /// A5.2 Rumores (d6+d6), LB2 p.160. Cada coluna é rolada separadamente.
  static const Map<int, RumorEntry> rumors = {
    11: RumorEntry(
      createdBy: 'um Mago Louco',
      purpose: 'Proteger',
      target: 'tesouro.',
    ),
    12: RumorEntry(
      createdBy: 'um Mago Ancestral',
      purpose: 'Esconder',
      target: 'monstro.',
    ),
    13: RumorEntry(
      createdBy: 'um Clérigo Cego',
      purpose: 'Aprisionar',
      target: 'espada.',
    ),
    14: RumorEntry(
      createdBy: 'um Clérigo Poderoso',
      purpose: 'Deter',
      target: 'grimório.',
    ),
    15: RumorEntry(
      createdBy: 'um Clérigo Proscrito',
      purpose: 'Impedir',
      target: 'Ídolo.',
    ),
    16: RumorEntry(
      createdBy: 'um Guerreiro Poderoso',
      purpose: 'Descobrir',
      target: 'deus.',
    ),
    21: RumorEntry(
      createdBy: 'um Guerreiro Rico',
      purpose: 'Derrotar',
      target: 'documento.',
    ),
    22: RumorEntry(
      createdBy: 'um Rei Antigo',
      purpose: 'Explorar',
      target: 'demônio.',
    ),
    23: RumorEntry(
      createdBy: 'um Rei Poderoso',
      purpose: 'Vigiar',
      target: 'lich.',
    ),
    24: RumorEntry(
      createdBy: 'um Rei Furioso',
      purpose: 'Atrair',
      target: 'joia.',
    ),
    25: RumorEntry(createdBy: 'um Rei', purpose: 'Contratar', target: 'trono.'),
    26: RumorEntry(
      createdBy: 'uma Sacerdotisa',
      purpose: 'Selecionar',
      target: 'escravo.',
    ),
    31: RumorEntry(
      createdBy: 'um Sábio',
      purpose: 'Eliminar',
      target: 'vampiro.',
    ),
    32: RumorEntry(
      createdBy: 'um Demônio',
      purpose: 'Cultuar',
      target: 'profecia.',
    ),
    33: RumorEntry(
      createdBy: 'a Arak-Takna',
      purpose: 'Invocar',
      target: 'líder religioso.',
    ),
    34: RumorEntry(
      createdBy: 'um Dragão',
      purpose: 'Restaurar',
      target: 'Arak-Takna.',
    ),
    35: RumorEntry(createdBy: 'um Orc', purpose: 'Enviar', target: 'Orcus.'),
    36: RumorEntry(
      createdBy: 'um Vampiro',
      purpose: 'Explodir',
      target: 'Cthulhu.',
    ),
    41: RumorEntry(
      createdBy: 'um Lich',
      purpose: 'Criar',
      target: 'ovo de dragão.',
    ),
    42: RumorEntry(
      createdBy: 'um Druida',
      purpose: 'Formar',
      target: 'portal.',
    ),
    43: RumorEntry(
      createdBy: 'um Sacerdote',
      purpose: 'Idolatrar',
      target: 'rival.',
    ),
    44: RumorEntry(
      createdBy: 'o próprio Orcus',
      purpose: 'Conjurar',
      target: 'seita.',
    ),
    45: RumorEntry(
      createdBy: 'um Herói',
      purpose: 'Afastar',
      target: 'armadura.',
    ),
    46: RumorEntry(
      createdBy: 'um Antigo Vilão',
      purpose: 'Libertar',
      target: 'mapa.',
    ),
    51: RumorEntry(
      createdBy: 'um Comerciante',
      purpose: 'Aguardar',
      target: 'goblin.',
    ),
    52: RumorEntry(
      createdBy: 'um Ladrão ambicioso',
      purpose: 'Transportar',
      target: 'drider.',
    ),
    53: RumorEntry(
      createdBy: 'um Ladrão enriquecido',
      purpose: 'Seguir',
      target: 'criatura.',
    ),
    54: RumorEntry(
      createdBy: 'um Príncipe',
      purpose: 'Recuperar',
      target: 'magia.',
    ),
    55: RumorEntry(
      createdBy: 'uma Rainha',
      purpose: 'Confinar',
      target: 'elmo.',
    ),
    56: RumorEntry(
      createdBy: 'um Senhor do Crime',
      purpose: 'Invocar',
      target: 'guilda.',
    ),
    61: RumorEntry(
      createdBy: 'um Cultista',
      purpose: 'Reviver',
      target: 'ettin.',
    ),
    62: RumorEntry(createdBy: 'um Bardo', purpose: 'Expulsar', target: 'orc.'),
    63: RumorEntry(
      createdBy: 'uma Bruxa',
      purpose: 'Raptar',
      target: 'opositor.',
    ),
    64: RumorEntry(
      createdBy: 'um Ser Amaldiçoado',
      purpose: 'Definhar',
      target: 'confraria.',
    ),
    65: RumorEntry(
      createdBy: 'uma Marilith',
      purpose: 'Apagar',
      target: 'adaga.',
    ),
    66: RumorEntry(
      createdBy: 'um Devorador de Cérebro',
      purpose: 'Sumir',
      target: 'gigante.',
    ),
  };

  /// A5.3 Tipos & Entrada da Masmorra (2d6), LB2 p.161.
  static const Map<int, DungeonTypeEntrance> dungeonTypeEntrance = {
    2: DungeonTypeEntrance('Construída', 'No subsolo da fortaleza'),
    3: DungeonTypeEntrance('Construída', 'Uma escada dentro da torre'),
    4: DungeonTypeEntrance('Construída', 'Túnel secreto em um beco'),
    5: DungeonTypeEntrance('Construída', 'Abaixo do altar do templo'),
    6: DungeonTypeEntrance('Construída', 'Nos esgotos da cidade'),
    7: DungeonTypeEntrance('Sua Escolha', 'Escolha Livremente'),
    8: DungeonTypeEntrance('Natural', 'Pequena gruta na colina'),
    9: DungeonTypeEntrance('Natural', 'No fundo de um covil'),
    10: DungeonTypeEntrance('Natural', 'Fissura numa grande pedra'),
    11: DungeonTypeEntrance('Natural', 'Na boca de um vulcão adormecido'),
    12: DungeonTypeEntrance('Natural', 'Atrás de uma cachoeira'),
  };

  /// A5.4 Cômodos da Masmorra (2d6), LB2 p.162.
  static const Map<RoomContext, Map<int, String>> roomTypes = {
    RoomContext.enteringDungeon: {
      2: 'Escada que sobe',
      3: 'Corredor reto',
      4: 'Grande câmara com pilastras e estátuas',
      5: 'Corredor em L esquerda',
      6: 'Câmara padrão',
      7: 'Câmara padrão',
      8: 'Câmara padrão',
      9: 'Corredor em L direita',
      10: 'Câmara estreita',
      11: 'Corredor reto',
      12: 'Escada que desce',
    },
    RoomContext.leavingChamber: {
      2: 'Escada que sobe',
      3: 'Corredor largo',
      4: 'Grande câmara com pilastras e estátuas',
      5: 'Câmara padrão',
      6: 'Corredor em L esquerda',
      7: 'Corredor reto',
      8: 'Corredor em L direita',
      9: 'Câmara padrão',
      10: 'Câmara estreita',
      11: 'Corredor largo',
      12: 'Escada que desce',
    },
    RoomContext.leavingCorridor: {
      2: 'Corredor reto',
      3: 'Grande câmara com pilastras e estátuas',
      4: 'Escada que sobe',
      5: 'Corredor em L esquerda',
      6: 'Câmara padrão',
      7: 'Câmara padrão',
      8: 'Câmara padrão',
      9: 'Corredor em L direita',
      10: 'Escada que desce',
      11: 'Câmara estreita',
      12: 'Corredor reto',
    },
    RoomContext.leavingStairs: {
      2: 'Corredor largo',
      3: 'Corredor reto',
      4: 'Grande câmara com pilastras e estátuas',
      5: 'Corredor em L esquerda',
      6: 'Câmara padrão',
      7: 'Câmara padrão',
      8: 'Câmara padrão',
      9: 'Corredor em L direita',
      10: 'Câmara estreita',
      11: 'Corredor reto',
      12: 'Corredor largo',
    },
  };

  /// A5.5 Eventos (d6+d6), LB2 p.163-164.
  static const Map<int, RoomEvents> events = {
    11: RoomEvents(
      doors: '1 Porta de madeira apodrecida',
      content: 'Vazio e estranhamente limpo',
      trap: 'Agulha perfura mão na maçaneta',
      encounter: 'Bandidos',
    ),
    12: RoomEvents(
      doors: '2 Portas de madeira reforçadas e trancadas',
      content: 'Pentagrama de invocação no chão',
      trap: 'Armadilha de urso aprisiona o pé',
      encounter: 'Bugbear',
    ),
    13: RoomEvents(
      doors: '3 Portas de madeira bloqueadas por dentro',
      content: 'Móveis apodrecidos e totalmente destruídos',
      trap: 'Bloco de pedra cai do teto',
      encounter: 'Esqueleto',
    ),
    14: RoomEvents(
      doors: '1 Porta de aço enferrujado e bloqueada',
      content: 'Antiga biblioteca com livros empoeirados',
      trap: 'Dardo sai de fissura na parede',
      encounter: 'Sibilante',
    ),
    15: RoomEvents(
      doors: '2 Portas de aço destrancadas',
      content: 'Uma cripta com 1d3 caixões de pedra',
      trap: 'Estaca sai do piso e perfura o personagem',
      encounter: 'Devorador de Cérebro',
    ),
    16: RoomEvents(
      doors: '1 Porta de aço trancada por dentro',
      content: 'Vazio e sujo. Abandonado.',
      trap: 'Fio cortante invisível no nível da canela',
      encounter: 'Drider',
    ),
    21: RoomEvents(
      doors: '1 Porta semioculta na parede',
      content: 'Uma antiga prisão desativada',
      trap: 'Encontro! Jogue na coluna ao lado!',
      encounter: 'Drakold',
    ),
    22: RoomEvents(
      doors: '2 Portas de grades de aço enferrujado',
      content: 'Um poço de água misteriosa',
      trap: 'A sala se enche de gás',
      encounter: 'Zumbi',
    ),
    23: RoomEvents(
      doors: '1 Porta ricamente ornamentada',
      content: 'Um laboratório com frascos coloridos',
      trap: 'Jatos de fogo saem do teto, queimando todos',
      encounter: 'Fungo Violeta',
    ),
    24: RoomEvents(
      doors: '1 Porta dupla de madeira apodrecida',
      content: 'Depósito de barris, baús e sacas de comida',
      trap: 'Uma lâmina ceifadora para cortar cabeças',
      encounter: 'Rato Gigante',
    ),
    25: RoomEvents(
      doors: '1 Porta dupla de madeira destrancada',
      content: 'Uma piscina com água verde e gosmenta',
      trap:
          'A porta de entrada ativa um portal para uma sala não explorada e aleatória',
      encounter: 'Bandidos',
    ),
    26: RoomEvents(
      doors: '1 Porta dupla de madeira trancada',
      content: 'Vazio e sujo. Abandonado.',
      trap: 'Encontro! Jogue na coluna ao lado!',
      encounter: 'Minotauro',
    ),
    31: RoomEvents(
      doors: '2 Portas de madeira apodrecidas',
      content: 'Um pequeno altar a uma divindade desconhecida',
      trap: 'Vagarosamente, o teto começa a descer',
      encounter: 'Aparição',
    ),
    32: RoomEvents(
      doors: '3 Portas de madeira reforçadas e trancadas',
      content: 'Parede desabada bloqueia parcialmente a passagem',
      trap: 'A sala começa a ser inundada de areia',
      encounter: 'Kobolds',
    ),
    33: RoomEvents(
      doors: '1 Porta de madeira bloqueada por dentro',
      content: '4 Pilastras organizadas simetricamente',
      trap: 'Spray ácido ao passar na porta',
      encounter: 'Ghoul',
    ),
    34: RoomEvents(
      doors: '1 Porta de aço destrancada',
      content: 'Camas desfeitas e roupa de cama jogada no chão',
      trap: 'Dardos envenenados são expulsos das paredes',
      encounter: 'Esqueleto',
    ),
    35: RoomEvents(
      doors: '1 Porta de aço trancada por dentro',
      content: 'Um tapete cobre totalmente o piso',
      trap: 'Encontro! Jogue na coluna ao lado!',
      encounter: 'Bugbear',
    ),
    36: RoomEvents(
      doors: '1 Porta semioculta na parede',
      content: 'Parcialmente inundado por infiltração do teto',
      trap: 'A sala começa a se encher de água',
      encounter: 'Cultistas',
    ),
    41: RoomEvents(
      doors: '1 Porta de grades de aço enferrujado',
      content: 'Sala de armas com várias espadas',
      trap: 'Um fosso com estacas se abre ao pisar',
      encounter: 'Zumbi',
    ),
    42: RoomEvents(
      doors: '1 Porta ricamente ornamentada',
      content: 'Vazio e sujo. Abandonado.',
      trap: 'Piso se abre e se converte em lâminas',
      encounter: 'Goblin',
    ),
    43: RoomEvents(
      doors: '1 Porta dupla de madeira destrancada',
      content: 'Um cadáver de alguém recém-morto',
      trap: 'Encontro! Jogue na coluna ao lado!',
      encounter: 'Goblin',
    ),
    44: RoomEvents(
      doors: '1 Porta dupla de madeira trancada',
      content: 'Velas, velas e mais velas. Todas acesas',
      trap: 'Um cordão no piso ativa centenas de sinetas e alarmes',
      encounter: 'Troll',
    ),
    45: RoomEvents(
      doors: '1 Porta de madeira apodrecida',
      content: 'Plantas mortas por todos os lados',
      trap: 'A porta de entrada abre um alçapão com pedras',
      encounter: 'Ogro',
    ),
    46: RoomEvents(
      doors: '3 Portas de madeira apodrecidas',
      content: 'Ossos humanos e humanoides espalhados',
      trap: 'Espinhos saem de buracos em toda a sala',
      encounter: 'Fungo Pigmeu',
    ),
    51: RoomEvents(
      doors: '1 Porta de madeira reforçada e trancada',
      content: 'Textos em idiomas antigos rabiscados',
      trap:
          'A porta de entrada ativa um portal para uma sala não explorada e aleatória',
      encounter: 'Kobolds',
    ),
    52: RoomEvents(
      doors: '1 Porta de madeira bloqueada por dentro',
      content: 'Móveis feitos de ossos de animais',
      trap: 'Dardo sai de fissura na parede',
      encounter: 'Otyugh',
    ),
    53: RoomEvents(
      doors: '2 Portas de aço enferrujado e bloqueadas',
      content: 'Covil de besta selvagem com muitos ossos roídos',
      trap: 'Encontro! Jogue na coluna ao lado!',
      encounter: 'Orc',
    ),
    54: RoomEvents(
      doors: '2 Portas de aço trancadas por dentro',
      content: 'Vazio e sujo. Abandonado.',
      trap: 'Uma área de escuridão mágica',
      encounter: 'Fungo Violeta',
    ),
    55: RoomEvents(
      doors: '1 Porta dupla de madeira apodrecida',
      content: 'Fungos brilhantes em todas as paredes',
      trap: 'Quatro pêndulos cortantes balançam',
      encounter: 'Drakold',
    ),
    56: RoomEvents(
      doors: '1 Porta de madeira apodrecida',
      content: 'O teto ruiu. Parcialmente bloqueado',
      trap: 'Encontro! Jogue na coluna ao lado!',
      encounter: 'Monstro Ferrugem',
    ),
    61: RoomEvents(
      doors: '1 Porta de madeira reforçada e trancada',
      content: 'Um aventureiro terrivelmente petrificado',
      trap: 'Vagarosamente, o teto começa a descer',
      encounter: 'Orc',
    ),
    62: RoomEvents(
      doors: '1 Porta de madeira bloqueada por dentro',
      content: 'Um pequeno altar a uma divindade do panteão',
      trap: 'Fio cortante invisível no nível da canela',
      encounter: 'Goblin',
    ),
    63: RoomEvents(
      doors: '1 Porta dupla de madeira destrancada',
      content: 'Uma antiga sala de tortura abandonada',
      trap: 'Uma placa no solo faz "clic"',
      encounter: 'Cultistas',
    ),
    64: RoomEvents(
      doors: '3 Portas de aço enferrujado e bloqueadas',
      content:
          'Depósito de material de escavação. Pás, picaretas e muitas pedras',
      trap: 'Um fosso escondido magicamente',
      encounter: 'Otyugh',
    ),
    65: RoomEvents(
      doors: '1 Porta de aço destrancada',
      content: 'Portal místico aparentemente desativado',
      trap: 'Encontro! Jogue na coluna ao lado!',
      encounter: 'Rato Gigante',
    ),
    66: RoomEvents(
      doors: '2 Portas de madeira bloqueadas por dentro',
      content: 'Vazio e estranhamente limpo',
      trap: 'A sala começa a se encher de água',
      encounter: 'Minotauro',
    ),
  };

  // Cores das células da A5.5, medidas nas páginas 163-164 do LB2.
  // A coluna Encontros é toda branca.
  static const Set<int> grayDoors = {
    11,
    12,
    14,
    15,
    21,
    22,
    24,
    25,
    31,
    32,
    34,
    35,
    41,
    42,
    44,
    45,
    51,
    52,
    54,
    55,
    61,
    62,
    64,
    65,
  };
  static const Set<int> grayContent = {13, 31, 36, 51, 56};
  static const Set<int> yellowContent = {
    12,
    15,
    23,
    26,
    35,
    42,
    46,
    53,
    61,
    65,
  };
  static const Set<int> blueContent = {21, 25, 33, 44, 55, 63};
  static const Set<int> grayTraps = {
    11,
    14,
    16,
    22,
    25,
    32,
    34,
    41,
    52,
    54,
    62,
    64,
  };

  /// Texto da armadilha que manda rolar na coluna Encontros (célula branca).
  static const String encounterTrapText = 'Encontro! Jogue na coluna ao lado!';

  /// A5.6 Tesouros em Cômodos (2d6), LB2 p.165.
  static const Map<int, TreasureRow> treasures = {
    2: TreasureRow(
      'Itens Mágicos',
      gold: TreasureChance(3, dice: '1d6'),
      silver: TreasureChance(3, dice: '3d6'),
      gems: TreasureChance(3),
      art: TreasureChance(2),
      magic: TreasureChance(2),
    ),
    3: TreasureRow(
      'Objetos de Arte',
      gold: TreasureChance(3, dice: '1d6'),
      silver: TreasureChance(2, dice: '3d6'),
      gems: TreasureChance(2),
      art: TreasureChance(2),
      magic: TreasureChance(1),
    ),
    4: TreasureRow(
      'Gemas',
      gold: TreasureChance(3, dice: '1d6'),
      silver: TreasureChance(2, dice: '2d6'),
      gems: TreasureChance(1),
      art: TreasureChance(1),
      magic: TreasureChance(2, fixedReward: '1 poção'),
    ),
    5: TreasureRow(
      'Peças de Ouro + Peças de Prata',
      gold: TreasureChance(2, dice: '1d6'),
      silver: TreasureChance(2, dice: '1d6'),
      magic: TreasureChance(1, fixedReward: '1 poção'),
    ),
    6: TreasureRow(
      'Peças de Ouro',
      gold: TreasureChance(1, dice: '1d6'),
      silver: TreasureChance(1, dice: '1d6'),
    ),
    7: TreasureRow('Peças de Ouro'),
    8: TreasureRow(
      'Peças de Ouro',
      gold: TreasureChance(1, dice: '1d6'),
      silver: TreasureChance(1, dice: '1d6'),
    ),
    9: TreasureRow(
      'Peças de Ouro + Peças de Prata',
      gold: TreasureChance(2, dice: '1d6'),
      silver: TreasureChance(2, dice: '1d6'),
      magic: TreasureChance(1, fixedReward: '1 poção'),
    ),
    10: TreasureRow(
      'Gemas',
      gold: TreasureChance(3, dice: '1d6'),
      silver: TreasureChance(2, dice: '2d6'),
      gems: TreasureChance(1),
      art: TreasureChance(1),
      magic: TreasureChance(2, fixedReward: '1 poção'),
    ),
    11: TreasureRow(
      'Objetos de Arte',
      gold: TreasureChance(3, dice: '1d6'),
      silver: TreasureChance(2, dice: '3d6'),
      gems: TreasureChance(2),
      art: TreasureChance(2),
      magic: TreasureChance(1),
    ),
    12: TreasureRow(
      'Itens Mágicos',
      gold: TreasureChance(3, dice: '1d6'),
      silver: TreasureChance(3, dice: '3d6'),
      gems: TreasureChance(3),
      art: TreasureChance(2),
      magic: TreasureChance(2),
    ),
  };

  /// A5.7 Câmara Final, Subtabela A (1d6), LB2 p.166.
  /// O cabeçalho do livro diz "2d6", mas as linhas são 1-6 e o texto
  /// (p.167) diz "lançamos 1d6 na Subtabela A".
  static const Map<int, (String, String)> finalA = {
    1: ('não deu nada certo (B)', 'B'),
    2: ('não deu nada certo (B)', 'B'),
    3: ('deu certo em parte (C)', 'C'),
    4: ('deu certo em parte (C)', 'C'),
    5: ('foi bem-sucedida (D)', 'D'),
    6: ('foi bem-sucedida (D)', 'D'),
  };

  static const Map<int, String> finalB = {
    1: 'o construtor morreu',
    2: 'o construtor virou um morto-vivo',
    3: 'o construtor foi aprisionado',
    4: 'o construtor foi derrotado',
    5: 'o construtor foi banido deste plano',
    6: 'o construtor foi amaldiçoado',
  };

  static const Map<int, String> finalC = {
    1: 'o construtor morreu',
    2: 'o construtor foi derrotado',
    3: 'o construtor foi amaldiçoado',
    4: 'a masmorra foi parcialmente destruída.',
    5: 'o efeito foi apenas temporário',
    6: 'uma força oculta surgiu na masmorra',
  };

  static const Map<int, String> finalD = {
    1: 'o construtor ficou mais poderoso',
    2: 'o construtor ficou mais poderoso',
    3: 'o construtor ascendeu à imortalidade',
    4: 'o construtor ascendeu à imortalidade',
    5: 'o objetivo é permanente e é irreversível',
    6: 'o objetivo é permanente e é irreversível',
  };

  /// Artigo de cada alvo da coluna "um(a)..." da A5.2, para montar a frase
  /// como no exemplo da p.159 ("para Esconder um Opositor"). Nomes próprios
  /// ficam sem artigo, exceto a Arak-Takna, que o livro escreve com "a".
  static const Map<String, String> targetArticles = {
    'tesouro': 'um',
    'monstro': 'um',
    'espada': 'uma',
    'grimório': 'um',
    'Ídolo': 'um',
    'deus': 'um',
    'documento': 'um',
    'demônio': 'um',
    'lich': 'um',
    'joia': 'uma',
    'trono': 'um',
    'escravo': 'um',
    'vampiro': 'um',
    'profecia': 'uma',
    'líder religioso': 'um',
    'Arak-Takna': 'a',
    'ovo de dragão': 'um',
    'portal': 'um',
    'rival': 'um',
    'seita': 'uma',
    'armadura': 'uma',
    'mapa': 'um',
    'goblin': 'um',
    'drider': 'um',
    'criatura': 'uma',
    'magia': 'uma',
    'elmo': 'um',
    'guilda': 'uma',
    'ettin': 'um',
    'orc': 'um',
    'opositor': 'um',
    'confraria': 'uma',
    'adaga': 'uma',
    'gigante': 'um',
  };
}
