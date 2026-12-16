/// ========================================
/// ENUMS PARA TABELA 9.1 - GERAÇÃO DE MASMORRAS
/// Fonte: OD2 Livro I – Regras Básicas, Tabela 9.1 (pp. 142-143)
/// ========================================
library;

/// Enum para representar os tipos de masmorra (Coluna 1 - Tabela 9.1)
enum DungeonType {
  lostConstruction('Construção Perdida'),
  artificialLabyrinth('Labirinto Artificial'),
  naturalCaves('Cavernas Naturais'),
  abandonedLair('Covil Desabitado'),
  abandonedFortress('Fortaleza Abandonada'),
  deactivatedMine('Mina Desativada');

  const DungeonType(this.description);
  final String description;
}

/// Enum para representar os construtores/habitantes (Coluna 2 - Tabela 9.1)
enum DungeonBuilder {
  unknown('Desconhecido'),
  cultists('Cultistas'),
  ancestralCivilization('Civilização'),
  dwarves('Anões'),
  mages('Magos'),
  giants('Gigantes');

  const DungeonBuilder(this.description);
  final String description;
}

/// Enum para representar o status da masmorra (Coluna 3 - Tabela 9.1)
enum DungeonStatus {
  cursed('Amaldiçoados'),
  extinct('Extintos'),
  ancestral('Ancestrais'),
  disappeared('Desaparecidos'),
  lost('Perdidos'),
  inAnotherLocation('Em outro local');

  const DungeonStatus(this.description);
  final String description;
}

/// Enum para representar o objetivo da construção (Coluna 4 - Tabela 9.1)
enum DungeonObjective {
  defend('Defender'),
  hide('Esconder'),
  protect('Proteger'),
  guard('Guardar'),
  watch('Vigiar'),
  isolate('Isolar');

  const DungeonObjective(this.description);
  final String description;
}

/// Enum para representar o que está sendo protegido (Coluna 5 - Tabela 9.1,
/// cabeçalho "UM/UMA")
enum DungeonTarget {
  artifact('artefato'),
  book('livro'),
  sword('espada', feminine: true),
  gem('gema', feminine: true),
  helmet('elmo'),
  treasure('tesouro');

  const DungeonTarget(this.description, {this.feminine = false});
  final String description;

  /// Substantivo feminino (usa "uma" e flexiona o estado da coluna 6).
  final bool feminine;

  /// Ex.: "um livro", "uma espada".
  String get withArticle => '${feminine ? 'uma' : 'um'} $description';
}

/// Enum para representar o estado do alvo (Coluna 6 - Tabela 9.1)
enum DungeonTargetStatus {
  beingSought('sendo procurado'),
  destroyed('destruído'),
  disappeared('desaparecido'),
  stolen('roubado'),
  intact('intacto'),
  buried('soterrado');

  const DungeonTargetStatus(this.description);
  final String description;

  /// Concorda o particípio com o gênero do alvo (ex.: "uma espada roubada").
  String forTarget(DungeonTarget target) {
    if (!target.feminine || !description.endsWith('o')) return description;
    return '${description.substring(0, description.length - 1)}a';
  }
}

/// Enum para representar a localização (Coluna 7 - Tabela 9.1)
enum DungeonLocation {
  scorchingDesert('Deserto Escaldante'),
  underCity('Sob uma Cidade'),
  frozenMountain('Montanha Gelada'),
  wildForest('Floresta Selvagem'),
  fetidSwamp('Pântano Fétido'),
  isolatedIsland('Ilha Isolada');

  const DungeonLocation(this.description);
  final String description;
}

/// Enum para representar a entrada da masmorra (Coluna 8 - Tabela 9.1)
enum DungeonEntry {
  behindWaterfall('Atrás de uma Cachoeira'),
  secretTunnel('Túnel Secreto'),
  smallCave('Pequena Gruta'),
  rockFissure('Fissura numa Rocha'),
  monsterLair('Covil de um Monstro'),
  volcanoMouth('Boca de um Vulcão');

  const DungeonEntry(this.description);
  final String description;
}

/// Enum para representar o tamanho da masmorra (Coluna 9 - Tabela 9.1)
enum DungeonSize {
  small('Pequena'),
  medium('Média'),
  large('Grande');

  const DungeonSize(this.description);
  final String description;
}

/// Enum para representar os ocupantes (Colunas 10-12 - Tabela 9.1)
enum DungeonOccupant {
  trolls('Trolls'),
  orcs('Orcs'),
  skeletons('Esqueletos'),
  goblins('Goblins'),
  bugbears('Bugbears'),
  ogres('Ogros'),
  kobolds('Kobolds'),
  grayOoze('Limo Cinzento'),
  zombies('Zumbis'),
  giantRats('Ratos Gigantes'),
  pygmyFungi('Fungos Pigmeu'),
  lizardMen('Homens Lagartos'),
  hobgoblin('Hobgoblin'),
  gelatinousCube('Cubo Gelatinoso'),
  cultist('Cultista'),
  shadow('Sombra'),
  necromancer('Necromante'),
  dragon('Dragão');

  const DungeonOccupant(this.description);
  final String description;
}

/// Enum para representar os tipos de rumor (Colunas 13-15 - Tabela 9.1)
enum RumorSubject {
  decapitatedOccupant('Um/uma [coluna 11] decapitada/o'),
  drunkPeasant('Um camponês bêbado'),
  primaryOccupant('Um/uma [coluna 10]'),
  richForeigner('Um estrangeiro muito rico'),
  blindMystic('Um místico cego'),
  leader('[coluna 12]');

  const RumorSubject(this.description);
  final String description;
}

enum RumorAction {
  seenNear('foi visto próximo a'),
  capturedIn('foi capturado na/no'),
  leftTrailsIn('deixou rastros na/no'),
  soughtPriestIn('procurou o sacerdote na/no'),
  killedByWerewolfIn('foi morto por um lobisomem na/no'),
  cursed('amaldiçoou a/o');

  const RumorAction(this.description);
  final String description;
}

enum RumorLocation {
  autumnReligiousFestival('festival religioso do outono'),
  villageLastYearDuringEclipse('vila no ano passado durante o eclipse'),
  farmWhenSheepDisappeared('fazenda quando uma ovelha sumiu'),
  nearbyVillage('aldeia vizinha próxima'),
  springTradeCaravan('caravana de comércio da primavera'),
  winterBlizzard3YearsAgo('nevasca do inverno há 3 anos');

  const RumorLocation(this.description);
  final String description;
}

/// ========================================
/// ENUMS PARA TABELA 9.2 - SALAS E CÂMARAS
/// Fonte: OD2 Livro I – Regras Básicas, Tabela 9.2 (pp. 145-146)
/// ========================================

/// Enum para representar os tipos de sala (Coluna 1 - Tabela 9.2)
enum RoomType {
  specialRoom('Sala Especial'),
  trap('Armadilha'),
  commonRoom('Sala Comum'),
  monster('Monstro'),
  specialTrap('Sala Armadilha Especial');

  const RoomType(this.description);
  final String description;
}

/// Enum para representar as correntes de ar (Coluna 2 - Tabela 9.2)
enum AirCurrent {
  hotDraft('corrente de ar quente'),
  lightHotBreeze('leve brisa quente'),
  noAirCurrent('sem corrente de ar'),
  lightColdBreeze('leve brisa fria'),
  coldDraft('corrente de ar fria'),
  strongIcyWind('vento forte e gelado');

  const AirCurrent(this.description);
  final String description;
}

/// Enum para representar os odores (Coluna 3 - Tabela 9.2)
enum Smell {
  rottenMeat('cheiro de carne podre'),
  humidityMold('cheiro de umidade e mofo'),
  noSpecialSmell('sem cheiro especial'),
  earthSmell('cheiro de terra'),
  smokeSmell('cheiro de fumaça'),
  fecesUrine('cheiro de fezes e urina');

  const Smell(this.description);
  final String description;
}

/// Enum para representar os sons (Coluna 4 - Tabela 9.2)
enum Sound {
  metallicScratch('arranhado metálico'),
  rhythmicDrip('gotejar ritmado'),
  noSpecialSound('nenhum som especial'),
  windBlowing('vento soprando'),
  distantFootsteps('passos ao longe'),
  whispersMoans('sussurros e gemidos');

  const Sound(this.description);
  final String description;
}

/// Enum para representar os itens encontrados (Coluna 5 - Tabela 9.2)
enum FoundItem {
  completelyEmpty('completamente vazia'),
  dustDirtWebs('poeira, sujeira e teias'),
  oldFurniture('móveis velhos'),
  specialItems('itens encontrados especial…'),
  foodRemainsGarbage('restos de comida e lixo'),
  dirtyFetidClothes('roupas sujas e fétidas');

  const FoundItem(this.description);
  final String description;
}

/// Enum para representar itens especiais (Coluna 6 - Tabela 9.2)
enum SpecialItem {
  monsterCarcasses('carcaças de monstros'),
  oldTornPapers('papéis velhos e rasgados'),
  piledBones('ossadas empilhadas'),
  dirtyFabricRemains('restos de tecidos sujos'),
  emptyBoxesBagsChests('caixas, sacos e baús vazios'),
  fullBoxesBagsChests('caixas, sacos e baús cheios');

  const SpecialItem(this.description);
  final String description;
}

/// Enum para representar salas comuns (Coluna 7 - Tabela 9.2)
enum CommonRoom {
  dormitory('dormitório'),
  generalDeposit('depósito geral'),
  special('Especial…'),
  completelyEmpty('completamente vazia'),
  foodPantry('despensa de comida'),
  prisonCell('cela de prisão');

  const CommonRoom(this.description);
  final String description;
}

/// Enum para representar salas especiais (Coluna 8 - Tabela 9.2)
enum SpecialRoom {
  trainingRoom('sala de treinamento'),
  diningRoom('refeitório'),
  completelyEmpty('completamente vazia'),
  special2('Especial 2…'),
  religiousAltar('altar religioso'),
  abandonedDen('covil abandonado');

  const SpecialRoom(this.description);
  final String description;
}

/// Enum para representar salas especiais 2 (Coluna 9 - Tabela 9.2)
enum SpecialRoom2 {
  tortureChamber('câmara de tortura'),
  ritualChamber('câmara de rituais'),
  magicalLaboratory('laboratório mágico'),
  library('biblioteca'),
  crypt('cripta'),
  arsenal('arsenal');

  const SpecialRoom2(this.description);
  final String description;
}

/// Quem aparece numa sala de monstro (partes de um resultado da Coluna 10).
enum MonsterSlot {
  /// "Novo Monstro": o Mestre escolhe um de acordo com o nível (LB1 p. 148).
  newMonster,

  /// Ocupante I da masmorra (Tabela 9.1, coluna 10).
  occupantI,

  /// Ocupante II da masmorra (Tabela 9.1, coluna 11).
  occupantII,
}

/// Enum para representar monstros (Coluna 10 - Tabela 9.2)
enum Monster {
  newMonsterPlusOccupantI('Novo Monstro + Ocupante I', [
    MonsterSlot.newMonster,
    MonsterSlot.occupantI,
  ]),
  occupantIPlusOccupantII('Ocupante I + Ocupante II', [
    MonsterSlot.occupantI,
    MonsterSlot.occupantII,
  ]),
  occupantI('Ocupante I', [MonsterSlot.occupantI]),
  occupantII('Ocupante II', [MonsterSlot.occupantII]),
  newMonster('Novo Monstro', [MonsterSlot.newMonster]),
  newMonsterPlusOccupantII('Novo Monstro + Ocupante II', [
    MonsterSlot.newMonster,
    MonsterSlot.occupantII,
  ]);

  const Monster(this.description, this.slots);
  final String description;

  /// Grupos de monstros presentes, na ordem do livro.
  final List<MonsterSlot> slots;
}

/// Enum para representar armadilhas (Coluna 11 - Tabela 9.2)
enum Trap {
  hiddenGuillotine('Guilhotina Oculta'),
  pit('Fosso'),
  poisonedDarts('Dardos Envenenados'),
  specialTrap('Armadilha Especial…'),
  fallingBlock('Bloco que Cai'),
  acidSpray('Spray Ácido');

  const Trap(this.description);
  final String description;
}

/// Enum para representar armadilhas especiais (Coluna 12 - Tabela 9.2)
enum SpecialTrap {
  waterWell('Poço de Água'),
  collapse('Desmoronamento'),
  retractableCeiling('Teto Retrátil'),
  secretDoor('Porta Secreta'),
  alarm('Alarme'),
  dimensionalPortal('Portal Dimensional');

  const SpecialTrap(this.description);
  final String description;
}

/// Enum para representar tesouros (Coluna 13 - Tabela 9.2)
enum Treasure {
  noTreasure('Nenhum Tesouro'),
  copperSilver(
    '1d6 x 100 PP + 1d6 x 10 PO',
    formula: '1d6 x 100 PP + 1d6 x 10 PO',
  ),
  silverGems('1d6 x 10 PO + 1d4 Gemas', formula: '1d6 x 10 PO + 1d4 Gemas'),
  specialTreasure('Tesouro Especial…'),
  magicItem('Item Mágico', magicItems: 1);

  const Treasure(this.description, {this.formula, this.magicItems = 0});
  final String description;

  /// Fórmula de moedas/gemas/objetos a resolver (null quando não há).
  final String? formula;

  /// Quantas jogadas na Coluna 15 este resultado concede.
  final int magicItems;
}

/// Enum para representar tesouros especiais (Coluna 14 - Tabela 9.2)
///
/// "Jogue Novamente" é lido literalmente: joga-se de novo na própria
/// Coluna 14 (e soma-se o Item Mágico da linha).
enum SpecialTreasure {
  rollAgainPlusMagicItem(
    'Jogue Novamente + Item Mágico',
    rollAgain: true,
    magicItems: 1,
  ),
  copperSilverGems(
    '1d6 x 100 PP + 1d6 x 10 PO + 1d4 Gemas',
    formula: '1d6 x 100 PP + 1d6 x 10 PO + 1d4 Gemas',
  ),
  copperSilverGems2(
    '1d10 x 100 PP + 1d6 x 100 PO + 1d4 Gemas',
    formula: '1d10 x 100 PP + 1d6 x 100 PO + 1d4 Gemas',
  ),
  copperSilverGemsValuable(
    '1d6 x 1.000 PP + 1d6 x 200 PO + 1d6 Gemas + 1d4 Objetos de Valor',
    formula: '1d6 x 1.000 PP + 1d6 x 200 PO + 1d6 Gemas + 1d4 Objetos de Valor',
  ),
  copperSilverGemsMagicItem(
    '1d6 x 1.000 PP + 1d6 x 200 PO + 1d6 Gemas + Item Mágico',
    formula: '1d6 x 1.000 PP + 1d6 x 200 PO + 1d6 Gemas',
    magicItems: 1,
  ),
  rollAgainPlusMagicItem2(
    'Jogue Novamente + Item Mágico',
    rollAgain: true,
    magicItems: 1,
  );

  const SpecialTreasure(
    this.description, {
    this.formula,
    this.rollAgain = false,
    this.magicItems = 0,
  });
  final String description;

  /// Parte em moedas/gemas/objetos de valor (null quando não há).
  final String? formula;

  /// Indica "Jogue Novamente" (nova jogada na Coluna 14).
  final bool rollAgain;

  /// Quantas jogadas na Coluna 15 este resultado concede.
  final int magicItems;
}

/// Categoria de sorteio de um item mágico (Tabela A1.1 do LB1, p. 159):
/// "Qualquer" usa a coluna Todos; "não Arma" a coluna Não Arma; "Arma" a
/// coluna Armas; Poção/Pergaminho a coluna Tipo dentro da categoria.
enum MagicItemCategory { any, anyNotWeapon, potion, scroll, weapon }

/// Enum para representar itens mágicos (Coluna 15 - Tabela 9.2)
enum MagicItem {
  any1('1 Qualquer', 1, MagicItemCategory.any),
  any1NotWeapon('1 Qualquer não Arma', 1, MagicItemCategory.anyNotWeapon),
  potion1('1 Poção', 1, MagicItemCategory.potion),
  scroll1('1 Pergaminho', 1, MagicItemCategory.scroll),
  weapon1('1 Arma', 1, MagicItemCategory.weapon),
  any2('2 Qualquer', 2, MagicItemCategory.any);

  const MagicItem(this.description, this.count, this.category);
  final String description;

  /// Quantidade de itens sorteados.
  final int count;

  /// Coluna da Tabela A1.1 usada no sorteio.
  final MagicItemCategory category;
}

/// ========================================
/// ENUMS PARA TABELAS DE MONSTROS (A13)
/// Fonte: OD2 Guia de Campanha: Ermos, Apêndice C (pp. 86-97)
/// ========================================

/// Dificuldade das tabelas de encontros (Guia Ermos p. 86):
/// Fácil usa 1d6, Mediano 1d10 e Desafiador 1d12 sobre as 12 linhas.
///
/// `custom8` e `custom2d6` são dados fixos de subtabelas (A13.10 usa 1d8 e
/// A13.11 usa 2d6) e não aparecem como opção na interface.
enum DifficultyLevel {
  easy('Fácil', 6), // 1d6
  medium('Mediano', 10), // 1d10
  challenging('Desafiador', 12), // 1d12
  custom8('Custom 1d8', 8), // 1d8 (Tabela A13.10)
  custom2d6('Custom 2d6', 12); // 2d6 (Tabela A13.11), resultados 2-12

  const DifficultyLevel(this.description, this.diceSides);
  final String description;
  final int diceSides;
}

/// Nível médio do grupo de aventureiros (colunas das tabelas A13).
///
/// O texto do Guia Ermos (p. 86) diz "Heroicos, para personagens de 3º a 4º
/// nível", mas os cabeçalhos de todas as tabelas (pp. 87-96) dizem
/// "3º a 5º nível". Seguimos as tabelas.
enum PartyLevel {
  beginners('Iniciantes', '1º e 2º nível'),
  heroic('Heroicos', '3º a 5º nível'),
  advanced('Avançado', '6º nível ou maior');

  const PartyLevel(this.description, this.levelRange);
  final String description;
  final String levelRange;
}

/// Tipos de terreno com tabela de encontros.
///
/// `oceans` não tem tabela própria: o Guia Ermos (p. 86, "Encontros em
/// Oceanos") manda usar a tabela de um terreno vizinho ou a A13.9.
enum TerrainType {
  subterranean('Subterrâneo', 'no Subterrâneo'),
  plains('Planícies', 'nas Planícies'),
  hills('Colinas', 'nas Colinas'),
  mountains('Montanhas', 'nas Montanhas'),
  swamps('Pântanos', 'nos Pântanos'),
  glaciers('Geleiras', 'nas Geleiras'),
  deserts('Desertos', 'nos Desertos'),
  forests('Florestas', 'nas Florestas'),
  any('Qualquer Habitat', 'em qualquer habitat'),
  extraplanar('Extraplanar', 'em outro plano'),
  oceans('Oceanos', 'no oceano');

  const TerrainType(this.description, this.lugar);
  final String description;

  /// Onde o encontro acontece, para frases como "Encontro nas Colinas".
  final String lugar;
}

/// Periculosidade do Hex (Guia Ermos p. 38): número de chances de
/// encontro no dado do terreno (Tabela 3.1).
enum DangerLevel {
  normal('Normal', 1),
  dangerous('Perigoso', 2),
  extreme('Extremo', 3);

  const DangerLevel(this.description, this.chances);
  final String description;

  /// Resultados de 1 até [chances] no dado indicam um encontro.
  final int chances;
}

/// Monstros, animais e grupos das tabelas A13.1 a A13.12.
enum MonsterType {
  // Subterrâneo
  giantRat('Rato Gigante'),
  kobold('Kobold'),
  pygmyFungus('Fungo Pigmeu'),
  violetFungus('Fungo Violeta'),
  drowElf('Elfo Drow'),
  bugbear('Bugbear'),
  otyugh('Otyugh'),
  youngBoneDragon('Dragão de Ossos Jovem'),
  derro('Derro'),
  grayOoze('Limo Cinzento'),
  carrionWorm('Verme da Carcaça'),
  gelatinousCube('Cubo Gelatinoso'),
  boneDragon('Dragão de Ossos'),
  shriekerFungus('Fungo Gritador'),
  ochreJelly('Gosma Ocre'),
  rustMonster('Monstro Ferrugem'),
  maceTail('Lesma Mangual'),
  drider('Drider'),
  brainDevourer('Devorador de Cérebro'),
  roper('Roper'),
  beholder('Observador'),
  oldBoneDragon('Dragão de Ossos Velho'),

  // Planícies
  gnoll('Gnoll'),
  goblin('Goblin'),
  lizardMan('Homem Lagarto'),
  orc('Orc'),
  hellhound('Cão Infernal'),
  ogre('Ogro'),
  youngBlueDragon('Dragão Azul Jovem'),
  insectSwarm('Enxame de Insetos'),
  oniMage('Oni Mago'),
  troll('Troll'),
  basilisk('Basilisco'),
  gorgon('Górgon'),
  oldBlueDragon('Dragão Azul Velho'),
  treant('Treant'),
  chimera('Quimera'),
  bulette('Bulette'),
  sphinx('Esfinge'),
  cyclops('Ciclope'),

  // Colinas
  drakold('Drakold'),
  hobgoblin('Hobgoblin'),
  griffon('Grifo'),
  goldenDragon('Dragão Dourado'),
  youngGoldenDragon('Dragão Dourado Jovem'),
  oldGoldenDragon('Dragão Dourado Velho'),
  werewolf('Licantropo, Homem-Lobo'),
  cockatrice('Cocatriz'),
  ettin('Ettin'),
  hillGiant('Gigante da Colina'),

  // Montanhas
  troglodyte('Troglodita'),
  thoul('Thoul'),
  giantEagle('Águia Gigante'),
  redDragon('Dragão Vermelho'),
  youngRedDragon('Dragão Vermelho Jovem'),
  oldRedDragon('Dragão Vermelho Velho'),
  // Grafia do Guia Ermos (p. 90). Provável errata de "Fera Refratora".
  // As tabelas A13 imprimem "Ferra Refratora"; a entrada do LB3 (p. 81) é
  // "Fera Refratora".
  refractoryBeast('Fera Refratora'),
  harpy('Harpia'),
  deathKnight('Cavaleiro da Morte'),
  manticore('Mantícora'),
  wyvern('Wyvern'),
  fireGiant('Gigante do Fogo'),

  // Pântanos
  stirge('Stirge'),
  sibilant('Sibilante'),
  lizardGiant('Lagarto Gigante'),
  hydra('Hidra'),
  blackDragon('Dragão Negro'),
  youngBlackDragon('Dragão Negro Jovem'),
  oldBlackDragon('Dragão Negro Velho'),
  giantViper('Víbora Gigante'),
  medusa('Medusa'),
  fleshGolem('Golem de Carne'),
  witch('Bruxa'),
  blackNaga('Naga Negra'),
  willOWisp('Fogo Fátuo'),

  // Geleiras
  iceGolem('Golem de Gelo'),
  whiteDragon('Dragão Branco'),
  youngWhiteDragon('Dragão Branco Jovem'),
  oldWhiteDragon('Dragão Branco Velho'),
  werebear('Licantropo, Homem-Urso'),
  // As tabelas imprimem "Gigante de Gelo"; o LB3 (p. 94) usa "do Gelo".
  iceGiant('Gigante do Gelo'),
  remorhaz('Remorhaz'),

  // Desertos
  mummy('Múmia'),
  blueDragon('Dragão Azul'),
  camouflagedSpiderGiant('Aranha Camufladora Gigante'),
  scarletWorm('Verme Escarlate'),
  stoneGolem('Golem de Pedra'),

  // Florestas
  hunterSpiderGiant('Aranha Caçadora Gigante'),
  greenDragon('Dragão Verde'),
  youngGreenDragon('Dragão Verde Jovem'),
  oldGreenDragon('Dragão Verde Velho'),
  // Com hífen como no LB3 (p. 169) e na sua Tabela A13.8.
  owlbear('Urso-Coruja'),
  cursedTree('Árvore Maldita'),
  deadlyVine('Vinha Mortal'),
  worg('Worg'),

  // Qualquer Habitat
  shadowDragon('Dragão das Sombras'),
  youngShadowDragon('Dragão das Sombras Jovem'),
  oldShadowDragon('Dragão das Sombras Velho'),
  wereRat('Licantropo, Homem-Rato'),
  boneGolem('Golem de Ossos'),
  gargoyle('Gárgula'),
  wereBoar('Licantropo, Homem-Javali'),
  zombie('Zumbi'),
  ghost('Fantasma'),
  ghoul('Ghoul'),
  wereCat('Licantropo, Homem-Gato'),
  inhumano('Inumano'),
  apparition('Aparição'),
  stormGiant('Gigante da Tempestade'),
  shadow('Sombra'),
  specter('Espectro'),
  ironGolem('Golem de Ferro'),
  homunculus('Homúnculo'),
  lich('Lich'),
  woodGolem('Golem de Madeira'),
  banshee('Banshee'),
  annihilationSphere('Esfera da Aniquilação'),

  // Extraplanar
  imp('Diabrete'),
  traag('Traag'),
  waterElemental('Elemental da Água'),
  earthElemental('Elemental da Terra'),
  airElemental('Elemental do Ar'),
  fireElemental('Elemental do Fogo'),
  doppelganger('Doppelganger'),
  slenderMan('Homem Esguio'),
  invisibleHunter('Caçador Invisível'),
  flyingPolyp('Pólipo Voador'),
  efreeti('Efreeti'),
  waterElementalLesser('Elemental da Água Menor'),
  waterElementalGreater('Elemental da Água Maior'),
  earthElementalLesser('Elemental da Terra Menor'),
  earthElementalGreater('Elemental da Terra Maior'),
  airElementalLesser('Elemental do Ar Menor'),
  airElementalGreater('Elemental do Ar Maior'),
  fireElementalLesser('Elemental do Fogo Menor'),
  fireElementalGreater('Elemental do Fogo Maior'),
  genie('Gênio'),
  shoggoth('Shoggoth'),
  cerberus('Cérbero'),

  // Humanos e Semi-Humanos
  cultists('Cultistas'),
  noviceAdventurers('Aventureiros Iniciantes'),
  experiencedAdventurers('Aventureiros Experientes'),
  mercenaries('Mercenários'),
  patrols('Patrulhas'),
  commonMen('Homens Comuns'),
  merchants('Mercadores'),
  bandits('Bandidos'),
  nobles('Nobres'),
  nomads('Nômades'),
  caveMen('Homens das Cavernas'),
  halflings('Halflings'),
  elves('Elfos'),
  fanatics('Fanáticos'),
  berserkers('Berserkers'),
  dwarves('Anões'),
  gnomes('Gnomos'),

  // Animais
  bat('Morcego'),
  rat('Rato'),
  centipedeGiant('Centopeia Gigante'),
  fireBeetleGiant('Besouro de Fogo Gigante'),
  vampireBat('Morcego Vampiro'),
  buffalo('Búfalo'),
  elephant('Elefante'),
  hyena('Hiena'),
  lion('Leão'),
  rhinoceros('Rinoceronte'),
  boar('Javali'),
  eagle('Águia'),
  fox('Raposa'),
  puma('Puma'),
  bear('Urso Pardo'),
  wolf('Lobo'),
  antGiant('Formiga Gigante'),
  sabertooth('Dente-de-Sabre'),
  bearBlack('Urso Negro'),
  carcaju('Carcaju'),
  mammoth('Mamute'),
  bearPolar('Urso Polar'),
  camel('Camelo'),
  cobraSpitter('Cobra Cuspidora'),
  cobraVenomous('Cobra Venenosa'),
  scorpionGiant('Escorpião Gigante'),
  crocodile('Crocodilo'),
  cobraConstrictor('Cobra Constritora'),
  flyGiant('Mosca Gigante'),
  blackSpiderGiant('Aranha Negra Gigante');

  const MonsterType(this.description);
  final String description;
}

/// ========================================
/// ENUMS PARA TABELA 9.3 - TESOUROS POR NÍVEL
/// ========================================

/// Enum para representar níveis de tesouro
/// (Tabela 9.3 do LB1 – Tesouros Aleatórios de Masmorras, p. 149)
enum TreasureLevel {
  level1('1º Nível'),
  level2to3('2º-3º Nível'),
  level4to5('4º-5º Nível'),
  level6to7('6º-7º Nível'),
  level8to9('8º-9º Nível'),
  level10plus('10º ou mais');

  const TreasureLevel(this.description);
  final String description;

  /// Obtém a fórmula de PO para o nível
  String get goldFormula {
    switch (this) {
      case TreasureLevel.level1:
        return '1-3 em 1d6\n1d6 x 10';
      case TreasureLevel.level2to3:
        return '1-3 em 1d6\n1d6 x 10';
      case TreasureLevel.level4to5:
        return '1d6 x 200';
      case TreasureLevel.level6to7:
        return '1d6 x 500';
      case TreasureLevel.level8to9:
        return '1d6 x 1.000';
      case TreasureLevel.level10plus:
        return '1d6 x 2.000';
    }
  }

  /// Obtém a fórmula de PP para o nível
  String get silverFormula {
    switch (this) {
      case TreasureLevel.level1:
        return '1d6 x 100';
      case TreasureLevel.level2to3:
        return '2d6 x 100';
      case TreasureLevel.level4to5:
        return '1d6 x 1.000';
      case TreasureLevel.level6to7:
        return '1d6 x 2.000';
      case TreasureLevel.level8to9:
        return '1d6 x 3.000';
      case TreasureLevel.level10plus:
        return '1d6 x 5.000';
    }
  }

  /// Obtém a fórmula de Gemas para o nível
  String get gemsFormula {
    switch (this) {
      case TreasureLevel.level1:
        return '1 em 1d6\n1d3';
      case TreasureLevel.level2to3:
        return '1 em 1d6\n1d4';
      case TreasureLevel.level4to5:
        return '1 em 1d6\n1d6';
      case TreasureLevel.level6to7:
        return '1-2 em 1d6\n1d6';
      case TreasureLevel.level8to9:
        return '1-2 em 1d6\n1d10';
      case TreasureLevel.level10plus:
        return '1-3 em 1d6\n1d12';
    }
  }

  /// Obtém a fórmula de Objetos de Valor para o nível
  String get valuableObjectsFormula {
    switch (this) {
      case TreasureLevel.level1:
        return '1 em 1d6\n1';
      case TreasureLevel.level2to3:
        return '1 em 1d6\n1d2';
      case TreasureLevel.level4to5:
        return '1 em 1d6\n1d4';
      case TreasureLevel.level6to7:
        return '1 em 1d6\n1d6';
      case TreasureLevel.level8to9:
        return '1-2 em 1d6\n1d10';
      case TreasureLevel.level10plus:
        return '1-2 em 1d6\n1d12';
    }
  }

  /// Obtém a fórmula de Itens Mágicos para o nível
  String get magicItemsFormula {
    switch (this) {
      case TreasureLevel.level1:
        return '-';
      case TreasureLevel.level2to3:
        return '-';
      case TreasureLevel.level4to5:
        return '1 em 1d6\n1 item mágico';
      case TreasureLevel.level6to7:
        return '1 em 1d6\n1 item mágico';
      case TreasureLevel.level8to9:
        return '1 em 1d6\n1 item mágico';
      case TreasureLevel.level10plus:
        return '1 em 1d6\n1 item mágico';
    }
  }
}

/// Enum para representar referências a outras tabelas
enum TableReference {
  animalsTable('Jogue na Tabela de Animais'),
  anyTableI('Jogue na Tabela Qualquer I'),
  anyTableII('Jogue na Tabela Qualquer II'),
  anyTableIII('Jogue na Tabela Qualquer III'),
  humansTable('Jogue na Tabela de Humanos e Semi-Humanos'),
  humansSpecialColumn('Jogue na Coluna Especial'),
  extraplanarTableI('Jogue na Tabela Extraplanar I'),
  extraplanarTableII('Jogue na Tabela Extraplanar II'),
  extraplanarTableIII('Jogue na Tabela Extraplanar III');

  const TableReference(this.description);
  final String description;
}
