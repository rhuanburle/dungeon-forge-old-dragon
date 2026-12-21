// utils/itens_magicos_lb2.dart
//
// Itens mágicos do OD2 Livro II, Tabelas 8.2 a 8.11 (pp. 104–123): a lista
// completa, que amplia a A1.1 do Livro I (magic_item_resolver.dart). Aqui
// só os nomes, as faixas e os dados que o Mestre rola ao achar o item
// (cargas, quantidade, talento); o efeito de cada um fica no livro. A
// mente das espadas inteligentes (Tabela 8.4) está em espada_inteligente.dart.

import 'package:flutter/foundation.dart' show visibleForTesting;

import '../enums/table_enums.dart';
import '../models/ficha.dart';
import 'dice_roller.dart';
import 'espada_inteligente.dart';

/// Os grupos da Tabela 8.2, cada um com a sua tabela.
enum TipoDeItemMagico {
  espada('Espada', 'Tabela 8.3, p.105'),
  outraArma('Outra arma', 'Tabela 8.5, p.109'),
  armadura('Armadura', 'Tabela 8.6, p.112'),
  pocao('Poção', 'Tabela 8.7, p.114'),
  pergaminho('Pergaminho', 'Tabela 8.8, p.116'),
  anel('Anel', 'Tabela 8.9, p.118'),
  haste('Haste mágica', 'Tabela 8.10, p.120'),
  geral('Item mágico geral', 'Tabela 8.11, p.123');

  const TipoDeItemMagico(this.rotulo, this.tabela);
  final String rotulo;
  final String tabela;
}

/// Um item sorteado: o nome e o que mais saiu nos dados.
class ItemMagicoLb2 implements Ficha {
  final TipoDeItemMagico tipo;
  final String nome;

  /// Talento, cargas, quantidade: o que não cabe no nome.
  final List<MapEntry<String, String>> detalhes;

  const ItemMagicoLb2(this.tipo, this.nome, [this.detalhes = const []]);

  /// Uma linha só, para o tesouro: "Varinha do Medo (cargas: 9)".
  String get texto => detalhes.isEmpty
      ? nome
      : '$nome (${detalhes.map((d) => '${d.key.toLowerCase()}: ${d.value}').join('; ')})';

  @override
  String get titulo => nome;

  @override
  List<MapEntry<String, String>> campos() => [
    MapEntry('Tipo', tipo.rotulo),
    ...detalhes,
    MapEntry('Fonte', 'LB2 ${tipo.tabela}'),
  ];
}

/// Uma tabela de 1d100 escrita pelo fim de cada faixa: (20, x) cobre do
/// fim da faixa anterior + 1 até 20. Assim não sobra buraco entre faixas.
typedef _Tabela<T> = List<(int, T)>;

T _linha<T>(_Tabela<T> tabela, int d100) {
  if (d100 < 1 || d100 > 100) throw RangeError.range(d100, 1, 100, 'd100');
  for (final (ate, valor) in tabela) {
    if (d100 <= ate) return valor;
  }
  throw StateError('Tabela sem linha para $d100');
}

/// Arma ou armadura com o gênero, para "Amaldiçoado" ou "Amaldiçoada".
class _Peca {
  final String nome;
  final bool masculino;
  const _Peca(this.nome, {this.masculino = false});
}

/// Grupos de talento especial das armas (LB2 pp. 110–111).
enum _GrupoDeArma {
  adaga,
  haste,
  arremesso,
  contusao,
  pancada,
  machado,
  projetil,
}

class _Arma extends _Peca {
  final _GrupoDeArma grupo;

  /// Quantidade de flechas ou de munição: (dados, lados, soma).
  final (int, int, int)? quantidade;
  final String? rotuloDaQuantidade;

  const _Arma(
    super.nome,
    this.grupo, {
    super.masculino,
    this.quantidade,
    this.rotuloDaQuantidade,
  });
}

class ItensMagicosLb2 {
  ItensMagicosLb2._();

  // Tabela 8.2, Itens Mágicos (p.104).
  static const _Tabela<TipoDeItemMagico> _qualquer = [
    (20, TipoDeItemMagico.espada),
    (30, TipoDeItemMagico.outraArma),
    (40, TipoDeItemMagico.armadura),
    (65, TipoDeItemMagico.pocao),
    (85, TipoDeItemMagico.pergaminho),
    (90, TipoDeItemMagico.anel),
    (95, TipoDeItemMagico.haste),
    (100, TipoDeItemMagico.geral),
  ];
  static const _Tabela<TipoDeItemMagico> _naoArma = [
    (14, TipoDeItemMagico.armadura),
    (50, TipoDeItemMagico.pocao),
    (85, TipoDeItemMagico.pergaminho),
    (90, TipoDeItemMagico.anel),
    (95, TipoDeItemMagico.haste),
    (100, TipoDeItemMagico.geral),
  ];
  static const _Tabela<TipoDeItemMagico> _apenasArma = [
    (65, TipoDeItemMagico.espada),
    (100, TipoDeItemMagico.outraArma),
  ];

  // Tabela 8.3, Espadas Mágicas (p.105). O Montante é a única masculina.
  static const _Tabela<_Peca> _espadas = [
    (79, _Peca('Espada Longa')),
    (89, _Peca('Espada Curta')),
    (94, _Peca('Cimitarra')),
    (99, _Peca('Espada Bastarda')),
    (100, _Peca('Montante', masculino: true)),
  ];

  /// Bônus da espada e quanto ele soma ao dado do talento.
  static const _Tabela<(int, int)> _bonusDaEspada = [
    (3, (-2, 0)),
    (10, (-1, 0)),
    (64, (1, 0)),
    (84, (2, 0)),
    (94, (3, 5)),
    (99, (4, 10)),
    (100, (5, 20)),
  ];

  static const _inteligente = 'Inteligente';
  static const _Tabela<String?> _talentosDaEspada = [
    (59, null),
    (62, 'Matadora de licantropos'),
    (65, 'Matadora de orcs'),
    (68, 'Matadora de mortos-vivos'),
    (71, 'Matadora de usuários de magia'),
    (74, 'Matadora de gigantes'),
    (77, 'Matadora de regeneradores'),
    (79, 'Matadora de dragões'),
    (81, 'Matadora de extraplanares'),
    (83, 'Defensora'),
    (85, 'da Cura'),
    (87, 'de Drenar Energia'),
    (89, 'da Luz'),
    (91, 'Flamejante'),
    (93, 'Gélida'),
    (95, 'da Respiração'),
    (97, 'da Velocidade'),
    (99, 'Vorpal'),
    (100, _inteligente),
  ];

  // Tabela 8.5, Armas Mágicas (p.109).
  static const _Tabela<_Arma> _armas = [
    (
      3,
      _Arma(
        'Flecha de Guerra',
        _GrupoDeArma.projetil,
        quantidade: (2, 6, 6),
        rotuloDaQuantidade: 'Unidades',
      ),
    ),
    (4, _Arma('Arco Curto', _GrupoDeArma.projetil, masculino: true)),
    (5, _Arma('Arco Longo', _GrupoDeArma.projetil, masculino: true)),
    (6, _Arma('Besta de Mão', _GrupoDeArma.projetil)),
    (7, _Arma('Besta', _GrupoDeArma.projetil)),
    (
      9,
      _Arma(
        'Funda',
        _GrupoDeArma.projetil,
        quantidade: (2, 10, 4),
        rotuloDaQuantidade: 'Munição',
      ),
    ),
    (19, _Arma('Adaga', _GrupoDeArma.adaga)),
    (21, _Arma('Alabarda', _GrupoDeArma.haste)),
    (23, _Arma('Azagaia', _GrupoDeArma.arremesso)),
    (25, _Arma('Bordão/Cajado', _GrupoDeArma.contusao, masculino: true)),
    (30, _Arma('Lança', _GrupoDeArma.arremesso)),
    (40, _Arma('Lança Longa', _GrupoDeArma.haste)),
    (50, _Arma('Maça', _GrupoDeArma.pancada)),
    (60, _Arma('Machado', _GrupoDeArma.machado, masculino: true)),
    (65, _Arma('Machado de Arremesso', _GrupoDeArma.machado, masculino: true)),
    (80, _Arma('Machado de Batalha', _GrupoDeArma.machado, masculino: true)),
    (85, _Arma('Mangual', _GrupoDeArma.pancada, masculino: true)),
    (95, _Arma('Martelo de Batalha', _GrupoDeArma.pancada, masculino: true)),
    (98, _Arma('Pique', _GrupoDeArma.haste, masculino: true)),
    (100, _Arma('Porrete/Clava', _GrupoDeArma.contusao, masculino: true)),
  ];

  /// Bônus de armas e armaduras (Tabelas 8.5 e 8.6): iguais.
  static const _Tabela<(int, int)> _bonusAte3 = [
    (3, (-2, 0)),
    (10, (-1, 0)),
    (74, (1, 0)),
    (94, (2, 0)),
    (100, (3, 5)),
  ];

  /// Talentos especiais das armas (pp. 110–111), na ordem do dado.
  static const Map<_GrupoDeArma, List<String>> _talentosDaArma = {
    _GrupoDeArma.adaga: ['Prata', 'Retorno', 'Crítica', 'Flamejante'],
    _GrupoDeArma.haste: ['Desarme', 'Defensora', 'Vigilante'],
    _GrupoDeArma.arremesso: ['Retorno', 'Desarme', 'Defensora'],
    _GrupoDeArma.contusao: ['Defensora', 'Curadora', 'Desarme'],
    _GrupoDeArma.pancada: ['Retorno', 'Explosão', 'Voo', 'Desarme'],
    _GrupoDeArma.machado: ['Crítica', 'Velocidade', 'Arremesso', 'Matador'],
    _GrupoDeArma.projetil: [
      'Atordoamento',
      'Desarme',
      'Penetrante',
      'Explosão',
    ],
  };

  /// Inimigos do machado matador, 1d4 (p.111).
  static const _inimigosDoMachado = [
    'orcs',
    'mortos-vivos',
    'gigantes',
    'usuários de magia',
  ];

  // Tabela 8.6, Armaduras Mágicas (p.112).
  static const _Tabela<_Peca> _armaduras = [
    (40, _Peca('Escudo', masculino: true)),
    (45, _Peca('Armadura Acolchoada')),
    (50, _Peca('Armadura de Couro')),
    (55, _Peca('Armadura de Couro Batido')),
    (85, _Peca('Cota de Malha')),
    (95, _Peca('Armadura de Placas')),
    (100, _Peca('Armadura Completa')),
  ];
  static const _Tabela<String?> _talentosDaArmadura = [
    (93, null),
    (94, 'Absorção'),
    (95, 'Velocidade'),
    (96, 'Curadora'),
    (97, 'Retribuição'),
    (98, 'Invisibilidade'),
    (99, 'Reflexão'),
    (100, 'Projéteis'),
  ];

  // Tabela 8.7, Poções (p.114). Os nomes completos são os das descrições.
  static const _controle = 'Poção de Controle';
  static const _Tabela<String> _pocoes = [
    (5, 'Poção Amaldiçoada (Caótica)'),
    (15, 'Poção Placebo (Caótica)'),
    (50, 'Poção de Cura'),
    (64, _controle),
    (66, 'Poção da Diminuição'),
    (68, 'Poção da Forma Gasosa'),
    (70, 'Poção da Força Gigante'),
    (72, 'Poção do Crescimento'),
    (74, 'Poção da Invisibilidade'),
    (76, 'Veneno'),
    (78, 'Antídoto'),
    (80, 'Poção de Defesa'),
    (82, 'Poção da Metamorfose'),
    (84, 'Poção da Velocidade'),
    (86, 'Poção da Clarividência'),
    (88, 'Poção da Percepção Extrassensorial'),
    (90, 'Poção da Resistência ao Fogo'),
    (92, 'Poção do Voo'),
    (94, 'Poção do Heroísmo'),
    (96, 'Poção de Respirar na Água'),
    (98, 'Poção da Sorte'),
    (100, 'Poção do Salto'),
  ];

  // Tabela 8.8, Pergaminhos (p.116).
  static const _Tabela<String> _pergaminhos = [
    (15, 'Pergaminho Amaldiçoado (Caótico)'),
    (30, 'Pergaminho Arcano (1 círculo)'),
    (40, 'Pergaminho Arcano (3 círculos)'),
    (45, 'Pergaminho Arcano (4 círculos)'),
    (48, 'Pergaminho Arcano (7 círculos)'),
    (50, 'Pergaminho Arcano (9 círculos)'),
    (60, 'Pergaminho Divino (1 círculo)'),
    (63, 'Pergaminho Divino (3 círculos)'),
    (65, 'Pergaminho Divino (7 círculos)'),
    (67, 'Pergaminho de Proteção (Caos)'),
    (69, 'Pergaminho de Proteção (Ordem)'),
    (71, 'Pergaminho de Proteção (Magia)'),
    (73, 'Pergaminho de Proteção (Mortos-vivos)'),
    (74, 'Pergaminho de Proteção (Licantropos)'),
    (75, 'Pergaminho de Proteção (Elementais)'),
    (78, 'Mapa do Tesouro (tipo A)'),
    (81, 'Mapa do Tesouro (tipo B)'),
    (84, 'Mapa do Tesouro (tipo C)'),
    (87, 'Mapa do Tesouro (tipo D)'),
    (90, 'Mapa do Tesouro (tipo E)'),
    (93, 'Mapa do Tesouro (tipo F)'),
    (96, 'Mapa do Tesouro (tipo G)'),
    (99, 'Mapa do Tesouro (tipo H)'),
    (100, 'Mapa do Tesouro (tipo M)'),
  ];

  // Tabela 8.9, Anéis (p.118). O livro imprime 88-89 e depois "91-91",
  // sem o 90; ele fica com o Anel da Anti-Ilusão, como nas outras faixas
  // de dois números.
  static const _armazenar = 'Anel de Armazenar Magias';
  static const _Tabela<String> _aneis = [
    (15, 'Anel Amaldiçoado (Caótico)'),
    (45, 'Anel de Proteção +1'),
    (65, 'Anel de Proteção +2'),
    (68, 'Anel de Proteção +3'),
    (69, 'Anel de Proteção +4'),
    (71, 'Anel do Controle de Animais'),
    (73, 'Anel do Controle de Humanos'),
    (75, 'Anel do Controle de Plantas'),
    (77, 'Anel da Regeneração'),
    (79, 'Anel da Invisibilidade'),
    (81, 'Anel da Resistência ao Fogo'),
    (83, 'Anel da Telecinesia'),
    (85, 'Anel de Andar sobre as Águas'),
    (87, 'Anel de Refletir Magias'),
    (89, _armazenar),
    (91, 'Anel da Anti-Ilusão'),
    (93, 'Anel da Verdade'),
    (95, 'Anel do Ouro de Tolo'),
    (97, 'Anel da Santidade'),
    (99, 'Anel da Visão de Raio X'),
    (100, 'Anel do Desejo'),
  ];

  // Tabela 8.10, Hastes Mágicas (p.120). Nulo é a Haste Amaldiçoada.
  static const _Tabela<String?> _hastes = [
    (15, null),
    (22, 'Varinha de Detecção de Inimigos'),
    (30, 'Varinha de Detecção de Magia'),
    (37, 'Varinha de Detecção de Armadilhas'),
    (44, 'Varinha de Paralisação'),
    (51, 'Varinha de Bolas de Fogo'),
    (58, 'Varinha do Medo'),
    (65, 'Varinha do Congelamento'),
    (72, 'Varinha da Ilusão'),
    (79, 'Varinha do Relâmpago'),
    (86, 'Varinha da Transformação'),
    (88, 'Cajado da Cura'),
    (90, 'Cajado de Ataque'),
    (92, 'Cajado da Serpente'),
    (94, 'Cajado da Anulação'),
    (96, 'Cajado do Controle'),
    (97, 'Bastão do Governante'),
    (98, 'Bastão do Bloqueio'),
    (99, 'Bastão do Armamento'),
    (100, 'Bastão do Cancelamento'),
  ];

  // Tabela 8.11, Itens Mágicos Gerais (p.123). O Baralho das Maravilhas
  // é caótico pela descrição (p.122), não pela tabela.
  static const _Tabela<String> _gerais = [
    (4, 'Livro dos Grandes Feitos'),
    (8, 'Bestiário: o Livro dos Monstros'),
    (12, 'Grande Livro da Conjuração'),
    (16, 'Medalhão da PES'),
    (20, 'Camafeu do Aprisionamento'),
    (24, 'Manto do Deslocamento'),
    (28, 'Manto Élfico'),
    (32, 'Bota da Levitação'),
    (36, 'Botas Élficas'),
    (40, 'Manoplas da Força do Ogro'),
    (44, 'Elmo da Mudança de Alinhamento (Caótico)'),
    (48, 'Cinto da Força do Gigante'),
    (52, 'Elmo da Telepatia'),
    (56, 'Tambores do Pânico'),
    (60, 'Trombeta da Destruição'),
    (64, 'Sacola Devoradora (Caótico)'),
    (68, 'Sacola Guardiã'),
    (72, 'Buraco Portátil'),
    (76, 'Corda da Escalada'),
    (80, 'Vassoura de Voo'),
    (84, 'Bola de Cristal'),
    (88, 'Baralho das Maravilhas (Caótico)'),
    (92, 'Baralho da Navegação Planar'),
    (96, 'Garrafa do Gênio'),
    (100, 'Tapete Voador'),
  ];

  /// O fim de cada faixa, por tabela: para o teste de cobertura.
  @visibleForTesting
  static Map<String, List<int>> get limites {
    List<int> fins(_Tabela<Object?> t) => [for (final (ate, _) in t) ate];
    return {
      '8.2 qualquer': fins(_qualquer),
      '8.2 não arma': fins(_naoArma),
      '8.2 apenas arma': fins(_apenasArma),
      '8.3 tipo': fins(_espadas),
      '8.3 bônus': fins(_bonusDaEspada),
      '8.3 talento': fins(_talentosDaEspada),
      '8.5 tipo': fins(_armas),
      '8.5 bônus': fins(_bonusAte3),
      '8.6 tipo': fins(_armaduras),
      '8.6 talento': fins(_talentosDaArmadura),
      '8.7': fins(_pocoes),
      '8.8': fins(_pergaminhos),
      '8.9': fins(_aneis),
      '8.10': fins(_hastes),
      '8.11': fins(_gerais),
    };
  }

  /// Tipo do item pela coluna da Tabela 8.2. Poção e pergaminho (as
  /// colunas da Tabela 9.2 do LB1 que pedem só um tipo) não passam por ela.
  static TipoDeItemMagico tipoNaTabela82(MagicItemCategory coluna, int d100) =>
      switch (coluna) {
        MagicItemCategory.any => _linha(_qualquer, d100),
        MagicItemCategory.anyNotWeapon => _linha(_naoArma, d100),
        MagicItemCategory.weapon => _linha(_apenasArma, d100),
        MagicItemCategory.potion => TipoDeItemMagico.pocao,
        MagicItemCategory.scroll => TipoDeItemMagico.pergaminho,
      };

  /// Um item da [coluna]: 1d100 na Tabela 8.2 e depois na do tipo.
  static ItemMagicoLb2 sortear(MagicItemCategory coluna, DiceRoller dados) {
    final tipo = switch (coluna) {
      MagicItemCategory.potion => TipoDeItemMagico.pocao,
      MagicItemCategory.scroll => TipoDeItemMagico.pergaminho,
      _ => tipoNaTabela82(coluna, _d100(dados)),
    };
    return doTipo(tipo, dados);
  }

  static ItemMagicoLb2 doTipo(TipoDeItemMagico tipo, DiceRoller dados) =>
      switch (tipo) {
        TipoDeItemMagico.espada => espada(dados),
        TipoDeItemMagico.outraArma => arma(dados),
        TipoDeItemMagico.armadura => armadura(dados),
        TipoDeItemMagico.pocao => pocao(dados),
        TipoDeItemMagico.pergaminho => pergaminho(dados),
        TipoDeItemMagico.anel => anel(dados),
        TipoDeItemMagico.haste => haste(dados),
        TipoDeItemMagico.geral => geral(dados),
      };

  /// Tabela 8.3: tipo, bônus e talento, um 1d100 cada. O bônus +3 a +5
  /// soma ao dado do talento. No 00 a espada é inteligente e o dado do
  /// talento é jogado de novo, sem a soma (o exemplo da p.107 é uma +2);
  /// outro 00 aí é jogado de novo. Depois vem a mente da espada (Tabela
  /// 8.4).
  static ItemMagicoLb2 espada(DiceRoller dados) {
    final peca = _linha(_espadas, _d100(dados));
    final (bonus, soma) = _linha(_bonusDaEspada, _d100(dados));
    final talentos = <String>[];
    var talento = _linha(_talentosDaEspada, _comSoma(_d100(dados), soma));
    final inteligente = talento == _inteligente;
    if (inteligente) {
      talentos.add(_inteligente);
      do {
        talento = _linha(_talentosDaEspada, _d100(dados));
      } while (talento == _inteligente);
    }
    if (talento != null) talentos.add(talento);
    return ItemMagicoLb2(TipoDeItemMagico.espada, _nomeComBonus(peca, bonus), [
      if (talentos.isNotEmpty) MapEntry('Talento', talentos.join(', ')),
      if (inteligente)
        ...EspadaInteligente.sortear(dados, caotica: bonus < 0).detalhes(),
    ]);
  }

  /// Tabela 8.5: tipo (com a quantidade das flechas e da munição), bônus
  /// e talento; no 91-00 o talento vem da lista do tipo da arma.
  static ItemMagicoLb2 arma(DiceRoller dados) {
    final arma = _linha(_armas, _d100(dados));
    final detalhes = <MapEntry<String, String>>[];
    if (arma.quantidade case (final n, final lados, final soma)) {
      final total = dados.rollDice(n, lados) + soma;
      final rotulo = arma.rotuloDaQuantidade!;
      detalhes.add(
        MapEntry(rotulo, rotulo == 'Munição' ? '$total unidades' : '$total'),
      );
    }
    final (bonus, soma) = _linha(_bonusAte3, _d100(dados));
    if (_comSoma(_d100(dados), soma) >= 91) {
      final lista = _talentosDaArma[arma.grupo]!;
      var talento = lista[dados.rollDice(1, lista.length) - 1];
      if (talento == 'Matador') {
        talento = 'Matador de ${_inimigosDoMachado[dados.rollDice(1, 4) - 1]}';
      } else if (talento == 'Arremesso' &&
          arma.nome == 'Machado de Arremesso') {
        // Já é de arremesso: fica com o Retorno do martelo (p.111).
        talento = 'Retorno';
      }
      detalhes.add(MapEntry('Talento', talento));
    }
    return ItemMagicoLb2(
      TipoDeItemMagico.outraArma,
      _nomeComBonus(arma, bonus),
      detalhes,
    );
  }

  /// Tabela 8.6: tipo, bônus e talento; o +3 soma 5 ao dado do talento.
  static ItemMagicoLb2 armadura(DiceRoller dados) {
    final peca = _linha(_armaduras, _d100(dados));
    final (bonus, soma) = _linha(_bonusAte3, _d100(dados));
    final talento = _linha(_talentosDaArmadura, _comSoma(_d100(dados), soma));
    return ItemMagicoLb2(
      TipoDeItemMagico.armadura,
      _nomeComBonus(peca, bonus),
      [if (talento != null) MapEntry('Talento', talento)],
    );
  }

  /// Tabela 8.7. A Poção de Controle tem três versões, 1d6 (p.114): 1-3
  /// animais, 4-5 plantas, 6 humanos.
  static ItemMagicoLb2 pocao(DiceRoller dados) {
    var nome = _linha(_pocoes, _d100(dados));
    if (nome == _controle) {
      final d = dados.rollDice(1, 6);
      nome =
          '$_controle de ${d <= 3
              ? 'Animais'
              : d <= 5
              ? 'Plantas'
              : 'Humanos'}';
    }
    return ItemMagicoLb2(TipoDeItemMagico.pocao, nome);
  }

  /// Tabela 8.8.
  static ItemMagicoLb2 pergaminho(DiceRoller dados) => ItemMagicoLb2(
    TipoDeItemMagico.pergaminho,
    _linha(_pergaminhos, _d100(dados)),
  );

  /// Tabela 8.9. O Anel de Armazenar Magias vem com 1d6 magias, e 1 em
  /// 1d6 de serem divinas (p.118).
  static ItemMagicoLb2 anel(DiceRoller dados) {
    final nome = _linha(_aneis, _d100(dados));
    if (nome != _armazenar) return ItemMagicoLb2(TipoDeItemMagico.anel, nome);
    final n = dados.rollDice(1, 6);
    final divinas = dados.rollDice(1, 6) == 1;
    final tipo = divinas ? 'divina' : 'arcana';
    return ItemMagicoLb2(TipoDeItemMagico.anel, nome, [
      MapEntry('Magias guardadas', '$n ${n == 1 ? tipo : '${tipo}s'}'),
    ]);
  }

  /// Tabela 8.10. A Haste Amaldiçoada joga de novo ignorando 01-15
  /// (p.120). Cargas ao achar (p.120): varinhas 2d10, bastões 1d10,
  /// cajados 3d10; o Cajado da Cura e o da Serpente não têm cargas, e o
  /// Bastão do Cancelamento tem uma só (p.121).
  static ItemMagicoLb2 haste(DiceRoller dados) {
    var nome = _linha(_hastes, _d100(dados));
    final amaldicoada = nome == null;
    while (nome == null) {
      nome = _linha(_hastes, _d100(dados));
    }
    final int? cargas = switch (nome) {
      'Cajado da Cura' || 'Cajado da Serpente' => null,
      'Bastão do Cancelamento' => 1,
      _ when nome.startsWith('Varinha') => dados.rollDice(2, 10),
      _ when nome.startsWith('Cajado') => dados.rollDice(3, 10),
      _ => dados.rollDice(1, 10),
    };
    if (amaldicoada) {
      nome = nome.startsWith('Varinha')
          ? '$nome Amaldiçoada (Caótica)'
          : '$nome Amaldiçoado (Caótico)';
    }
    return ItemMagicoLb2(TipoDeItemMagico.haste, nome, [
      if (cargas != null) MapEntry('Cargas', '$cargas'),
    ]);
  }

  /// Tabela 8.11.
  static ItemMagicoLb2 geral(DiceRoller dados) =>
      ItemMagicoLb2(TipoDeItemMagico.geral, _linha(_gerais, _d100(dados)));

  static int _d100(DiceRoller dados) => dados.rollDice(1, 100);

  /// A soma do bônus no dado do talento não passa do 00.
  static int _comSoma(int d100, int soma) => (d100 + soma).clamp(1, 100);

  static String _nomeComBonus(_Peca peca, int bonus) {
    if (bonus > 0) return '${peca.nome} +$bonus';
    final maldicao = peca.masculino
        ? 'Amaldiçoado (Caótico)'
        : 'Amaldiçoada (Caótica)';
    return '${peca.nome} $bonus $maldicao';
  }
}
