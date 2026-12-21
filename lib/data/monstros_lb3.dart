// data/monstros_lb3.dart
//
// Índice do OD2 Livro III – Monstros & Inimigos (LB3, Buró, 2023) para as
// criaturas que as tabelas A13 podem sortear. Guarda só nomes, páginas e
// números de grupo, para o Mestre abrir o livro na página certa.
//
// Páginas impressas no rodapé do livro. No PDF, some 2 (p. 12 = PDF 14).

import '../enums/table_enums.dart';
import '../utils/money_format.dart';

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

  /// XP que cada criatura dá ao ser derrotada, como a ficha traz (LB3
  /// p. 8). Nulo quando a ficha diz "especial", nos grupos de humanos (o
  /// XP fica em cada membro de [gruposLb3]) e na abertura dos Dragões.
  final int? xp;

  /// Tesouro como a ficha escreve (LB3 p. 8): fora dos parênteses, o que
  /// cada criatura carrega; dentro, o que fica no covil. "P (C)", "(H)",
  /// "Sx2 (F)", "L+T", "especial (F)". Nulo quando a ficha traz "-".
  final String? tesouro;

  const EntradaLb3(
    this.pagina,
    this.errantes,
    this.covil, {
    String? nome,
    this.xp,
    this.tesouro,
  }) : nomeNoLivro = nome;

  /// Grupos de humanos e semi-humanos (Apêndice VI), sem X (Y).
  const EntradaLb3.grupo(this.pagina, {String? nome, this.tesouro})
    : errantes = null,
      covil = null,
      xp = null,
      nomeNoLivro = nome;

  /// Entrada sem Quantidade de Encontro própria, como a abertura dos
  /// Dragões (p. 44).
  const EntradaLb3.semQuantidade(this.pagina, {String? nome})
    : errantes = null,
      covil = null,
      xp = null,
      tesouro = null,
      nomeNoLivro = nome;

  /// O tesouro que cada criatura carrega: "P" em "P (C)". Nulo se não
  /// carrega nada.
  String? get tesouroCarregado {
    final t = tesouro?.split('(').first.trim();
    return t == null || t.isEmpty ? null : t;
  }

  /// O tesouro do covil: "C" em "P (C)". Nulo se não há.
  String? get tesouroDoCovil =>
      RegExp(r'\((.+)\)').firstMatch(tesouro ?? '')?.group(1)?.trim();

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
  MonsterType.giantRat: EntradaLb3(150, '3d6', '3d10', xp: 10, tesouro: '(C)'),
  MonsterType.kobold: EntradaLb3(118, '4d4', '6d10', xp: 5, tesouro: 'P (C)'),
  MonsterType.pygmyFungus: EntradaLb3(
    85,
    '1d12',
    '3d10x10',
    xp: 25,
    tesouro: '(K)',
  ),
  MonsterType.violetFungus: EntradaLb3(
    86,
    '1d8',
    '1d4',
    xp: 50,
    tesouro: '(I)',
  ),
  MonsterType.drowElf: EntradaLb3(70, '2d6', '4d6', xp: 50, tesouro: 'Q (N)'),
  MonsterType.bugbear: EntradaLb3(25, '2d4', '5d4', xp: 75, tesouro: 'Sx2 (F)'),
  MonsterType.otyugh: EntradaLb3(142, '1', '1d2', xp: 420, tesouro: 'P'),
  MonsterType.youngBoneDragon: EntradaLb3(
    52,
    '1',
    '1',
    xp: 200,
    tesouro: '(H)',
  ),
  MonsterType.derro: EntradaLb3(38, '2d4', '3d10', xp: 95, tesouro: 'Q (F)'),
  MonsterType.grayOoze: EntradaLb3(128, '1', '1', xp: 95),
  MonsterType.carrionWorm: EntradaLb3(
    172,
    '1d3',
    '1d3',
    xp: 95,
    tesouro: '(B)',
  ),
  MonsterType.gelatinousCube: EntradaLb3(37, '1', '0', xp: 150, tesouro: 'V'),
  MonsterType.boneDragon: EntradaLb3(52, '1', '1', xp: 1075, tesouro: '(H)'),
  MonsterType.shriekerFungus: EntradaLb3(84, '1d8', '0', xp: 75),
  MonsterType.ochreJelly: EntradaLb3(104, '1', '0', xp: 235),
  MonsterType.rustMonster: EntradaLb3(134, '1d4', '1d4', xp: 205),
  MonsterType.maceTail: EntradaLb3(120, '1', '1d2', xp: 235),
  MonsterType.drider: EntradaLb3(63, '1d4', '2d4', xp: 305, tesouro: 'Q (N)'),
  MonsterType.brainDevourer: EntradaLb3(
    40,
    '1d4',
    '4d4',
    xp: 785,
    tesouro: 'T (B)',
  ),
  MonsterType.roper: EntradaLb3(153, '1d3', '0', xp: 1325, tesouro: '(L)'),
  MonsterType.beholder: EntradaLb3(138, '1', '1', xp: 1900, tesouro: '(A)'),
  MonsterType.oldBoneDragon: EntradaLb3(52, '1', '1', xp: 2525, tesouro: '(H)'),
  MonsterType.troglodyte: EntradaLb3(167, '1d8', '5d8', xp: 35, tesouro: '(A)'),
  MonsterType.thoul: EntradaLb3(164, '1d6', '1d10', xp: 75, tesouro: '(C)'),

  // Planícies (A13.2)
  MonsterType.gnoll: EntradaLb3(95, '1d6', '3d6', xp: 35, tesouro: 'R (B)'),
  MonsterType.goblin: EntradaLb3(96, '2d4', '6d10', xp: 15, tesouro: 'Q (B)'),
  MonsterType.lizardMan: EntradaLb3(
    112,
    '2d4',
    '6d6',
    xp: 35,
    tesouro: 'P (J)',
  ),
  MonsterType.orc: EntradaLb3(141, '2d4', '1d6x10', xp: 15, tesouro: 'S (B+C)'),
  MonsterType.hellhound: EntradaLb3(28, '2d4', '2d4', xp: 175),
  MonsterType.ogre: EntradaLb3(139, '1d6', '2d6', xp: 125, tesouro: 'Tx2 (D)'),
  MonsterType.youngBlueDragon: EntradaLb3(
    46,
    '1d4',
    '1d4',
    xp: 200,
    tesouro: '(H)',
  ),
  MonsterType.blueDragon: EntradaLb3(
    46,
    '1d4',
    '1d4',
    xp: 1075,
    tesouro: '(H)',
  ),
  MonsterType.oldBlueDragon: EntradaLb3(
    46,
    '1d4',
    '1d4',
    xp: 2525,
    tesouro: '(H)',
  ),
  MonsterType.insectSwarm: EntradaLb3(71, '1', '1', xp: 125),
  MonsterType.oniMage: EntradaLb3(140, '1d6', '0', xp: 205, tesouro: 'U (A+F)'),
  MonsterType.troll: EntradaLb3(168, '1d8', '1d8', xp: 305, tesouro: '(D)'),
  MonsterType.basilisk: EntradaLb3(23, '1d6', '1d6', xp: 340),
  MonsterType.gorgon: EntradaLb3(103, '1d2', '1d4', xp: 740, tesouro: '(E)'),
  MonsterType.treant: EntradaLb3(166, '0', '1d8', xp: 695, tesouro: '(C)'),
  MonsterType.chimera: EntradaLb3(149, '1d2', '1d4', xp: 975, tesouro: '(F)'),
  MonsterType.bulette: EntradaLb3(26, '1d2', '1d2', xp: 925, tesouro: '(E)'),
  MonsterType.sphinx: EntradaLb3(73, '1d2', '1d4', xp: 1325, tesouro: '(E)'),
  MonsterType.cyclops: EntradaLb3(33, '1', '1d4', xp: 1250, tesouro: 'T (D)'),

  // Colinas (A13.3)
  MonsterType.drakold: EntradaLb3(62, '4d4', '3d10', xp: 10, tesouro: 'Q (B)'),
  MonsterType.hobgoblin: EntradaLb3(
    110,
    '1d6',
    '4d6',
    xp: 15,
    tesouro: 'S (E)',
  ),
  MonsterType.griffon: EntradaLb3(105, '0', '2d4', xp: 420, tesouro: '(E)'),
  MonsterType.youngGoldenDragon: EntradaLb3(
    54,
    '1d4',
    '1d4',
    xp: 265,
    tesouro: '(H)',
  ),
  MonsterType.goldenDragon: EntradaLb3(
    54,
    '1d4',
    '1d4',
    xp: 1825,
    tesouro: '(H)',
  ),
  MonsterType.oldGoldenDragon: EntradaLb3(
    54,
    '1d4',
    '1d4',
    xp: 3575,
    tesouro: '(H)',
  ),
  MonsterType.werewolf: EntradaLb3(124, '1d6', '2d6', xp: 150, tesouro: '(C)'),
  MonsterType.cockatrice: EntradaLb3(35, '1d4', '1d8', xp: 235, tesouro: '(J)'),
  MonsterType.ettin: EntradaLb3(77, '1', '1d4', xp: 1250, tesouro: 'T (C)'),
  MonsterType.hillGiant: EntradaLb3(
    90,
    '1d4',
    '2d4',
    xp: 1600,
    tesouro: 'Rx4 (F)',
  ),
  MonsterType.boneGolem: EntradaLb3(101, '1', '1', xp: 740),
  MonsterType.deathKnight: EntradaLb3(29, '1', '1', xp: 740, tesouro: '(B)'),

  // Montanhas (A13.4)
  MonsterType.giantEagle: EntradaLb3(12, '0', '1d3', xp: 75),
  MonsterType.youngRedDragon: EntradaLb3(
    60,
    '1d4',
    '1d4',
    xp: 265,
    tesouro: '(H)',
  ),
  MonsterType.redDragon: EntradaLb3(60, '1d4', '1d4', xp: 1475, tesouro: '(H)'),
  MonsterType.oldRedDragon: EntradaLb3(
    60,
    '1d4',
    '1d4',
    xp: 3225,
    tesouro: '(H)',
  ),
  MonsterType.refractoryBeast: EntradaLb3(
    81,
    '1d4',
    '1d4',
    xp: 305,
    tesouro: '(D)',
  ),
  MonsterType.harpy: EntradaLb3(108, '1d6', '2d4', xp: 420, tesouro: 'R (C)'),
  MonsterType.manticore: EntradaLb3(129, '1d2', '1d4', xp: 305, tesouro: '(D)'),
  MonsterType.wyvern: EntradaLb3(177, '1d2', '1d6', xp: 460, tesouro: '(E)'),
  MonsterType.fireGiant: EntradaLb3(
    93,
    '1d2',
    '1d3',
    xp: 2725,
    tesouro: 'V (Gx2)',
  ),

  // Pântanos (A13.5)
  MonsterType.stirge: EntradaLb3(161, '1d10', '3d12', xp: 25, tesouro: '(L)'),
  MonsterType.sibilant: EntradaLb3(159, '1d4', '2d10', xp: 35, tesouro: '(C)'),
  MonsterType.lizardGiant: EntradaLb3(119, '1d4', '1d8', xp: 270),
  MonsterType.hydra: EntradaLb3(109, '1', '1', tesouro: '(B)'),
  MonsterType.youngBlackDragon: EntradaLb3(
    56,
    '1d4',
    '1d4',
    xp: 135,
    tesouro: '(H)',
  ),
  MonsterType.blackDragon: EntradaLb3(
    56,
    '1d4',
    '1d4',
    xp: 540,
    tesouro: '(H)',
  ),
  MonsterType.oldBlackDragon: EntradaLb3(
    56,
    '1d4',
    '1d4',
    xp: 1475,
    tesouro: '(H)',
  ),
  MonsterType.giantViper: EntradaLb3(174, '1', '1d4', xp: 305, tesouro: '(C)'),
  MonsterType.medusa: EntradaLb3(130, '1d3', '1d4', xp: 175, tesouro: '(F)'),
  MonsterType.fleshGolem: EntradaLb3(97, '1', '1', xp: 1025),
  MonsterType.witch: EntradaLb3(24, '0', '1', xp: 740, tesouro: 'especial (F)'),
  MonsterType.blackNaga: EntradaLb3(136, '1d2', '1d4', xp: 740, tesouro: 'T'),
  MonsterType.willOWisp: EntradaLb3(83, '1', '1d3', xp: 1025, tesouro: 'U'),

  // Geleiras (A13.6)
  MonsterType.iceGolem: EntradaLb3(99, '1', '1', xp: 740),
  MonsterType.youngWhiteDragon: EntradaLb3(
    48,
    '1d4',
    '1d4',
    xp: 135,
    tesouro: '(H)',
  ),
  MonsterType.whiteDragon: EntradaLb3(
    48,
    '1d4',
    '1d4',
    xp: 375,
    tesouro: '(H)',
  ),
  MonsterType.oldWhiteDragon: EntradaLb3(
    48,
    '1d4',
    '1d4',
    xp: 1075,
    tesouro: '(H)',
  ),
  MonsterType.werebear: EntradaLb3(126, '1d4', '1d4', xp: 305, tesouro: '(C)'),
  MonsterType.iceGiant: EntradaLb3(
    94,
    '1d2',
    '1d4',
    xp: 2025,
    tesouro: 'Ux2, Fx2',
  ),
  MonsterType.remorhaz: EntradaLb3(151, '1', '1d3', xp: 2025, tesouro: '(D)'),

  // Desertos (A13.7)
  MonsterType.mummy: EntradaLb3(135, '1d4', '1d12', xp: 340, tesouro: '(D)'),
  MonsterType.camouflagedSpiderGiant: EntradaLb3(114, '1d4', '1d4', xp: 50),
  MonsterType.scarletWorm: EntradaLb3(173, '1d2', '1d4', xp: 740),
  MonsterType.stoneGolem: EntradaLb3(102, '1', '1', xp: 2800),

  // Florestas (A13.8)
  MonsterType.hunterSpiderGiant: EntradaLb3(
    114,
    '1d3',
    '1d3',
    nome: 'Aranha Caçadora',
    xp: 150,
  ),
  MonsterType.youngGreenDragon: EntradaLb3(
    58,
    '1d4',
    '1d4',
    xp: 200,
    tesouro: '(H)',
  ),
  MonsterType.greenDragon: EntradaLb3(
    58,
    '1d4',
    '1d4',
    xp: 785,
    tesouro: '(H)',
  ),
  MonsterType.oldGreenDragon: EntradaLb3(
    58,
    '1d4',
    '1d4',
    xp: 2175,
    tesouro: '(H)',
  ),
  MonsterType.owlbear: EntradaLb3(169, '1d4', '1d4', xp: 175, tesouro: 'Q'),
  MonsterType.cursedTree: EntradaLb3(21, '0', '1', xp: 460),
  MonsterType.deadlyVine: EntradaLb3(175, '0', '1', xp: 305, tesouro: '(B)'),
  MonsterType.worg: EntradaLb3(176, '1d4', '2d4', xp: 75),

  // Qualquer Habitat (A13.9)
  MonsterType.youngShadowDragon: EntradaLb3(
    50,
    '1',
    '1',
    xp: 200,
    tesouro: '(H)',
  ),
  MonsterType.shadowDragon: EntradaLb3(50, '1', '1', xp: 785, tesouro: '(H)'),
  MonsterType.oldShadowDragon: EntradaLb3(
    50,
    '1',
    '1',
    xp: 2175,
    tesouro: '(H)',
  ),
  MonsterType.wereRat: EntradaLb3(125, '1d8', '2d8', xp: 95, tesouro: '(C)'),
  MonsterType.gargoyle: EntradaLb3(87, '1d6', '2d4', xp: 175, tesouro: '(C)'),
  MonsterType.wereBoar: EntradaLb3(123, '1d4', '2d4', xp: 150, tesouro: '(C)'),
  MonsterType.zombie: EntradaLb3(178, '2d4', '4d6', xp: 35),
  MonsterType.ghost: EntradaLb3(78, '1', '1', xp: 1400, tesouro: 'S (E)'),
  MonsterType.ghoul: EntradaLb3(89, '1d6', '2d8', xp: 95, tesouro: '(B)'),
  MonsterType.wereCat: EntradaLb3(122, '1d4', '2d4', xp: 205, tesouro: '(C)'),
  MonsterType.inhumano: EntradaLb3(116, '1d6', '1d8', xp: 150, tesouro: 'P'),
  MonsterType.apparition: EntradaLb3(
    20,
    '1d4',
    '1d6',
    xp: 235,
    tesouro: 'especial',
  ),
  MonsterType.stormGiant: EntradaLb3(
    92,
    '1',
    '1d3',
    xp: 3850,
    tesouro: 'Vx3 (G)',
  ),
  MonsterType.shadow: EntradaLb3(160, '1d8', '1d12', xp: 50),
  MonsterType.specter: EntradaLb3(74, '1d4', '1d8', xp: 500, tesouro: '(E)'),
  MonsterType.ironGolem: EntradaLb3(98, '1', '1', xp: 4200),
  MonsterType.homunculus: EntradaLb3(113, '1', '1', xp: 50),
  MonsterType.lich: EntradaLb3(
    127,
    '1',
    '1',
    xp: 4975,
    tesouro: 'especial (H)',
  ),
  MonsterType.woodGolem: EntradaLb3(100, '1', '1', xp: 65),
  MonsterType.banshee: EntradaLb3(22, '1', '1', xp: 740, tesouro: 'Vx2'),
  MonsterType.annihilationSphere: EntradaLb3(72, '1', '1'),

  // Extraplanar (A13.10)
  MonsterType.imp: EntradaLb3(41, '1', '1', xp: 65),
  MonsterType.traag: EntradaLb3(165, '1', '0', xp: 95, tesouro: '(U)'),
  MonsterType.waterElementalLesser: EntradaLb3(66, '1', '1', xp: 205),
  MonsterType.waterElemental: EntradaLb3(66, '1', '1', xp: 460),
  MonsterType.waterElementalGreater: EntradaLb3(66, '1', '1', xp: 1675),
  MonsterType.earthElementalLesser: EntradaLb3(67, '1', '1', xp: 205),
  MonsterType.earthElemental: EntradaLb3(67, '1', '1', xp: 460),
  MonsterType.earthElementalGreater: EntradaLb3(67, '1', '1', xp: 1675),
  MonsterType.airElementalLesser: EntradaLb3(68, '1', '1', xp: 205),
  MonsterType.airElemental: EntradaLb3(68, '1', '1', xp: 460),
  MonsterType.airElementalGreater: EntradaLb3(68, '1', '1', xp: 1675),
  MonsterType.fireElementalLesser: EntradaLb3(69, '1', '1', xp: 205),
  MonsterType.fireElemental: EntradaLb3(69, '1', '1', xp: 460),
  MonsterType.fireElementalGreater: EntradaLb3(69, '1', '1', xp: 1675),
  MonsterType.doppelganger: EntradaLb3(
    43,
    '1d6',
    '1d6',
    xp: 175,
    tesouro: 'V (E)',
  ),
  MonsterType.slenderMan: EntradaLb3(111, '1', '0', xp: 235, tesouro: 'U'),
  MonsterType.invisibleHunter: EntradaLb3(27, '1', '1', xp: 695),
  MonsterType.flyingPolyp: EntradaLb3(145, '1', '0', xp: 305),
  MonsterType.efreeti: EntradaLb3(65, '1', '1', xp: 1400),
  MonsterType.genie: EntradaLb3(88, '1', '1', xp: 460),
  MonsterType.shoggoth: EntradaLb3(158, '1', '1', xp: 3150, tesouro: '(C)'),
  MonsterType.cerberus: EntradaLb3(32, '1', '1', xp: 2100),

  // Humanos e Semi-Humanos (A13.11), Apêndice VI, pp. 180-191
  MonsterType.noviceAdventurers: EntradaLb3.grupo(180, tesouro: 'U'),
  MonsterType.experiencedAdventurers: EntradaLb3.grupo(181, tesouro: 'V'),
  MonsterType.dwarves: EntradaLb3.grupo(182, tesouro: 'Q (G)'),
  MonsterType.bandits: EntradaLb3.grupo(183, tesouro: 'P (C)'),
  MonsterType.berserkers: EntradaLb3.grupo(183, tesouro: '(U)'),
  MonsterType.merchants: EntradaLb3.grupo(184, tesouro: 'A'),
  MonsterType.cultists: EntradaLb3.grupo(184, tesouro: 'P (C)'),
  MonsterType.elves: EntradaLb3.grupo(185, tesouro: 'Q (G)'),
  MonsterType.fanatics: EntradaLb3.grupo(185, tesouro: 'P (E)'),
  MonsterType.gnomes: EntradaLb3.grupo(186, tesouro: 'Q (G)'),
  MonsterType.halflings: EntradaLb3.grupo(186, tesouro: 'Q (G)'),
  MonsterType.commonMen: EntradaLb3.grupo(187, tesouro: 'Q'),
  MonsterType.caveMen: EntradaLb3.grupo(187),
  MonsterType.mercenaries: EntradaLb3.grupo(188, tesouro: 'Q (G)'),
  MonsterType.nobles: EntradaLb3.grupo(189, tesouro: 'Vx3'),
  MonsterType.nomads: EntradaLb3.grupo(189, tesouro: 'P (B)'),
  MonsterType.patrols: EntradaLb3.grupo(
    190,
    nome: 'Patrulhas/Milícia',
    tesouro: 'Q',
  ),

  // Animais (A13.12), pp. 14-19, e Insetos Gigantes, pp. 114-115
  MonsterType.eagle: EntradaLb3(15, '0', '1d6', xp: 10),
  MonsterType.buffalo: EntradaLb3(15, '0', '3d10', xp: 75),
  MonsterType.camel: EntradaLb3(15, '0', '2d4', xp: 35),
  MonsterType.carcaju: EntradaLb3(16, '0', '1d4', xp: 75),
  MonsterType.cobraConstrictor: EntradaLb3(16, '1d6', '1d6', xp: 75),
  MonsterType.cobraSpitter: EntradaLb3(16, '1d4', '1d4', xp: 25),
  MonsterType.cobraVenomous: EntradaLb3(16, '1d3', '1d3', xp: 10),
  MonsterType.crocodile: EntradaLb3(17, '0', '1d8', xp: 35),
  MonsterType.elephant: EntradaLb3(17, '0', '1d20', xp: 925),
  MonsterType.hyena: EntradaLb3(17, '1d4', '2d4', xp: 35),
  MonsterType.boar: EntradaLb3(17, '1d6', '1d6', xp: 75),
  MonsterType.lion: EntradaLb3(17, '1d4', '1d8', xp: 175),
  MonsterType.wolf: EntradaLb3(17, '2d6', '3d6', xp: 175),
  MonsterType.mammoth: EntradaLb3(18, '0', '1d8', xp: 1950),
  MonsterType.bat: EntradaLb3(18, '1d100', '1d100', xp: 5),
  MonsterType.vampireBat: EntradaLb3(18, '1d10', '1d10', xp: 5),
  MonsterType.puma: EntradaLb3(18, '1d4', '1d4', xp: 75),
  MonsterType.fox: EntradaLb3(19, '1d4', '2d4', xp: 5),
  MonsterType.rat: EntradaLb3(19, '5d10', '2d10', xp: 10),
  MonsterType.rhinoceros: EntradaLb3(19, '0', '1d12', xp: 650),
  MonsterType.sabertooth: EntradaLb3(
    19,
    '1',
    '1d3',
    nome: 'Tigre Dente-de-Sabre',
    xp: 695,
  ),
  MonsterType.bear: EntradaLb3(19, '1', '1d4', xp: 175),
  MonsterType.bearBlack: EntradaLb3(19, '1d4', '1d4', xp: 125),
  MonsterType.bearPolar: EntradaLb3(19, '1', '1d2', xp: 270),
  MonsterType.blackSpiderGiant: EntradaLb3(114, '1d4', '1d4', xp: 95),
  MonsterType.centipedeGiant: EntradaLb3(115, '1d4', '2d4', xp: 50),
  MonsterType.fireBeetleGiant: EntradaLb3(115, '1d8', '2d6', xp: 15),
  MonsterType.antGiant: EntradaLb3(115, '2d4', '4d6', xp: 125),
  MonsterType.flyGiant: EntradaLb3(115, '1d6', '2d6', xp: 35),
  MonsterType.scorpionGiant: EntradaLb3(115, '1d6', '1d6', xp: 150),
};

/// Criaturas que outros geradores citam pelo nome e que as tabelas A13 não
/// sorteiam: ocupantes da Tabela 9.1, guardiões e covis dos Ermos,
/// encontros do Solo Dragon. Plurais e grafias dos outros livros apontam
/// para a mesma entrada. O Necromante da Tabela 9.1 não tem entrada no
/// LB3.
const Map<String, EntradaLb3> _outrosNomes = {
  'Esqueleto': EntradaLb3(76, '3d4', '3d10', xp: 15),
  // "Dragão" sem cor: a abertura do capítulo, com uma página por cor.
  'Dragão': EntradaLb3.semQuantidade(44, nome: 'Dragões'),
  // Guardiões e covis do Guia de Campanha: Ermos.
  'Gigante da Montanha': EntradaLb3(
    91,
    '1d2',
    '1d3',
    xp: 2650,
    tesouro: 'T (D)',
  ),
  'Vampiro': EntradaLb3(170, '1d4', '1d6', xp: 1025, tesouro: 'V (F)'),
  'Pudim Negro': EntradaLb3(148, '1', '0', xp: 1325),
  'Pégaso': EntradaLb3(143, '0', '1d12', xp: 35),
  'Sahuagin': EntradaLb3(154, '2d4', '2d4x10', xp: 35, tesouro: 'Q'),
  'Sapo Gigante': EntradaLb3(156, '1d4', '1d6', xp: 35),
  'Abelha Assassina': EntradaLb3(114, '1d6', '5d6', xp: 65),
  'Besouro Bombardeiro Gigante': EntradaLb3(115, '1d6', '2d4', xp: 35),
  'Homem das Cavernas': EntradaLb3.grupo(187),
  'Vespa Gigante': EntradaLb3(115, '1d4', '2d4', xp: 175),
  // Acampamentos: o LB3 diz que os Nômades muitas vezes são chamados de
  // Bárbaros (p. 189), e a tribo deles tem os mesmos 3d10x10.
  'Bárbaros': EntradaLb3.grupo(189, nome: 'Nômades', tesouro: 'P (B)'),
  'Patrulha': EntradaLb3.grupo(190, nome: 'Patrulhas/Milícia', tesouro: 'Q'),
  // Solo Dragon.
  'Minotauro': EntradaLb3(133, '1d6', '1d8', xp: 270, tesouro: '(C)'),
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

/// Linha "XP" para as criaturas citadas em [textos], o XP de cada uma
/// pela ficha: "15 cada" quando há uma só, "Orcs 15 e Ogros 125 cada"
/// quando há várias. Quem não tem XP fixo (ficha "especial", grupos de
/// humanos) vai nomeado no fim: "Orcs 15 cada; Hidra, ver a ficha". Nulo
/// quando nenhuma tem XP fixo.
String? xpLb3(Iterable<String> textos) {
  final achadas = <(String, EntradaLb3)>[];
  for (final t in textos) {
    for (final a in criaturasLb3NoTexto(t)) {
      if (achadas.any((b) => identical(b.$2, a.$2))) continue;
      achadas.add(a);
    }
  }
  final com = [
    for (final a in achadas)
      if (a.$2.xp != null) a,
  ];
  if (com.isEmpty) return null;
  if (achadas.length == 1) return '${formatMilhar(com.single.$2.xp!)} cada';
  final sem = [
    for (final (nome, e) in achadas)
      if (e.xp == null) nome,
  ];
  final valores = _emLista([
    for (final (nome, e) in com) '$nome ${formatMilhar(e.xp!)}',
  ]);
  return sem.isEmpty
      ? '$valores cada'
      : '$valores cada; ${_emLista(sem)}, ver a ficha';
}

/// "A", "A e B", "A, B e C".
String _emLista(List<String> itens) => itens.length == 1
    ? itens.single
    : '${itens.sublist(0, itens.length - 1).join(', ')} e ${itens.last}';

/// Uma parte de um grupo de humanos: quem vem e quantos.
class ParteDoGrupo {
  final String nome;

  /// Quantidade como no livro: "2d4", "1", "4d6+10" ou "1d6+1x10", que é
  /// (1d6+1) × 10.
  final String quantidade;

  /// Chance em 1d6 de a parte estar presente. Zero = sempre está.
  final int chance;

  /// XP de cada um (LB3, Apêndice VI). Nulo nos aventureiros, que dão XP
  /// pelo nível (Tabela 9.4 do Livro I).
  final int? xp;

  const ParteDoGrupo(this.nome, this.quantidade, {this.chance = 0, this.xp});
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

  /// XP de cada um e do [aventureiro] (LB3, Apêndice VI).
  final int? xp;
  final int? xpAventureiro;

  const VariacaoDoGrupo(
    this.aCada,
    this.nome,
    this.plural, {
    this.adicional = false,
    this.lider = false,
    this.aventureiro,
    this.xp,
    this.xpAventureiro,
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

  /// Um tesouro só para o grupo inteiro, em vez de um por membro: os
  /// aventureiros dividem o seu (pp. 180-182) e a caravana leva o tipo A,
  /// que é de covil (p. 184).
  final bool tesouroUnico;

  /// Só esta parte carrega o tesouro do grupo: o Vx3 é dos Nobres, não da
  /// escolta (p. 189). Nulo: cada membro carrega o seu.
  final String? tesouroDe;

  const GrupoLb3(
    this.pagina,
    this.partes, {
    this.variacoes = const [],
    this.membrosPorD6,
    this.acampamento,
    this.tesouroUnico = false,
    this.tesouroDe,
  });
}

/// Grupos da Tabela A13.11 (LB3, Apêndice VI, pp. 180-191).
const Map<MonsterType, GrupoLb3> gruposLb3 = {
  // p. 184: 2d4 cultistas, 1 a cada 4 é Adepto, sempre 1 Sacerdote.
  MonsterType.cultists: GrupoLb3(
    184,
    [
      ParteDoGrupo('Cultistas', '2d4', xp: 25),
      ParteDoGrupo('Cultista Sacerdote', '1', xp: 305),
    ],
    variacoes: [
      VariacaoDoGrupo(4, 'Cultista Adepto', 'Cultistas Adeptos', xp: 95),
    ],
  ),
  // p. 181, Tabela A6.1: 2, 3, 3, 4, 4, 5 membros de 1º a 3º nível.
  MonsterType.noviceAdventurers: GrupoLb3(
    181,
    [ParteDoGrupo('Aventureiros de 1º a 3º nível', '1d6')],
    membrosPorD6: [2, 3, 3, 4, 4, 5],
    tesouroUnico: true,
  ),
  // p. 181, Tabela A6.1: 3, 4, 4, 5, 5, 6 membros de 4º a 10º nível.
  MonsterType.experiencedAdventurers: GrupoLb3(
    181,
    [ParteDoGrupo('Aventureiros de 4º a 10º nível', '1d6')],
    membrosPorD6: [3, 4, 4, 5, 5, 6],
    tesouroUnico: true,
  ),
  // p. 188: 2d6 soldados (1 a cada 5 é Sargento), 2d6 arqueiros, 1d6
  // besteiros, 1d6 piqueiros, 1d6 cavaleiros leves; a cada 20 homens, mais
  // um Cavaleiro de Guerra.
  MonsterType.mercenaries: GrupoLb3(
    188,
    [
      ParteDoGrupo('Soldados', '2d6', xp: 15),
      ParteDoGrupo('Arqueiros', '2d6', xp: 15),
      ParteDoGrupo('Besteiros', '1d6', xp: 15),
      ParteDoGrupo('Piqueiros', '1d6', xp: 15),
      ParteDoGrupo('Cavaleiros Leves', '1d6', xp: 25),
    ],
    variacoes: [
      VariacaoDoGrupo(
        5,
        'Soldado Pesado, Sargento',
        'Soldados Pesados, Sargentos',
        xp: 15,
      ),
      VariacaoDoGrupo(
        20,
        'Cavaleiro de Guerra',
        'Cavaleiros de Guerra',
        adicional: true,
        xp: 50,
      ),
    ],
  ),
  // p. 190: 2d6 guardas, sempre um Chefe da Guarda, 1-2 em 1d6 de o
  // Capitão da Guarda estar junto.
  MonsterType.patrols: GrupoLb3(190, [
    ParteDoGrupo('Guardas', '2d6', xp: 15),
    ParteDoGrupo('Chefe da Guarda', '1', xp: 15),
    ParteDoGrupo('Capitão da Guarda', '1', chance: 2, xp: 25),
  ]),
  // p. 187: 2d4; a cada 15 uma Criança, a cada 25 um Idoso.
  MonsterType.commonMen: GrupoLb3(
    187,
    [ParteDoGrupo('Homens Comuns', '2d4', xp: 5)],
    variacoes: [
      VariacaoDoGrupo(15, 'Criança', 'Crianças', xp: 5),
      VariacaoDoGrupo(25, 'Idoso', 'Idosos', xp: 5),
    ],
  ),
  // p. 184: caravana de 4d6+10; a cada 4 mercadores, um Guarda-Costas;
  // sempre um Chefe da Guarda.
  MonsterType.merchants: GrupoLb3(
    184,
    [
      ParteDoGrupo('Mercadores', '4d6+10', xp: 5),
      ParteDoGrupo('Chefe da Guarda', '1', xp: 35),
    ],
    variacoes: [VariacaoDoGrupo(4, 'Guarda-Costas', 'Guarda-Costas', xp: 15)],
    tesouroUnico: true,
  ),
  // p. 183: bando de 2d4, um Bandido Campeão a cada 5; comunidade de
  // 2d10+10.
  MonsterType.bandits: GrupoLb3(
    183,
    [ParteDoGrupo('Bandidos', '2d4', xp: 15)],
    variacoes: [
      VariacaoDoGrupo(5, 'Bandido Campeão', 'Bandidos Campeões', xp: 125),
    ],
    acampamento: '2d10+10',
  ),
  // p. 189: 1d3 nobres, 2d4 soldados leves, 1d4 cavaleiros leves e um
  // Cavaleiro de Guerra no comando.
  MonsterType.nobles: GrupoLb3(189, [
    ParteDoGrupo('Nobres', '1d3', xp: 25),
    ParteDoGrupo('Soldados Leves', '2d4', xp: 15),
    ParteDoGrupo('Cavaleiros Leves', '1d4', xp: 25),
    ParteDoGrupo('Cavaleiro de Guerra', '1', xp: 50),
  ], tesouroDe: 'Nobres'),
  // p. 189: 2d4 caçadores; tribo de 3d10 × 10.
  MonsterType.nomads: GrupoLb3(189, [
    ParteDoGrupo('Nômades Caçadores', '2d4', xp: 15),
  ], acampamento: '3d10x10'),
  // p. 187: 2d4 caçadores liderados por um Campeão; tribo de 3d10 × 10.
  MonsterType.caveMen: GrupoLb3(187, [
    ParteDoGrupo('Homens das Cavernas', '2d4', xp: 15),
    ParteDoGrupo('Homem das Cavernas Campeão', '1', xp: 125),
  ], acampamento: '3d10x10'),
  // p. 186: 2d4, a cada 15 um Líder; acampamento de 2d12.
  MonsterType.halflings: GrupoLb3(
    186,
    [ParteDoGrupo('Halflings', '2d4', xp: 35)],
    variacoes: [
      VariacaoDoGrupo(
        15,
        'Halfling Líder',
        'Halflings Líderes',
        lider: true,
        aventureiro: 'Halfling Aventureiro',
        xp: 115,
        xpAventureiro: 135,
      ),
    ],
    acampamento: '2d12',
  ),
  // p. 185: 2d4, a cada 15 um Líder; acampamento de 2d12.
  MonsterType.elves: GrupoLb3(
    185,
    [ParteDoGrupo('Elfos', '2d4', xp: 25)],
    variacoes: [
      VariacaoDoGrupo(
        15,
        'Elfo Líder',
        'Elfos Líderes',
        lider: true,
        aventureiro: 'Elfo Aventureiro de 3º nível',
        xp: 95,
        xpAventureiro: 155,
      ),
    ],
    acampamento: '2d12',
  ),
  // p. 185: comunidade de (1d6+1) × 10, sempre com um Fanático Líder.
  MonsterType.fanatics: GrupoLb3(185, [
    ParteDoGrupo('Fanáticos', '1d6+1x10', xp: 15),
    ParteDoGrupo('Fanático Líder', '1', xp: 305),
  ]),
  // p. 183: 3d6, a cada 20 um Líder.
  MonsterType.berserkers: GrupoLb3(
    183,
    [ParteDoGrupo('Berserkers', '3d6', xp: 25)],
    variacoes: [
      VariacaoDoGrupo(
        20,
        'Berserker Líder',
        'Berserkers Líderes',
        lider: true,
        xp: 95,
      ),
    ],
  ),
  // p. 182: 1d6, a cada 20 um Líder; acampamento de 5d8.
  MonsterType.dwarves: GrupoLb3(
    182,
    [ParteDoGrupo('Anões', '1d6', xp: 15)],
    variacoes: [
      VariacaoDoGrupo(
        20,
        'Anão Líder',
        'Anões Líderes',
        lider: true,
        aventureiro: 'Anão Aventureiro de 3º nível',
        xp: 75,
        xpAventureiro: 95,
      ),
    ],
    acampamento: '5d8',
  ),
  // p. 186: 1d6, a cada 20 um Líder; acampamento de 5d8.
  MonsterType.gnomes: GrupoLb3(
    186,
    [ParteDoGrupo('Gnomos', '1d6', xp: 15)],
    variacoes: [
      VariacaoDoGrupo(20, 'Gnomo Líder', 'Gnomos Líderes', lider: true, xp: 75),
    ],
    acampamento: '5d8',
  ),
};
