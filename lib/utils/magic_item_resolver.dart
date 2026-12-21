// utils/magic_item_resolver.dart

import 'package:flutter/foundation.dart' show visibleForTesting;

import '../enums/table_enums.dart';
import 'dice_roller.dart';
import 'itens_magicos_lb2.dart';

/// Colunas de sorteio da Tabela A1.1 (todas com 1d100).
enum MagicItemColumn { todos, naoArma, armas, caoticos }

/// Categorias da coluna "Tipo" da Tabela A1.1.
enum MagicItemGroup {
  espada,
  outraArma,
  armadura,
  pocao,
  pergaminho,
  anel,
  haste,
  outros,
}

/// Faixa fechada de 1d100 (00 = 100).
class _Range {
  final int min;
  final int max;
  const _Range(this.min, this.max);
  bool contains(int roll) => roll >= min && roll <= max;
}

class _Entry {
  final String name;
  final MagicItemGroup group;
  final _Range? todos;
  final _Range? naoArma;
  final _Range? armas;
  final _Range tipo;
  final _Range? caoticos;

  const _Entry(
    this.name,
    this.group, {
    this.todos,
    this.naoArma,
    this.armas,
    required this.tipo,
    this.caoticos,
  });

  _Range? rangeFor(MagicItemColumn column) {
    switch (column) {
      case MagicItemColumn.todos:
        return todos;
      case MagicItemColumn.naoArma:
        return naoArma;
      case MagicItemColumn.armas:
        return armas;
      case MagicItemColumn.caoticos:
        return caoticos;
    }
  }
}

/// Sorteio de itens mágicos pela Tabela A1.1 – Itens Mágicos
/// (OD2 Livro I – Regras Básicas, Apêndice 1, pp. 159-161).
///
/// Como usar as colunas (LB1 p. 159): "Qualquer" → coluna Todos;
/// "não Arma" → coluna Não Arma; só armas → coluna Armas; só poções e/ou
/// pergaminhos → coluna Tipo dentro da categoria; Caóticos → coluna Caóticos.
///
/// O LB1 diz que a lista completa do LB2 (Livro II, Tabela 8.2 e
/// subtabelas 8.3-8.11) se sobrepõe a esta. O padrão é a A1.1 do LB1; com
/// `livroII`, o item sai das tabelas do LB2 (itens_magicos_lb2.dart), na
/// mesma coluna.
class MagicItemResolver {
  MagicItemResolver._();

  // Linhas na ordem do livro. Observações sobre o texto impresso:
  // - Não Arma: o livro imprime "4-6" para a Armadura Acolchoada e "5-6"
  //   para a Armadura de Couro (sobreposição na própria tabela). Seguimos
  //   a tabela impressa com a primeira linha vencendo, então 4-6 dá
  //   Armadura Acolchoada e a Armadura de Couro não sai pela coluna Não Arma.
  // - Tipo/armaduras: o livro vai só até 81-90 (Escudo +1); 91-00 não tem
  //   item impresso nessa categoria.
  static const List<_Entry> _table = [
    _Entry(
      'Espada Longa -1 Amaldiçoada (Caótica)',
      MagicItemGroup.espada,
      todos: _Range(1, 3),
      armas: _Range(1, 10),
      tipo: _Range(1, 15),
      caoticos: _Range(1, 19),
    ),
    _Entry(
      'Espada Longa +1',
      MagicItemGroup.espada,
      todos: _Range(4, 7),
      armas: _Range(11, 30),
      tipo: _Range(16, 35),
    ),
    _Entry(
      'Espada Longa +1/+2 contra licantropos',
      MagicItemGroup.espada,
      todos: _Range(8, 11),
      armas: _Range(31, 40),
      tipo: _Range(36, 55),
    ),
    _Entry(
      'Espada Longa +1/+2 contra orcs',
      MagicItemGroup.espada,
      todos: _Range(12, 15),
      armas: _Range(41, 50),
      tipo: _Range(56, 75),
    ),
    _Entry(
      'Espada Longa +1/+2 contra mortos-vivos',
      MagicItemGroup.espada,
      todos: _Range(16, 19),
      armas: _Range(51, 60),
      tipo: _Range(76, 95),
    ),
    _Entry(
      'Espada Longa +2',
      MagicItemGroup.espada,
      todos: _Range(20, 20),
      armas: _Range(61, 65),
      tipo: _Range(96, 100),
    ),
    _Entry(
      'Arma -1 Amaldiçoada (Caótica)',
      MagicItemGroup.outraArma,
      todos: _Range(21, 22),
      armas: _Range(66, 75),
      tipo: _Range(1, 20),
      caoticos: _Range(20, 31),
    ),
    _Entry(
      'Flechas +1 (10 unidades)',
      MagicItemGroup.outraArma,
      todos: _Range(23, 23),
      armas: _Range(76, 81),
      tipo: _Range(21, 30),
    ),
    _Entry(
      'Machado de Batalha +1',
      MagicItemGroup.outraArma,
      todos: _Range(24, 25),
      armas: _Range(82, 87),
      tipo: _Range(31, 50),
    ),
    _Entry(
      'Martelo de Batalha +1',
      MagicItemGroup.outraArma,
      todos: _Range(26, 27),
      armas: _Range(88, 93),
      tipo: _Range(51, 70),
    ),
    _Entry(
      'Adaga +1',
      MagicItemGroup.outraArma,
      todos: _Range(28, 29),
      armas: _Range(94, 98),
      tipo: _Range(71, 90),
    ),
    _Entry(
      'Adaga +2',
      MagicItemGroup.outraArma,
      todos: _Range(30, 30),
      armas: _Range(99, 100),
      tipo: _Range(91, 100),
    ),
    _Entry(
      'Armadura -1 Amaldiçoada (Caótica)',
      MagicItemGroup.armadura,
      todos: _Range(31, 32),
      naoArma: _Range(1, 3),
      tipo: _Range(1, 20),
      caoticos: _Range(32, 44),
    ),
    _Entry(
      'Armadura Acolchoada +1',
      MagicItemGroup.armadura,
      todos: _Range(33, 34),
      naoArma: _Range(4, 6),
      tipo: _Range(21, 40),
    ),
    _Entry(
      'Armadura de Couro +1',
      MagicItemGroup.armadura,
      todos: _Range(35, 36),
      naoArma: _Range(5, 6),
      tipo: _Range(41, 60),
    ),
    _Entry(
      'Armadura de Couro Batido +1',
      MagicItemGroup.armadura,
      todos: _Range(37, 37),
      naoArma: _Range(7, 8),
      tipo: _Range(61, 70),
    ),
    _Entry(
      'Cota de Malha +1',
      MagicItemGroup.armadura,
      todos: _Range(38, 38),
      naoArma: _Range(9, 10),
      tipo: _Range(71, 80),
    ),
    _Entry(
      'Escudo +1',
      MagicItemGroup.armadura,
      todos: _Range(39, 40),
      naoArma: _Range(11, 14),
      tipo: _Range(81, 90),
    ),
    _Entry(
      'Poção Amaldiçoada (Caótica)',
      MagicItemGroup.pocao,
      todos: _Range(41, 44),
      naoArma: _Range(15, 20),
      tipo: _Range(1, 16),
      caoticos: _Range(45, 69),
    ),
    _Entry(
      'Poção de Cura',
      MagicItemGroup.pocao,
      todos: _Range(45, 60),
      naoArma: _Range(21, 30),
      tipo: _Range(17, 85),
    ),
    _Entry(
      'Poção da Diminuição',
      MagicItemGroup.pocao,
      todos: _Range(61, 61),
      naoArma: _Range(31, 35),
      tipo: _Range(86, 88),
    ),
    _Entry(
      'Poção da Forma Gasosa',
      MagicItemGroup.pocao,
      todos: _Range(62, 62),
      naoArma: _Range(36, 40),
      tipo: _Range(89, 91),
    ),
    _Entry(
      'Poção da Força Gigante',
      MagicItemGroup.pocao,
      todos: _Range(63, 63),
      naoArma: _Range(41, 45),
      tipo: _Range(92, 94),
    ),
    _Entry(
      'Venenos',
      MagicItemGroup.pocao,
      todos: _Range(64, 65),
      naoArma: _Range(46, 50),
      tipo: _Range(95, 100),
    ),
    _Entry(
      'Pergaminho Amaldiçoado (Caótico)',
      MagicItemGroup.pergaminho,
      todos: _Range(66, 67),
      naoArma: _Range(51, 54),
      tipo: _Range(1, 10),
      caoticos: _Range(70, 81),
    ),
    _Entry(
      'Pergaminho Arcano',
      MagicItemGroup.pergaminho,
      todos: _Range(68, 77),
      naoArma: _Range(55, 73),
      tipo: _Range(11, 65),
    ),
    _Entry(
      'Pergaminho Divino',
      MagicItemGroup.pergaminho,
      todos: _Range(78, 81),
      naoArma: _Range(74, 79),
      tipo: _Range(66, 85),
    ),
    _Entry(
      'Pergaminho de Proteção',
      MagicItemGroup.pergaminho,
      todos: _Range(82, 83),
      naoArma: _Range(80, 81),
      tipo: _Range(86, 95),
    ),
    _Entry(
      'Mapa de Tesouro',
      MagicItemGroup.pergaminho,
      todos: _Range(84, 84),
      naoArma: _Range(82, 84),
      tipo: _Range(96, 100),
    ),
    _Entry(
      'Anel (Caótico)',
      MagicItemGroup.anel,
      todos: _Range(85, 85),
      naoArma: _Range(85, 85),
      tipo: _Range(1, 20),
      caoticos: _Range(82, 88),
    ),
    _Entry(
      'Anel de Proteção +1',
      MagicItemGroup.anel,
      todos: _Range(86, 86),
      naoArma: _Range(86, 86),
      tipo: _Range(21, 40),
    ),
    _Entry(
      'Anel do Controle de Animais',
      MagicItemGroup.anel,
      todos: _Range(87, 87),
      naoArma: _Range(87, 87),
      tipo: _Range(41, 60),
    ),
    _Entry(
      'Anel da Regeneração',
      MagicItemGroup.anel,
      todos: _Range(88, 88),
      naoArma: _Range(88, 88),
      tipo: _Range(61, 80),
    ),
    _Entry(
      'Anel da Invisibilidade',
      MagicItemGroup.anel,
      todos: _Range(89, 89),
      naoArma: _Range(89, 89),
      tipo: _Range(81, 100),
    ),
    _Entry(
      'Haste Caótica (Caótico)',
      MagicItemGroup.haste,
      todos: _Range(90, 90),
      naoArma: _Range(90, 90),
      tipo: _Range(1, 17),
      caoticos: _Range(89, 94),
    ),
    _Entry(
      'Varinha de Paralisação',
      MagicItemGroup.haste,
      todos: _Range(91, 91),
      naoArma: _Range(91, 91),
      tipo: _Range(18, 33),
    ),
    _Entry(
      'Varinha de Bolas de Fogo',
      MagicItemGroup.haste,
      todos: _Range(92, 92),
      naoArma: _Range(92, 92),
      tipo: _Range(34, 50),
    ),
    _Entry(
      'Cajado da Cura',
      MagicItemGroup.haste,
      todos: _Range(93, 93),
      naoArma: _Range(93, 93),
      tipo: _Range(51, 66),
    ),
    _Entry(
      'Cajado de Ataque',
      MagicItemGroup.haste,
      todos: _Range(94, 94),
      naoArma: _Range(94, 94),
      tipo: _Range(67, 83),
    ),
    _Entry(
      'Bastão do Cancelamento',
      MagicItemGroup.haste,
      todos: _Range(95, 95),
      naoArma: _Range(95, 95),
      tipo: _Range(84, 100),
    ),
    _Entry(
      'Sacola Devoradora (Caótico)',
      MagicItemGroup.outros,
      todos: _Range(96, 96),
      naoArma: _Range(96, 96),
      tipo: _Range(1, 20),
      caoticos: _Range(95, 100),
    ),
    _Entry(
      'Bola de Cristal',
      MagicItemGroup.outros,
      todos: _Range(97, 97),
      naoArma: _Range(97, 97),
      tipo: _Range(21, 40),
    ),
    _Entry(
      'Manto Élfico',
      MagicItemGroup.outros,
      todos: _Range(98, 98),
      naoArma: _Range(98, 98),
      tipo: _Range(41, 60),
    ),
    _Entry(
      'Botas Élficas',
      MagicItemGroup.outros,
      todos: _Range(99, 99),
      naoArma: _Range(99, 99),
      tipo: _Range(61, 80),
    ),
    _Entry(
      'Manoplas da Força do Ogro',
      MagicItemGroup.outros,
      todos: _Range(100, 100),
      naoArma: _Range(100, 100),
      tipo: _Range(81, 100),
    ),
  ];

  /// Faixas impressas da [column] (ou, com [grupo], da coluna Tipo dessa
  /// categoria), na ordem do livro: para o teste de cobertura da tabela.
  @visibleForTesting
  static List<(String, int, int)> faixas(
    MagicItemColumn? column, {
    MagicItemGroup? grupo,
  }) => [
    for (final e in _table)
      if (grupo == null ? e.rangeFor(column!) != null : e.group == grupo)
        if ((grupo == null ? e.rangeFor(column!) : e.tipo) case final f?)
          (e.name, f.min, f.max),
  ];

  /// Item da [column] para um resultado de 1d100 (1-100; 00 = 100).
  static String lookup(MagicItemColumn column, int d100) {
    _checkD100(d100);
    for (final entry in _table) {
      if (entry.rangeFor(column)?.contains(d100) ?? false) return entry.name;
    }
    throw StateError('Tabela A1.1 sem item para $column = $d100');
  }

  /// Item da coluna "Tipo" dentro da categoria [group].
  static String lookupTipo(MagicItemGroup group, int d100) {
    _checkD100(d100);
    for (final entry in _table) {
      if (entry.group == group && entry.tipo.contains(d100)) return entry.name;
    }
    throw StateError('Tabela A1.1 sem item para Tipo/$group = $d100');
  }

  /// Sorteia os itens de um resultado da Coluna 15 da Tabela 9.2.
  /// "2 Qualquer" devolve dois itens.
  static List<String> resolve(
    MagicItem item, {
    DiceRoller? dice,
    bool livroII = false,
  }) {
    final roller = dice ?? DiceRoller();
    return List.generate(
      item.count,
      (_) => resolveCategory(item.category, dice: roller, livroII: livroII),
    );
  }

  /// Sorteia um item de uma [category] (1d100 na coluna correspondente).
  /// Com [livroII], pela Tabela 8.2 do LB2 e a tabela do tipo (o item vem
  /// numa linha, com talento e cargas entre parênteses).
  static String resolveCategory(
    MagicItemCategory category, {
    DiceRoller? dice,
    bool livroII = false,
  }) {
    if (livroII) {
      return ItensMagicosLb2.sortear(category, dice ?? DiceRoller()).texto;
    }
    final d100 = (dice ?? DiceRoller()).rollDice(1, 100);
    switch (category) {
      case MagicItemCategory.any:
        return lookup(MagicItemColumn.todos, d100);
      case MagicItemCategory.anyNotWeapon:
        return lookup(MagicItemColumn.naoArma, d100);
      case MagicItemCategory.weapon:
        return lookup(MagicItemColumn.armas, d100);
      case MagicItemCategory.potion:
        return lookupTipo(MagicItemGroup.pocao, d100);
      case MagicItemCategory.scroll:
        return lookupTipo(MagicItemGroup.pergaminho, d100);
    }
  }

  static void _checkD100(int d100) {
    if (d100 < 1 || d100 > 100) {
      throw ArgumentError('1d100 deve estar entre 1 e 100: $d100');
    }
  }
}
