// data/monstros_lb3.dart
//
// Índice do OD2 Livro III – Monstros & Inimigos (LB3, Buró, 2023) para as
// criaturas que as tabelas A13 podem sortear. Guarda só nomes, páginas e
// números de grupo, para o Mestre abrir o livro na página certa.
//
// Páginas impressas no rodapé do livro. No PDF, some 2 (p. 12 = PDF 14).

import '../enums/table_enums.dart';

/// Onde uma criatura está no Livro III e quantas aparecem.
///
/// A "Quantidade de Encontro" (LB3 p. 8) vem em dois números, X (Y): X é
/// quantos andam juntos quando encontrados vagando, os errantes; Y, entre
/// parênteses no livro, é quantos vivem no covil. X igual a 0 quer dizer
/// que a criatura não costuma vagar; Y igual a 0, que não costuma ter
/// covil. Multiplicadores ficam como "1d6x10".
class EntradaLb3 {
  /// Página impressa.
  final int pagina;

  /// Quantos aparecem vagando, o X da Quantidade de Encontro. Nulo nos
  /// grupos de humanos, que têm composição própria.
  final String? errantes;

  /// Quantos vivem no covil, o Y da Quantidade de Encontro.
  final String? covil;

  /// Nome da entrada no livro, quando a tabela usa outro nome para a
  /// mesma criatura (por exemplo "Dente-de-Sabre" é o "Tigre
  /// Dente-de-Sabre" da p. 19).
  final String? nomeNoLivro;

  const EntradaLb3(this.pagina, this.errantes, this.covil, {String? nome})
    : nomeNoLivro = nome;

  /// Grupos de humanos e semi-humanos (Apêndice VI), sem X (Y).
  const EntradaLb3.grupo(this.pagina, {String? nome})
    : errantes = null,
      covil = null,
      nomeNoLivro = nome;

  /// Entrada sem Quantidade de Encontro própria, como a abertura dos
  /// Dragões (p. 44).
  const EntradaLb3.semQuantidade(this.pagina, {String? nome})
    : errantes = null,
      covil = null,
      nomeNoLivro = nome;

  /// Referência curta, por exemplo "Livro III, p. 81".
  String get referencia => nomeNoLivro == null
      ? 'Livro III, p. $pagina'
      : 'Livro III, p. $pagina, $nomeNoLivro';

  /// Só a página, por exemplo "p. 81".
  String get paginaCurta => 'p. $pagina';

  /// A criatura costuma vagar (X maior que 0).
  bool get vaga => errantes != null && errantes != '0';

  /// A criatura costuma ter covil (Y maior que 0).
  bool get temCovil => covil != null && covil != '0';
}

/// Página do LB3 de cada criatura das tabelas A13 (sumário, pp. 4-5, e
/// cabeçalhos das entradas), com a Quantidade de Encontro da entrada.
/// Jovens e velhos estão na página do dragão; elementais menores e maiores,
/// na página do elemental. Essas variações ficam num quadro da mesma página
/// sem Quantidade de Encontro própria, por isso repetem a da entrada.
const Map<MonsterType, EntradaLb3> monstrosLb3 = {
  // Subterrâneo (A13.1)
  MonsterType.giantRat: EntradaLb3(150, '3d6', '3d10'),
  MonsterType.kobold: EntradaLb3(118, '4d4', '6d10'),
  MonsterType.pygmyFungus: EntradaLb3(85, '1d12', '3d10x10'),
  MonsterType.violetFungus: EntradaLb3(86, '1d8', '1d4'),
  MonsterType.drowElf: EntradaLb3(70, '2d6', '4d6'),
  MonsterType.bugbear: EntradaLb3(25, '2d4', '5d4'),
  MonsterType.otyugh: EntradaLb3(142, '1', '1d2'),
  MonsterType.youngBoneDragon: EntradaLb3(52, '1', '1'),
  MonsterType.derro: EntradaLb3(38, '2d4', '3d10'),
  MonsterType.grayOoze: EntradaLb3(128, '1', '1'),
  MonsterType.carrionWorm: EntradaLb3(172, '1d3', '1d3'),
  MonsterType.gelatinousCube: EntradaLb3(37, '1', '0'),
  MonsterType.boneDragon: EntradaLb3(52, '1', '1'),
  MonsterType.shriekerFungus: EntradaLb3(84, '1d8', '0'),
  MonsterType.ochreJelly: EntradaLb3(104, '1', '0'),
  MonsterType.rustMonster: EntradaLb3(134, '1d4', '1d4'),
  MonsterType.maceTail: EntradaLb3(120, '1', '1d2'),
  MonsterType.drider: EntradaLb3(63, '1d4', '2d4'),
  MonsterType.brainDevourer: EntradaLb3(40, '1d4', '4d4'),
  MonsterType.roper: EntradaLb3(153, '1d3', '0'),
  MonsterType.beholder: EntradaLb3(138, '1', '1'),
  MonsterType.oldBoneDragon: EntradaLb3(52, '1', '1'),
  MonsterType.troglodyte: EntradaLb3(167, '1d8', '5d8'),
  MonsterType.thoul: EntradaLb3(164, '1d6', '1d10'),

  // Planícies (A13.2)
  MonsterType.gnoll: EntradaLb3(95, '1d6', '3d6'),
  MonsterType.goblin: EntradaLb3(96, '2d4', '6d10'),
  MonsterType.lizardMan: EntradaLb3(112, '2d4', '6d6'),
  MonsterType.orc: EntradaLb3(141, '2d4', '1d6x10'),
  MonsterType.hellhound: EntradaLb3(28, '2d4', '2d4'),
  MonsterType.ogre: EntradaLb3(139, '1d6', '2d6'),
  MonsterType.youngBlueDragon: EntradaLb3(46, '1d4', '1d4'),
  MonsterType.blueDragon: EntradaLb3(46, '1d4', '1d4'),
  MonsterType.oldBlueDragon: EntradaLb3(46, '1d4', '1d4'),
  MonsterType.insectSwarm: EntradaLb3(71, '1', '1'),
  MonsterType.oniMage: EntradaLb3(140, '1d6', '0'),
  MonsterType.troll: EntradaLb3(168, '1d8', '1d8'),
  MonsterType.basilisk: EntradaLb3(23, '1d6', '1d6'),
  MonsterType.gorgon: EntradaLb3(103, '1d2', '1d4'),
  MonsterType.treant: EntradaLb3(166, '0', '1d8'),
  MonsterType.chimera: EntradaLb3(149, '1d2', '1d4'),
  MonsterType.bulette: EntradaLb3(26, '1d2', '1d2'),
  MonsterType.sphinx: EntradaLb3(73, '1d2', '1d4'),
  MonsterType.cyclops: EntradaLb3(33, '1', '1d4'),

  // Colinas (A13.3)
  MonsterType.drakold: EntradaLb3(62, '4d4', '3d10'),
  MonsterType.hobgoblin: EntradaLb3(110, '1d6', '4d6'),
  MonsterType.griffon: EntradaLb3(105, '0', '2d4'),
  MonsterType.youngGoldenDragon: EntradaLb3(54, '1d4', '1d4'),
  MonsterType.goldenDragon: EntradaLb3(54, '1d4', '1d4'),
  MonsterType.oldGoldenDragon: EntradaLb3(54, '1d4', '1d4'),
  MonsterType.werewolf: EntradaLb3(124, '1d6', '2d6'),
  MonsterType.cockatrice: EntradaLb3(35, '1d4', '1d8'),
  MonsterType.ettin: EntradaLb3(77, '1', '1d4'),
  MonsterType.hillGiant: EntradaLb3(90, '1d4', '2d4'),
  MonsterType.boneGolem: EntradaLb3(101, '1', '1'),
  MonsterType.deathKnight: EntradaLb3(29, '1', '1'),

  // Montanhas (A13.4)
  MonsterType.giantEagle: EntradaLb3(12, '0', '1d3'),
  MonsterType.youngRedDragon: EntradaLb3(60, '1d4', '1d4'),
  MonsterType.redDragon: EntradaLb3(60, '1d4', '1d4'),
  MonsterType.oldRedDragon: EntradaLb3(60, '1d4', '1d4'),
  MonsterType.refractoryBeast: EntradaLb3(81, '1d4', '1d4'),
  MonsterType.harpy: EntradaLb3(108, '1d6', '2d4'),
  MonsterType.manticore: EntradaLb3(129, '1d2', '1d4'),
  MonsterType.wyvern: EntradaLb3(177, '1d2', '1d6'),
  MonsterType.fireGiant: EntradaLb3(93, '1d2', '1d3'),

  // Pântanos (A13.5)
  MonsterType.stirge: EntradaLb3(161, '1d10', '3d12'),
  MonsterType.sibilant: EntradaLb3(159, '1d4', '2d10'),
  MonsterType.lizardGiant: EntradaLb3(119, '1d4', '1d8'),
  MonsterType.hydra: EntradaLb3(109, '1', '1'),
  MonsterType.youngBlackDragon: EntradaLb3(56, '1d4', '1d4'),
  MonsterType.blackDragon: EntradaLb3(56, '1d4', '1d4'),
  MonsterType.oldBlackDragon: EntradaLb3(56, '1d4', '1d4'),
  MonsterType.giantViper: EntradaLb3(174, '1', '1d4'),
  MonsterType.medusa: EntradaLb3(130, '1d3', '1d4'),
  MonsterType.fleshGolem: EntradaLb3(97, '1', '1'),
  MonsterType.witch: EntradaLb3(24, '0', '1'),
  MonsterType.blackNaga: EntradaLb3(136, '1d2', '1d4'),
  MonsterType.willOWisp: EntradaLb3(83, '1', '1d3'),

  // Geleiras (A13.6)
  MonsterType.iceGolem: EntradaLb3(99, '1', '1'),
  MonsterType.youngWhiteDragon: EntradaLb3(48, '1d4', '1d4'),
  MonsterType.whiteDragon: EntradaLb3(48, '1d4', '1d4'),
  MonsterType.oldWhiteDragon: EntradaLb3(48, '1d4', '1d4'),
  MonsterType.werebear: EntradaLb3(126, '1d4', '1d4'),
  MonsterType.iceGiant: EntradaLb3(94, '1d2', '1d4'),
  MonsterType.remorhaz: EntradaLb3(151, '1', '1d3'),

  // Desertos (A13.7)
  MonsterType.mummy: EntradaLb3(135, '1d4', '1d12'),
  MonsterType.camouflagedSpiderGiant: EntradaLb3(114, '1d4', '1d4'),
  MonsterType.scarletWorm: EntradaLb3(173, '1d2', '1d4'),
  MonsterType.stoneGolem: EntradaLb3(102, '1', '1'),

  // Florestas (A13.8)
  MonsterType.hunterSpiderGiant: EntradaLb3(
    114,
    '1d3',
    '1d3',
    nome: 'Aranha Caçadora',
  ),
  MonsterType.youngGreenDragon: EntradaLb3(58, '1d4', '1d4'),
  MonsterType.greenDragon: EntradaLb3(58, '1d4', '1d4'),
  MonsterType.oldGreenDragon: EntradaLb3(58, '1d4', '1d4'),
  MonsterType.owlbear: EntradaLb3(169, '1d4', '1d4'),
  MonsterType.cursedTree: EntradaLb3(21, '0', '1'),
  MonsterType.deadlyVine: EntradaLb3(175, '0', '1'),
  MonsterType.worg: EntradaLb3(176, '1d4', '2d4'),

  // Qualquer Habitat (A13.9)
  MonsterType.youngShadowDragon: EntradaLb3(50, '1', '1'),
  MonsterType.shadowDragon: EntradaLb3(50, '1', '1'),
  MonsterType.oldShadowDragon: EntradaLb3(50, '1', '1'),
  MonsterType.wereRat: EntradaLb3(125, '1d8', '2d8'),
  MonsterType.gargoyle: EntradaLb3(87, '1d6', '2d4'),
  MonsterType.wereBoar: EntradaLb3(123, '1d4', '2d4'),
  MonsterType.zombie: EntradaLb3(178, '2d4', '4d6'),
  MonsterType.ghost: EntradaLb3(78, '1', '1'),
  MonsterType.ghoul: EntradaLb3(89, '1d6', '2d8'),
  MonsterType.wereCat: EntradaLb3(122, '1d4', '2d4'),
  MonsterType.inhumano: EntradaLb3(116, '1d6', '1d8'),
  MonsterType.apparition: EntradaLb3(20, '1d4', '1d6'),
  MonsterType.stormGiant: EntradaLb3(92, '1', '1d3'),
  MonsterType.shadow: EntradaLb3(160, '1d8', '1d12'),
  MonsterType.specter: EntradaLb3(74, '1d4', '1d8'),
  MonsterType.ironGolem: EntradaLb3(98, '1', '1'),
  MonsterType.homunculus: EntradaLb3(113, '1', '1'),
  MonsterType.lich: EntradaLb3(127, '1', '1'),
  MonsterType.woodGolem: EntradaLb3(100, '1', '1'),
  MonsterType.banshee: EntradaLb3(22, '1', '1'),
  MonsterType.annihilationSphere: EntradaLb3(72, '1', '1'),

  // Extraplanar (A13.10)
  MonsterType.imp: EntradaLb3(41, '1', '1'),
  MonsterType.traag: EntradaLb3(165, '1', '0'),
  MonsterType.waterElementalLesser: EntradaLb3(66, '1', '1'),
  MonsterType.waterElemental: EntradaLb3(66, '1', '1'),
  MonsterType.waterElementalGreater: EntradaLb3(66, '1', '1'),
  MonsterType.earthElementalLesser: EntradaLb3(67, '1', '1'),
  MonsterType.earthElemental: EntradaLb3(67, '1', '1'),
  MonsterType.earthElementalGreater: EntradaLb3(67, '1', '1'),
  MonsterType.airElementalLesser: EntradaLb3(68, '1', '1'),
  MonsterType.airElemental: EntradaLb3(68, '1', '1'),
  MonsterType.airElementalGreater: EntradaLb3(68, '1', '1'),
  MonsterType.fireElementalLesser: EntradaLb3(69, '1', '1'),
  MonsterType.fireElemental: EntradaLb3(69, '1', '1'),
  MonsterType.fireElementalGreater: EntradaLb3(69, '1', '1'),
  MonsterType.doppelganger: EntradaLb3(43, '1d6', '1d6'),
  MonsterType.slenderMan: EntradaLb3(111, '1', '0'),
  MonsterType.invisibleHunter: EntradaLb3(27, '1', '1'),
  MonsterType.flyingPolyp: EntradaLb3(145, '1', '0'),
  MonsterType.efreeti: EntradaLb3(65, '1', '1'),
  MonsterType.genie: EntradaLb3(88, '1', '1'),
  MonsterType.shoggoth: EntradaLb3(158, '1', '1'),
  MonsterType.cerberus: EntradaLb3(32, '1', '1'),

  // Humanos e Semi-Humanos (A13.11), Apêndice VI, pp. 180-191
  MonsterType.noviceAdventurers: EntradaLb3.grupo(180),
  MonsterType.experiencedAdventurers: EntradaLb3.grupo(181),
  MonsterType.dwarves: EntradaLb3.grupo(182),
  MonsterType.bandits: EntradaLb3.grupo(183),
  MonsterType.berserkers: EntradaLb3.grupo(183),
  MonsterType.merchants: EntradaLb3.grupo(184),
  MonsterType.cultists: EntradaLb3.grupo(184),
  MonsterType.elves: EntradaLb3.grupo(185),
  MonsterType.fanatics: EntradaLb3.grupo(185),
  MonsterType.gnomes: EntradaLb3.grupo(186),
  MonsterType.halflings: EntradaLb3.grupo(186),
  MonsterType.commonMen: EntradaLb3.grupo(187),
  MonsterType.caveMen: EntradaLb3.grupo(187),
  MonsterType.mercenaries: EntradaLb3.grupo(188),
  MonsterType.nobles: EntradaLb3.grupo(189),
  MonsterType.nomads: EntradaLb3.grupo(189),
  MonsterType.patrols: EntradaLb3.grupo(190, nome: 'Patrulhas/Milícia'),

  // Animais (A13.12), pp. 14-19, e Insetos Gigantes, pp. 114-115
  MonsterType.eagle: EntradaLb3(15, '0', '1d6'),
  MonsterType.buffalo: EntradaLb3(15, '0', '3d10'),
  MonsterType.camel: EntradaLb3(15, '0', '2d4'),
  MonsterType.carcaju: EntradaLb3(16, '0', '1d4'),
  MonsterType.cobraConstrictor: EntradaLb3(16, '1d6', '1d6'),
  MonsterType.cobraSpitter: EntradaLb3(16, '1d4', '1d4'),
  MonsterType.cobraVenomous: EntradaLb3(16, '1d3', '1d3'),
  MonsterType.crocodile: EntradaLb3(17, '0', '1d8'),
  MonsterType.elephant: EntradaLb3(17, '0', '1d20'),
  MonsterType.hyena: EntradaLb3(17, '1d4', '2d4'),
  MonsterType.boar: EntradaLb3(17, '1d6', '1d6'),
  MonsterType.lion: EntradaLb3(17, '1d4', '1d8'),
  MonsterType.wolf: EntradaLb3(17, '2d6', '3d6'),
  MonsterType.mammoth: EntradaLb3(18, '0', '1d8'),
  MonsterType.bat: EntradaLb3(18, '1d100', '1d100'),
  MonsterType.vampireBat: EntradaLb3(18, '1d10', '1d10'),
  MonsterType.puma: EntradaLb3(18, '1d4', '1d4'),
  MonsterType.fox: EntradaLb3(19, '1d4', '2d4'),
  MonsterType.rat: EntradaLb3(19, '5d10', '2d10'),
  MonsterType.rhinoceros: EntradaLb3(19, '0', '1d12'),
  MonsterType.sabertooth: EntradaLb3(
    19,
    '1',
    '1d3',
    nome: 'Tigre Dente-de-Sabre',
  ),
  MonsterType.bear: EntradaLb3(19, '1', '1d4'),
  MonsterType.bearBlack: EntradaLb3(19, '1d4', '1d4'),
  MonsterType.bearPolar: EntradaLb3(19, '1', '1d2'),
  MonsterType.blackSpiderGiant: EntradaLb3(114, '1d4', '1d4'),
  MonsterType.centipedeGiant: EntradaLb3(115, '1d4', '2d4'),
  MonsterType.fireBeetleGiant: EntradaLb3(115, '1d8', '2d6'),
  MonsterType.antGiant: EntradaLb3(115, '2d4', '4d6'),
  MonsterType.flyGiant: EntradaLb3(115, '1d6', '2d6'),
  MonsterType.scorpionGiant: EntradaLb3(115, '1d6', '1d6'),
};

/// Criaturas que outros geradores citam pelo nome e que as tabelas A13 não
/// sorteiam: ocupantes da Tabela 9.1, guardiões e covis dos Ermos,
/// encontros do Solo Dragon. Plurais e grafias dos outros livros apontam
/// para a mesma entrada. O Necromante da Tabela 9.1 não tem entrada no
/// LB3.
const Map<String, EntradaLb3> _outrosNomes = {
  'Esqueleto': EntradaLb3(76, '3d4', '3d10'),
  // "Dragão" sem cor: a abertura do capítulo, com uma página por cor.
  'Dragão': EntradaLb3.semQuantidade(44, nome: 'Dragões'),
  // Guardiões e covis do Guia de Campanha: Ermos.
  'Gigante da Montanha': EntradaLb3(91, '1d2', '1d3'),
  'Vampiro': EntradaLb3(170, '1d4', '1d6'),
  'Pudim Negro': EntradaLb3(148, '1', '0'),
  'Pégaso': EntradaLb3(143, '0', '1d12'),
  'Sahuagin': EntradaLb3(154, '2d4', '2d4x10'),
  'Sapo Gigante': EntradaLb3(156, '1d4', '1d6'),
  'Abelha Assassina': EntradaLb3(114, '1d6', '5d6'),
  'Besouro Bombardeiro Gigante': EntradaLb3(115, '1d6', '2d4'),
  'Homem das Cavernas': EntradaLb3.grupo(187),
  'Vespa Gigante': EntradaLb3(115, '1d4', '2d4'),
  // Acampamentos: o LB3 diz que os Nômades muitas vezes são chamados de
  // Bárbaros (p. 189), e a tribo deles tem os mesmos 3d10x10.
  'Bárbaros': EntradaLb3.grupo(189, nome: 'Nômades'),
  'Patrulha': EntradaLb3.grupo(190, nome: 'Patrulhas/Milícia'),
  // Solo Dragon.
  'Minotauro': EntradaLb3(133, '1d6', '1d8'),
};

/// Plurais e outras grafias que os geradores escrevem, apontando para o
/// nome do índice. A Tabela 9.1 do Livro I usa os nomes no plural.
const Map<String, String> _plurais = {
  'Trolls': 'Troll',
  'Orcs': 'Orc',
  'Esqueletos': 'Esqueleto',
  'Goblins': 'Goblin',
  'Bugbears': 'Bugbear',
  'Ogros': 'Ogro',
  'Kobolds': 'Kobold',
  'Zumbis': 'Zumbi',
  'Ratos Gigantes': 'Rato Gigante',
  'Fungos Pigmeu': 'Fungo Pigmeu',
  'Fungos Pigmeus': 'Fungo Pigmeu',
  'Homens Lagartos': 'Homem Lagarto',
  'Homens Lagarto': 'Homem Lagarto',
  'Homem-Lagarto': 'Homem Lagarto',
  'Cultista': 'Cultistas',
  'Dragões': 'Dragão',
  'Aranhas Negras Gigantes': 'Aranha Negra Gigante',
  'Aranhas Caçadoras Gigantes': 'Aranha Caçadora Gigante',
  'Aranhas Camufladoras Gigantes': 'Aranha Camufladora Gigante',
  'Ursos Pardos': 'Urso Pardo',
  'Ursos-Corujas': 'Urso-Coruja',
  'Ettins': 'Ettin',
  'Centopeias Gigantes': 'Centopeia Gigante',
  'Escorpiões Gigantes': 'Escorpião Gigante',
  'Víboras Gigantes': 'Víbora Gigante',
  'Lagartos Gigantes': 'Lagarto Gigante',
  'Besouros de Fogo Gigantes': 'Besouro de Fogo Gigante',
  'Besouros Bombardeiros Gigantes': 'Besouro Bombardeiro Gigante',
  'Sapos Gigantes': 'Sapo Gigante',
  'Formigas Gigantes': 'Formiga Gigante',
  'Moscas Gigantes': 'Mosca Gigante',
  'Vespas Gigantes': 'Vespa Gigante',
  'Stirges': 'Stirge',
  'Abelhas Assassinas': 'Abelha Assassina',
  'Águias Gigantes': 'Águia Gigante',
  'Pégasos': 'Pégaso',
  'Wyverns': 'Wyvern',
  'Grifos': 'Grifo',
  'Harpias': 'Harpia',
  'Mantícoras': 'Mantícora',
  'Hobgoblins': 'Hobgoblin',
  'Drakolds': 'Drakold',
  'Sahuagins': 'Sahuagin',
  'Gnolls': 'Gnoll',
  'Sibilantes': 'Sibilante',
  'Trogloditas': 'Troglodita',
};

String _chave(String nome) => nome.trim().toLowerCase();

/// Índice por nome, sem diferença de maiúsculas: os nomes das tabelas A13,
/// os de [_outrosNomes] e os plurais de [_plurais].
final Map<String, EntradaLb3> _porNome = () {
  final m = <String, EntradaLb3>{
    for (final e in monstrosLb3.entries) _chave(e.key.description): e.value,
    for (final e in _outrosNomes.entries) _chave(e.key): e.value,
  };
  for (final e in _plurais.entries) {
    m[_chave(e.key)] = m[_chave(e.value)]!;
  }
  return m;
}();

/// Entrada do LB3 para um nome de criatura como os geradores escrevem,
/// por exemplo "Orcs", "Gigante da Montanha" ou "Urso-Coruja". Nulo quando
/// o livro não tem a criatura.
EntradaLb3? entradaLb3(String nome) => _porNome[_chave(nome)];

/// Os nomes do índice, do mais longo ao mais curto, numa expressão que só
/// casa palavras inteiras ("Lobo" não casa dentro de "Homem-Lobo").
final RegExp _nomesNoTexto = () {
  final nomes = [
    ...monstrosLb3.keys.map((m) => m.description),
    ..._outrosNomes.keys,
    ..._plurais.keys,
  ]..sort((a, b) => b.length.compareTo(a.length));
  final alternativas = nomes.map(RegExp.escape).join('|');
  return RegExp(
    '(?<![\\p{L}-])($alternativas)(?![\\p{L}-])',
    caseSensitive: false,
    unicode: true,
  );
}();

/// Criaturas do LB3 citadas em [texto], na ordem em que aparecem e sem
/// repetir a mesma entrada. Cada uma vem com o nome como está no texto.
List<(String, EntradaLb3)> criaturasLb3NoTexto(String texto) {
  final achadas = <(String, EntradaLb3)>[];
  for (final m in _nomesNoTexto.allMatches(texto)) {
    final nome = m[1]!;
    final entrada = entradaLb3(nome);
    if (entrada == null) continue;
    if (achadas.any((a) => identical(a.$2, entrada))) continue;
    achadas.add((nome, entrada));
  }
  return achadas;
}

/// Linha "Ficha" para as criaturas citadas em [textos]: "Livro III, p. 77"
/// quando há uma só, "Livro III, Orcs na p. 141 e Ogros na p. 139" quando
/// há várias. Nulo quando nenhuma está no livro.
String? fichaLb3(Iterable<String> textos) {
  final achadas = <(String, EntradaLb3)>[];
  for (final t in textos) {
    for (final a in criaturasLb3NoTexto(t)) {
      if (achadas.any((b) => identical(b.$2, a.$2))) continue;
      achadas.add(a);
    }
  }
  if (achadas.isEmpty) return null;
  if (achadas.length == 1) return achadas.single.$2.referencia;
  final partes = [for (final (nome, e) in achadas) '$nome na ${e.paginaCurta}'];
  final ultima = partes.removeLast();
  return 'Livro III, ${partes.join(', ')} e $ultima';
}

/// Uma parte de um grupo de humanos: quem vem e quantos.
class ParteDoGrupo {
  final String nome;

  /// Quantidade como no livro: "2d4", "1", "4d6+10" ou "1d6+1x10", que é
  /// (1d6+1) × 10.
  final String quantidade;

  /// Chance em 1d6 de a parte estar presente. Zero = sempre está.
  final int chance;

  const ParteDoGrupo(this.nome, this.quantidade, {this.chance = 0});
}

/// "A cada N, um deles será ...". Se [adicional] for falso, a variação sai
/// de dentro da primeira parte do grupo; se for verdadeiro, vem a mais e é
/// contada sobre o grupo inteiro. [plural] é o nome quando vem mais de um.
///
/// Um [lider] vem sempre, ao menos 1, mesmo quando o grupo pequeno não
/// chega a N: decisão do app, porque pela conta literal o Líder de Elfos,
/// Anões e outros nunca apareceria no grupo da estrada. Com [aventureiro],
/// há 1-2 chances em 1d6 de esse aventureiro liderar no lugar do Líder
/// (Liderança, LB3 pp. 182, 185 e 186).
class VariacaoDoGrupo {
  final int aCada;
  final String nome;
  final String plural;
  final bool adicional;
  final bool lider;
  final String? aventureiro;

  const VariacaoDoGrupo(
    this.aCada,
    this.nome,
    this.plural, {
    this.adicional = false,
    this.lider = false,
    this.aventureiro,
  });
}

/// Composição de um grupo da Tabela A13.11 pelo LB3, Apêndice VI. Usa o
/// grupo pequeno, o que se cruza na estrada; o acampamento fica anotado.
class GrupoLb3 {
  final int pagina;
  final List<ParteDoGrupo> partes;
  final List<VariacaoDoGrupo> variacoes;

  /// Tabela A6.1 (p. 181): membros por resultado de 1d6, para grupos de
  /// aventureiros.
  final List<int>? membrosPorD6;

  /// Tamanho do grupo maior (acampamento, comunidade ou tribo).
  final String? acampamento;

  const GrupoLb3(
    this.pagina,
    this.partes, {
    this.variacoes = const [],
    this.membrosPorD6,
    this.acampamento,
  });
}

/// Grupos da Tabela A13.11 (LB3, Apêndice VI, pp. 180-191).
const Map<MonsterType, GrupoLb3> gruposLb3 = {
  // p. 184: 2d4 cultistas, 1 a cada 4 é Adepto, sempre 1 Sacerdote.
  MonsterType.cultists: GrupoLb3(
    184,
    [ParteDoGrupo('Cultistas', '2d4'), ParteDoGrupo('Cultista Sacerdote', '1')],
    variacoes: [VariacaoDoGrupo(4, 'Cultista Adepto', 'Cultistas Adeptos')],
  ),
  // p. 181, Tabela A6.1: 2, 3, 3, 4, 4, 5 membros de 1º a 3º nível.
  MonsterType.noviceAdventurers: GrupoLb3(
    181,
    [ParteDoGrupo('Aventureiros de 1º a 3º nível', '1d6')],
    membrosPorD6: [2, 3, 3, 4, 4, 5],
  ),
  // p. 181, Tabela A6.1: 3, 4, 4, 5, 5, 6 membros de 4º a 10º nível.
  MonsterType.experiencedAdventurers: GrupoLb3(
    181,
    [ParteDoGrupo('Aventureiros de 4º a 10º nível', '1d6')],
    membrosPorD6: [3, 4, 4, 5, 5, 6],
  ),
  // p. 188: 2d6 soldados (1 a cada 5 é Sargento), 2d6 arqueiros, 1d6
  // besteiros, 1d6 piqueiros, 1d6 cavaleiros leves; a cada 20 homens, mais
  // um Cavaleiro de Guerra.
  MonsterType.mercenaries: GrupoLb3(
    188,
    [
      ParteDoGrupo('Soldados', '2d6'),
      ParteDoGrupo('Arqueiros', '2d6'),
      ParteDoGrupo('Besteiros', '1d6'),
      ParteDoGrupo('Piqueiros', '1d6'),
      ParteDoGrupo('Cavaleiros Leves', '1d6'),
    ],
    variacoes: [
      VariacaoDoGrupo(
        5,
        'Soldado Pesado, Sargento',
        'Soldados Pesados, Sargentos',
      ),
      VariacaoDoGrupo(
        20,
        'Cavaleiro de Guerra',
        'Cavaleiros de Guerra',
        adicional: true,
      ),
    ],
  ),
  // p. 190: 2d6 guardas, sempre um Chefe da Guarda, 1-2 em 1d6 de o
  // Capitão da Guarda estar junto.
  MonsterType.patrols: GrupoLb3(190, [
    ParteDoGrupo('Guardas', '2d6'),
    ParteDoGrupo('Chefe da Guarda', '1'),
    ParteDoGrupo('Capitão da Guarda', '1', chance: 2),
  ]),
  // p. 187: 2d4; a cada 15 uma Criança, a cada 25 um Idoso.
  MonsterType.commonMen: GrupoLb3(
    187,
    [ParteDoGrupo('Homens Comuns', '2d4')],
    variacoes: [
      VariacaoDoGrupo(15, 'Criança', 'Crianças'),
      VariacaoDoGrupo(25, 'Idoso', 'Idosos'),
    ],
  ),
  // p. 184: caravana de 4d6+10; a cada 4 mercadores, um Guarda-Costas;
  // sempre um Chefe da Guarda.
  MonsterType.merchants: GrupoLb3(
    184,
    [
      ParteDoGrupo('Mercadores', '4d6+10'),
      ParteDoGrupo('Chefe da Guarda', '1'),
    ],
    variacoes: [VariacaoDoGrupo(4, 'Guarda-Costas', 'Guarda-Costas')],
  ),
  // p. 183: bando de 2d4, um Bandido Campeão a cada 5; comunidade de
  // 2d10+10.
  MonsterType.bandits: GrupoLb3(
    183,
    [ParteDoGrupo('Bandidos', '2d4')],
    variacoes: [VariacaoDoGrupo(5, 'Bandido Campeão', 'Bandidos Campeões')],
    acampamento: '2d10+10',
  ),
  // p. 189: 1d3 nobres, 2d4 soldados leves, 1d4 cavaleiros leves e um
  // Cavaleiro de Guerra no comando.
  MonsterType.nobles: GrupoLb3(189, [
    ParteDoGrupo('Nobres', '1d3'),
    ParteDoGrupo('Soldados Leves', '2d4'),
    ParteDoGrupo('Cavaleiros Leves', '1d4'),
    ParteDoGrupo('Cavaleiro de Guerra', '1'),
  ]),
  // p. 189: 2d4 caçadores; tribo de 3d10 × 10.
  MonsterType.nomads: GrupoLb3(189, [
    ParteDoGrupo('Nômades Caçadores', '2d4'),
  ], acampamento: '3d10x10'),
  // p. 187: 2d4 caçadores liderados por um Campeão; tribo de 3d10 × 10.
  MonsterType.caveMen: GrupoLb3(187, [
    ParteDoGrupo('Homens das Cavernas', '2d4'),
    ParteDoGrupo('Homem das Cavernas Campeão', '1'),
  ], acampamento: '3d10x10'),
  // p. 186: 2d4, a cada 15 um Líder; acampamento de 2d12.
  MonsterType.halflings: GrupoLb3(
    186,
    [ParteDoGrupo('Halflings', '2d4')],
    variacoes: [
      VariacaoDoGrupo(
        15,
        'Halfling Líder',
        'Halflings Líderes',
        lider: true,
        aventureiro: 'Halfling Aventureiro',
      ),
    ],
    acampamento: '2d12',
  ),
  // p. 185: 2d4, a cada 15 um Líder; acampamento de 2d12.
  MonsterType.elves: GrupoLb3(
    185,
    [ParteDoGrupo('Elfos', '2d4')],
    variacoes: [
      VariacaoDoGrupo(
        15,
        'Elfo Líder',
        'Elfos Líderes',
        lider: true,
        aventureiro: 'Elfo Aventureiro de 3º nível',
      ),
    ],
    acampamento: '2d12',
  ),
  // p. 185: comunidade de (1d6+1) × 10, sempre com um Fanático Líder.
  MonsterType.fanatics: GrupoLb3(185, [
    ParteDoGrupo('Fanáticos', '1d6+1x10'),
    ParteDoGrupo('Fanático Líder', '1'),
  ]),
  // p. 183: 3d6, a cada 20 um Líder.
  MonsterType.berserkers: GrupoLb3(
    183,
    [ParteDoGrupo('Berserkers', '3d6')],
    variacoes: [
      VariacaoDoGrupo(20, 'Berserker Líder', 'Berserkers Líderes', lider: true),
    ],
  ),
  // p. 182: 1d6, a cada 20 um Líder; acampamento de 5d8.
  MonsterType.dwarves: GrupoLb3(
    182,
    [ParteDoGrupo('Anões', '1d6')],
    variacoes: [
      VariacaoDoGrupo(
        20,
        'Anão Líder',
        'Anões Líderes',
        lider: true,
        aventureiro: 'Anão Aventureiro de 3º nível',
      ),
    ],
    acampamento: '5d8',
  ),
  // p. 186: 1d6, a cada 20 um Líder; acampamento de 5d8.
  MonsterType.gnomes: GrupoLb3(
    186,
    [ParteDoGrupo('Gnomos', '1d6')],
    variacoes: [
      VariacaoDoGrupo(20, 'Gnomo Líder', 'Gnomos Líderes', lider: true),
    ],
    acampamento: '5d8',
  ),
};
