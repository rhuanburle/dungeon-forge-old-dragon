// data/monstros_lb3.dart
//
// Índice do OD2 Livro III – Monstros & Inimigos (LB3, Buró, 2023) para as
// criaturas que as tabelas A13 podem sortear. Guarda só nomes, páginas e
// números de grupo, para o Mestre abrir o livro na página certa.
//
// Páginas impressas no rodapé do livro. No PDF, some 2 (p. 12 = PDF 14).

import '../enums/table_enums.dart';

/// Onde uma criatura está no Livro III.
class EntradaLb3 {
  /// Página impressa.
  final int pagina;

  /// Nome da entrada no livro, quando a tabela A13 usa outro nome para a
  /// mesma criatura (por exemplo "Dente-de-Sabre" é o "Tigre
  /// Dente-de-Sabre" da p. 19).
  final String? nomeNoLivro;

  const EntradaLb3(this.pagina, [this.nomeNoLivro]);

  /// Referência curta, por exemplo "Livro III, p. 81".
  String get referencia => nomeNoLivro == null
      ? 'Livro III, p. $pagina'
      : 'Livro III, p. $pagina, $nomeNoLivro';
}

/// Página do LB3 de cada criatura das tabelas A13 (sumário, pp. 4-5, e
/// cabeçalhos das entradas). Jovens e velhos estão na página do dragão;
/// elementais menores e maiores, na página do elemental.
const Map<MonsterType, EntradaLb3> monstrosLb3 = {
  // Subterrâneo (A13.1)
  MonsterType.giantRat: EntradaLb3(150),
  MonsterType.kobold: EntradaLb3(118),
  MonsterType.pygmyFungus: EntradaLb3(85),
  MonsterType.violetFungus: EntradaLb3(86),
  MonsterType.drowElf: EntradaLb3(70),
  MonsterType.bugbear: EntradaLb3(25),
  MonsterType.otyugh: EntradaLb3(142),
  MonsterType.youngBoneDragon: EntradaLb3(52),
  MonsterType.derro: EntradaLb3(38),
  MonsterType.grayOoze: EntradaLb3(128),
  MonsterType.carrionWorm: EntradaLb3(172),
  MonsterType.gelatinousCube: EntradaLb3(37),
  MonsterType.boneDragon: EntradaLb3(52),
  MonsterType.shriekerFungus: EntradaLb3(84),
  MonsterType.ochreJelly: EntradaLb3(104),
  MonsterType.rustMonster: EntradaLb3(134),
  MonsterType.maceTail: EntradaLb3(120),
  MonsterType.drider: EntradaLb3(63),
  MonsterType.brainDevourer: EntradaLb3(40),
  MonsterType.roper: EntradaLb3(153),
  MonsterType.beholder: EntradaLb3(138),
  MonsterType.oldBoneDragon: EntradaLb3(52),
  MonsterType.troglodyte: EntradaLb3(167),
  MonsterType.thoul: EntradaLb3(164),

  // Planícies (A13.2)
  MonsterType.gnoll: EntradaLb3(95),
  MonsterType.goblin: EntradaLb3(96),
  MonsterType.lizardMan: EntradaLb3(112),
  MonsterType.orc: EntradaLb3(141),
  MonsterType.hellhound: EntradaLb3(28),
  MonsterType.ogre: EntradaLb3(139),
  MonsterType.youngBlueDragon: EntradaLb3(46),
  MonsterType.blueDragon: EntradaLb3(46),
  MonsterType.oldBlueDragon: EntradaLb3(46),
  MonsterType.insectSwarm: EntradaLb3(71),
  MonsterType.oniMage: EntradaLb3(140),
  MonsterType.troll: EntradaLb3(168),
  MonsterType.basilisk: EntradaLb3(23),
  MonsterType.gorgon: EntradaLb3(103),
  MonsterType.treant: EntradaLb3(166),
  MonsterType.chimera: EntradaLb3(149),
  MonsterType.bulette: EntradaLb3(26),
  MonsterType.sphinx: EntradaLb3(73),
  MonsterType.cyclops: EntradaLb3(33),

  // Colinas (A13.3)
  MonsterType.drakold: EntradaLb3(62),
  MonsterType.hobgoblin: EntradaLb3(110),
  MonsterType.griffon: EntradaLb3(105),
  MonsterType.youngGoldenDragon: EntradaLb3(54),
  MonsterType.goldenDragon: EntradaLb3(54),
  MonsterType.oldGoldenDragon: EntradaLb3(54),
  MonsterType.werewolf: EntradaLb3(124),
  MonsterType.cockatrice: EntradaLb3(35),
  MonsterType.ettin: EntradaLb3(77),
  MonsterType.hillGiant: EntradaLb3(90),
  MonsterType.boneGolem: EntradaLb3(101),
  MonsterType.deathKnight: EntradaLb3(29),

  // Montanhas (A13.4)
  MonsterType.giantEagle: EntradaLb3(12),
  MonsterType.youngRedDragon: EntradaLb3(60),
  MonsterType.redDragon: EntradaLb3(60),
  MonsterType.oldRedDragon: EntradaLb3(60),
  MonsterType.refractoryBeast: EntradaLb3(81),
  MonsterType.harpy: EntradaLb3(108),
  MonsterType.manticore: EntradaLb3(129),
  MonsterType.wyvern: EntradaLb3(177),
  MonsterType.fireGiant: EntradaLb3(93),

  // Pântanos (A13.5)
  MonsterType.stirge: EntradaLb3(161),
  MonsterType.sibilant: EntradaLb3(159),
  MonsterType.lizardGiant: EntradaLb3(119),
  MonsterType.hydra: EntradaLb3(109),
  MonsterType.youngBlackDragon: EntradaLb3(56),
  MonsterType.blackDragon: EntradaLb3(56),
  MonsterType.oldBlackDragon: EntradaLb3(56),
  MonsterType.giantViper: EntradaLb3(174),
  MonsterType.medusa: EntradaLb3(130),
  MonsterType.fleshGolem: EntradaLb3(97),
  MonsterType.witch: EntradaLb3(24),
  MonsterType.blackNaga: EntradaLb3(136),
  MonsterType.willOWisp: EntradaLb3(83),

  // Geleiras (A13.6)
  MonsterType.iceGolem: EntradaLb3(99),
  MonsterType.youngWhiteDragon: EntradaLb3(48),
  MonsterType.whiteDragon: EntradaLb3(48),
  MonsterType.oldWhiteDragon: EntradaLb3(48),
  MonsterType.werebear: EntradaLb3(126),
  MonsterType.iceGiant: EntradaLb3(94),
  MonsterType.remorhaz: EntradaLb3(151),

  // Desertos (A13.7)
  MonsterType.mummy: EntradaLb3(135),
  MonsterType.camouflagedSpiderGiant: EntradaLb3(114),
  MonsterType.scarletWorm: EntradaLb3(173),
  MonsterType.stoneGolem: EntradaLb3(102),

  // Florestas (A13.8)
  MonsterType.hunterSpiderGiant: EntradaLb3(114, 'Aranha Caçadora'),
  MonsterType.youngGreenDragon: EntradaLb3(58),
  MonsterType.greenDragon: EntradaLb3(58),
  MonsterType.oldGreenDragon: EntradaLb3(58),
  MonsterType.owlbear: EntradaLb3(169),
  MonsterType.cursedTree: EntradaLb3(21),
  MonsterType.deadlyVine: EntradaLb3(175),
  MonsterType.worg: EntradaLb3(176),

  // Qualquer Habitat (A13.9)
  MonsterType.youngShadowDragon: EntradaLb3(50),
  MonsterType.shadowDragon: EntradaLb3(50),
  MonsterType.oldShadowDragon: EntradaLb3(50),
  MonsterType.wereRat: EntradaLb3(125),
  MonsterType.gargoyle: EntradaLb3(87),
  MonsterType.wereBoar: EntradaLb3(123),
  MonsterType.zombie: EntradaLb3(178),
  MonsterType.ghost: EntradaLb3(78),
  MonsterType.ghoul: EntradaLb3(89),
  MonsterType.wereCat: EntradaLb3(122),
  MonsterType.inhumano: EntradaLb3(116),
  MonsterType.apparition: EntradaLb3(20),
  MonsterType.stormGiant: EntradaLb3(92),
  MonsterType.shadow: EntradaLb3(160),
  MonsterType.specter: EntradaLb3(74),
  MonsterType.ironGolem: EntradaLb3(98),
  MonsterType.homunculus: EntradaLb3(113),
  MonsterType.lich: EntradaLb3(127),
  MonsterType.woodGolem: EntradaLb3(100),
  MonsterType.banshee: EntradaLb3(22),
  MonsterType.annihilationSphere: EntradaLb3(72),

  // Extraplanar (A13.10)
  MonsterType.imp: EntradaLb3(41),
  MonsterType.traag: EntradaLb3(165),
  MonsterType.waterElementalLesser: EntradaLb3(66),
  MonsterType.waterElemental: EntradaLb3(66),
  MonsterType.waterElementalGreater: EntradaLb3(66),
  MonsterType.earthElementalLesser: EntradaLb3(67),
  MonsterType.earthElemental: EntradaLb3(67),
  MonsterType.earthElementalGreater: EntradaLb3(67),
  MonsterType.airElementalLesser: EntradaLb3(68),
  MonsterType.airElemental: EntradaLb3(68),
  MonsterType.airElementalGreater: EntradaLb3(68),
  MonsterType.fireElementalLesser: EntradaLb3(69),
  MonsterType.fireElemental: EntradaLb3(69),
  MonsterType.fireElementalGreater: EntradaLb3(69),
  MonsterType.doppelganger: EntradaLb3(43),
  MonsterType.slenderMan: EntradaLb3(111),
  MonsterType.invisibleHunter: EntradaLb3(27),
  MonsterType.flyingPolyp: EntradaLb3(145),
  MonsterType.efreeti: EntradaLb3(65),
  MonsterType.genie: EntradaLb3(88),
  MonsterType.shoggoth: EntradaLb3(158),
  MonsterType.cerberus: EntradaLb3(32),

  // Humanos e Semi-Humanos (A13.11), Apêndice VI, pp. 180-191
  MonsterType.noviceAdventurers: EntradaLb3(180),
  MonsterType.experiencedAdventurers: EntradaLb3(181),
  MonsterType.dwarves: EntradaLb3(182),
  MonsterType.bandits: EntradaLb3(183),
  MonsterType.berserkers: EntradaLb3(183),
  MonsterType.merchants: EntradaLb3(184),
  MonsterType.cultists: EntradaLb3(184),
  MonsterType.elves: EntradaLb3(185),
  MonsterType.fanatics: EntradaLb3(185),
  MonsterType.gnomes: EntradaLb3(186),
  MonsterType.halflings: EntradaLb3(186),
  MonsterType.commonMen: EntradaLb3(187),
  MonsterType.caveMen: EntradaLb3(187),
  MonsterType.mercenaries: EntradaLb3(188),
  MonsterType.nobles: EntradaLb3(189),
  MonsterType.nomads: EntradaLb3(189),
  MonsterType.patrols: EntradaLb3(190, 'Patrulhas/Milícia'),

  // Animais (A13.12), pp. 14-19, e Insetos Gigantes, pp. 114-115
  MonsterType.eagle: EntradaLb3(15),
  MonsterType.buffalo: EntradaLb3(15),
  MonsterType.camel: EntradaLb3(15),
  MonsterType.carcaju: EntradaLb3(16),
  MonsterType.cobraConstrictor: EntradaLb3(16),
  MonsterType.cobraSpitter: EntradaLb3(16),
  MonsterType.cobraVenomous: EntradaLb3(16),
  MonsterType.crocodile: EntradaLb3(17),
  MonsterType.elephant: EntradaLb3(17),
  MonsterType.hyena: EntradaLb3(17),
  MonsterType.boar: EntradaLb3(17),
  MonsterType.lion: EntradaLb3(17),
  MonsterType.wolf: EntradaLb3(17),
  MonsterType.mammoth: EntradaLb3(18),
  MonsterType.bat: EntradaLb3(18),
  MonsterType.vampireBat: EntradaLb3(18),
  MonsterType.puma: EntradaLb3(18),
  MonsterType.fox: EntradaLb3(19),
  MonsterType.rat: EntradaLb3(19),
  MonsterType.rhinoceros: EntradaLb3(19),
  MonsterType.sabertooth: EntradaLb3(19, 'Tigre Dente-de-Sabre'),
  MonsterType.bear: EntradaLb3(19),
  MonsterType.bearBlack: EntradaLb3(19),
  MonsterType.bearPolar: EntradaLb3(19),
  MonsterType.blackSpiderGiant: EntradaLb3(114),
  MonsterType.centipedeGiant: EntradaLb3(115),
  MonsterType.fireBeetleGiant: EntradaLb3(115),
  MonsterType.antGiant: EntradaLb3(115),
  MonsterType.flyGiant: EntradaLb3(115),
  MonsterType.scorpionGiant: EntradaLb3(115),
};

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
/// contada sobre o grupo inteiro.
class VariacaoDoGrupo {
  final int aCada;
  final String nome;
  final bool adicional;

  const VariacaoDoGrupo(this.aCada, this.nome, {this.adicional = false});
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
    variacoes: [VariacaoDoGrupo(4, 'Cultista Adepto')],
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
      VariacaoDoGrupo(5, 'Soldado Pesado, Sargento'),
      VariacaoDoGrupo(20, 'Cavaleiro de Guerra', adicional: true),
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
    variacoes: [VariacaoDoGrupo(15, 'Criança'), VariacaoDoGrupo(25, 'Idoso')],
  ),
  // p. 184: caravana de 4d6+10; a cada 4 mercadores, um Guarda-Costas;
  // sempre um Chefe da Guarda.
  MonsterType.merchants: GrupoLb3(
    184,
    [
      ParteDoGrupo('Mercadores', '4d6+10'),
      ParteDoGrupo('Chefe da Guarda', '1'),
    ],
    variacoes: [VariacaoDoGrupo(4, 'Guarda-Costas')],
  ),
  // p. 183: bando de 2d4, um Bandido Campeão a cada 5; comunidade de
  // 2d10+10.
  MonsterType.bandits: GrupoLb3(
    183,
    [ParteDoGrupo('Bandidos', '2d4')],
    variacoes: [VariacaoDoGrupo(5, 'Bandido Campeão')],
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
    variacoes: [VariacaoDoGrupo(15, 'Halfling Líder')],
    acampamento: '2d12',
  ),
  // p. 185: 2d4, a cada 15 um Líder; acampamento de 2d12.
  MonsterType.elves: GrupoLb3(
    185,
    [ParteDoGrupo('Elfos', '2d4')],
    variacoes: [VariacaoDoGrupo(15, 'Elfo Líder')],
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
    variacoes: [VariacaoDoGrupo(20, 'Berserker Líder')],
  ),
  // p. 182: 1d6, a cada 20 um Líder; acampamento de 5d8.
  MonsterType.dwarves: GrupoLb3(
    182,
    [ParteDoGrupo('Anões', '1d6')],
    variacoes: [VariacaoDoGrupo(20, 'Anão Líder')],
    acampamento: '5d8',
  ),
  // p. 186: 1d6, a cada 20 um Líder; acampamento de 5d8.
  MonsterType.gnomes: GrupoLb3(
    186,
    [ParteDoGrupo('Gnomos', '1d6')],
    variacoes: [VariacaoDoGrupo(20, 'Gnomo Líder')],
    acampamento: '5d8',
  ),
};
