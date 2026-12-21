// utils/espada_inteligente.dart
//
// A mente de uma espada inteligente: OD2 Livro II, Tabela 8.4 (p.107) e
// os poderes de detecção e maiores (pp.108–109). Sai quando o talento da
// Tabela 8.3 dá 00 (itens_magicos_lb2.dart).

import 'dice_roller.dart';

class EspadaInteligente {
  /// 1d6+6.
  final int inteligencia;

  /// Idiomas que a espada fala; zero é a que só se comunica por empatia.
  final int idiomas;
  final List<String> deteccao;
  final List<String> poderesMaiores;

  /// A amaldiçoada é caótica; nas outras o livro deixa o alinhamento,
  /// como a personalidade, com o Mestre (p.107).
  final bool caotica;

  const EspadaInteligente({
    required this.inteligencia,
    required this.idiomas,
    required this.deteccao,
    required this.poderesMaiores,
    this.caotica = false,
  });

  /// Tabela 8.4, por Inteligência: lados do dado de idiomas (0 = empatia),
  /// poderes de detecção e poderes maiores.
  static const Map<int, (int, int, int)> _tabela84 = {
    7: (0, 1, 0),
    8: (0, 2, 0),
    9: (0, 3, 0),
    10: (3, 3, 0),
    11: (4, 3, 0),
    12: (6, 3, 1),
  };

  /// Poderes de detecção, 1d8 (p.108).
  static const _deteccao = [
    'Detectar Alinhamento',
    'Detectar Armadilhas',
    'Detectar Desníveis',
    'Detectar Gemas',
    'Detectar Invisibilidade',
    'Detectar Magia',
    'Detectar Metal',
    'Detectar Portas Secretas',
  ];

  /// Poderes maiores, 1d12 (pp.108–109).
  static const _maiores = [
    'Clariaudiência',
    'Clarividência',
    'Regenerar',
    'Dano Extra',
    'Ilusão',
    'Levitação',
    'Percepção Extrassensorial',
    'Telecinesia',
    'Telepatia',
    'Teleporte',
    'Visão de Raio X',
    'Voo',
  ];

  /// Int 1d6+6, idiomas e poderes pela Tabela 8.4. Um poder que se repete
  /// é jogado de novo: a espada tem a quantidade da tabela, todos
  /// diferentes.
  static EspadaInteligente sortear(DiceRoller dados, {bool caotica = false}) {
    final inteligencia = dados.rollDice(1, 6) + 6;
    final (ladosIdiomas, nDeteccao, nMaiores) = _tabela84[inteligencia]!;
    final idiomas = ladosIdiomas == 0 ? 0 : dados.rollDice(1, ladosIdiomas);
    return EspadaInteligente(
      inteligencia: inteligencia,
      idiomas: idiomas,
      deteccao: _distintos(_deteccao, nDeteccao, dados),
      poderesMaiores: _distintos(_maiores, nMaiores, dados),
      caotica: caotica,
    );
  }

  static List<String> _distintos(
    List<String> lista,
    int quantos,
    DiceRoller dados,
  ) {
    final saiu = <String>[];
    while (saiu.length < quantos) {
      final p = lista[dados.rollDice(1, lista.length) - 1];
      if (!saiu.contains(p)) saiu.add(p);
    }
    return saiu;
  }

  List<MapEntry<String, String>> detalhes() => [
    MapEntry('Inteligência', '$inteligencia'),
    MapEntry(
      'Comunicação',
      idiomas == 0
          ? 'empatia'
          : 'fala, $idiomas ${idiomas == 1 ? 'idioma' : 'idiomas'}',
    ),
    MapEntry('Detecção', deteccao.join(', ')),
    if (poderesMaiores.isNotEmpty)
      MapEntry('Poder maior', poderesMaiores.join(', ')),
    MapEntry('Alinhamento', caotica ? 'caótica' : 'à escolha do Mestre'),
  ];
}
