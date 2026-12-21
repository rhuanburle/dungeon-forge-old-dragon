// services/mesa/funil.dart
//
// Funil com ajudantes (Livro II, Apêndice III, p. 148 a 150): raça (Tabela
// A3.1), profissão anterior (A3.2) e o que se pilha dos corpos (A3.3).
// Também a contratação de ajudantes e o teste de lealdade de cada noite
// (Livro I, p. 77 e 78): o ajudante contratado é o mesmo do funil.

import '../../models/ficha.dart';
import '../../utils/dice_roller.dart';
import 'npc.dart';

/// Livro I, Tabela 1.1 (p. 15): modificador de atributo.
int modificadorDeAtributo(int valor) => switch (valor) {
  <= 3 => -3,
  <= 5 => -2,
  <= 8 => -1,
  <= 12 => 0,
  <= 14 => 1,
  <= 16 => 2,
  <= 18 => 3,
  _ => 4,
};

String _sinal(int n) => n > 0 ? '+$n' : (n < 0 ? '−${-n}' : '0');

/// O que a Tabela A3.1 dá a cada raça.
String caracteristicaDaRaca(RacaNpc r) => switch (r) {
  RacaNpc.halfling => 'Não usa armas grandes. Movimento 6 m.',
  RacaNpc.anao => 'Infravisão até 18 m. Não usa armas grandes. Movimento 6 m.',
  RacaNpc.elfo => 'Infravisão até 18 m. Movimento 9 m.',
  RacaNpc.humano => 'Movimento 9 m.',
  RacaNpc.meioElfo => 'Infravisão até 9 m. Movimento 9 m.',
  RacaNpc.gnomo => 'Infravisão até 18 m. Não usa armas grandes. Movimento 6 m.',
};

/// Livro II, Tabela A3.2 Profissões Anteriores (p. 149), pelo maior
/// resultado de cada faixa no 1d100. O livro imprime "79-90" para
/// Estudante, que se sobrepõe ao Cocheiro; a faixa certa é 89–90.
const _profissoes = <(int, String)>[
  (10, 'Vagabundo, lunático ou profeta do apocalipse'),
  (30, 'Camponês'),
  (45, 'Trabalhador braçal'),
  (48, 'Armeiro'),
  (51, 'Flecheiro'),
  (54, 'Pescador'),
  (57, 'Mateiro'),
  (60, 'Jogador'),
  (62, 'Cavalariço'),
  (64, 'Joalheiro'),
  (66, 'Curtidor'),
  (68, 'Calígrafo e desenhista'),
  (70, 'Cinzelador'),
  (72, 'Minerador'),
  (74, 'Marinheiro'),
  (76, 'Carpinteiro'),
  (78, 'Alfaiate ou tecelão'),
  (80, 'Cocheiro ou mecânico'),
  (82, 'Mercador'),
  (84, 'Ferreiro'),
  (86, 'Marceneiro'),
  (88, 'Taverneiro'),
  (90, 'Estudante'),
  (100, 'À escolha do jogador'),
];

String profissaoDoDado(int d) => _profissoes.firstWhere((p) => d <= p.$1).$2;

/// Livro II, Tabela A3.3 Equipamentos de Ajudantes (p. 150). Os dados de
/// quantidade entre colchetes são rolados ao sortear.
const _equipamentos = <(int, String)>[
  (2, 'Algibeira com [1d4] flechas'),
  (4, 'Água benta'),
  (5, 'Apito'),
  (6, 'Arpéu'),
  (7, 'Coberta de inverno'),
  (10, '15 metros de corda'),
  (12, 'Espelho'),
  (15, 'Ferramentas de ladrão'),
  (16, 'Giz'),
  (19, 'Grimório'),
  (21, 'Lamparina'),
  (23, 'Lanterna furta-fogo'),
  (25, 'Manto'),
  (35, 'Mochila'),
  (37, 'Odre vazio'),
  (39, '500 ml de óleo'),
  (40, 'Pá'),
  (41, 'Picareta'),
  (42, 'Pé de cabra'),
  (44, 'Pederneira'),
  (45, 'Porta-mapas'),
  (50, 'Ração de viagem'),
  (52, 'Saco de dormir'),
  (54, 'Saco de estopa'),
  (55, 'Símbolo divino'),
  (60, '[1d4+2] tochas'),
  (62, 'Vara de exploração'),
  (64, 'Vela'),
  (69, 'Escudo (CA +1)'),
  (72, 'Armadura acolchoada (CA +1)'),
  (75, 'Armadura de couro (CA +2)'),
  (77, 'Armadura de couro batido (CA +3)'),
  (78, 'Cota de malha (CA +4)'),
  (83, 'Adaga (dano 1d4)'),
  (86, 'Arco curto com [2d6+2] flechas (dano 1d6)'),
  (89, 'Espada curta (dano 1d6)'),
  (92, 'Lança (dano 1d6)'),
  (93, 'Espada longa (dano 1d8)'),
  (94, 'Machado (dano 1d8)'),
  (100, 'Um item desta tabela, à escolha'),
];

/// Atributos na ordem em que são rolados (3d6 em ordem).
const atributos = ['FOR', 'DES', 'CON', 'INT', 'SAB', 'CAR'];

class Ajudante implements Ficha {
  final NpcCompleto pessoa;

  /// 3d6 de cada atributo, na ordem de [atributos].
  final List<int> valores;
  final int dadoDaProfissao;

  const Ajudante({
    required this.pessoa,
    required this.valores,
    required this.dadoDaProfissao,
  });

  int mod(String atributo) =>
      modificadorDeAtributo(valores[atributos.indexOf(atributo)]);

  String get profissao => profissaoDoDado(dadoDaProfissao);

  /// 4 pontos de vida mais o modificador de CON, nunca menos de 1.
  int get pontosDeVida => (4 + mod('CON')).clamp(1, 99);

  /// Classe de armadura sem armadura: 10 mais o modificador de DES.
  int get ca => 10 + mod('DES');

  /// Dois idiomas, mais o modificador de INT, nunca menos de um.
  int get idiomas => (2 + mod('INT')).clamp(1, 99);

  @override
  String get titulo => '${pessoa.nome.nome}, ${profissao.toLowerCase()}';

  @override
  List<MapEntry<String, String>> campos() => [
    MapEntry(
      ['Raça e sexo', ?pessoa.rolagemDaRaca, ?pessoa.rolagemDoSexo].join(', '),
      '${pessoa.raca.rotulo}, ${pessoa.sexo.rotulo.toLowerCase()}. '
      '${caracteristicaDaRaca(pessoa.raca)}',
    ),
    MapEntry(
      'Nome, Livro II, 4.1, 1d6: ${pessoa.nome.dadoPrefixo} e '
      '${pessoa.nome.dadoSufixo}',
      pessoa.nome.nome,
    ),
    MapEntry(
      'Atributos, 3d6 em ordem',
      [
        for (var i = 0; i < atributos.length; i++)
          '${atributos[i]} ${valores[i]} '
              '(${_sinal(modificadorDeAtributo(valores[i]))})',
      ].join(', '),
    ),
    MapEntry(
      'Profissão anterior, Tabela A3.2, 1d100: $dadoDaProfissao',
      profissao,
    ),
    MapEntry(
      'Ficha',
      'PV $pontosDeVida, CA $ca, JPD ${4 + mod('DES')}, '
          'JPC ${4 + mod('CON')}, JPS ${4 + mod('SAB')}, $idiomas '
          '${idiomas == 1 ? 'idioma' : 'idiomas'}.',
    ),
    const MapEntry(
      'Arma',
      'Um item da profissão, improvisado como arma: 1d4 de dano.',
    ),
  ];
}

/// Três rolagens na Tabela A3.3 para cada ajudante que sobreviveu.
class Pilhagem implements Ficha {
  final String quem;
  final List<(int, String)> achados;

  const Pilhagem(this.quem, this.achados);

  @override
  String get titulo => 'Pilhagem de $quem';

  @override
  List<MapEntry<String, String>> campos() => [
    for (final (d, item) in achados) MapEntry('Tabela A3.3, 1d100: $d', item),
  ];
}

// ---------------------------------------------------------------------------
// Contratação e lealdade (Livro I, p. 77 e 78)
// ---------------------------------------------------------------------------

/// Quantos ajudantes um personagem contrata: o modificador de Carisma mais
/// um. Com Carisma 8 ou menos, nenhum (Livro I, p. 78).
int limiteDeAjudantes(int carisma) =>
    carisma <= 8 ? 0 : modificadorDeAtributo(carisma) + 1;

/// Cada ajudante custa 2 PP por semana (Livro I, p. 78); 10 PP são 1 PO.
String custoSemanalDosAjudantes(int quantos) {
  final pp = 2 * quantos;
  final po = pp ~/ 10;
  final resto = pp % 10;
  if (po == 0) return '$resto PP';
  return resto == 0 ? '$po PO' : '$po PO e $resto PP';
}

/// Como o empregador trata os ajudantes muda o moral deles, que é 7 na
/// ficha do ajudante (Livro I, p. 78).
enum TratoDoEmpregador {
  comum('Comum', 0),
  bondoso('Bondoso', 1),
  cruel('Cruel', -1);

  final String rotulo;
  final int ajuste;
  const TratoDoEmpregador(this.rotulo, this.ajuste);

  int get moral => 7 + ajuste;
}

/// O teste secreto de moral no fim de um dia: 2d6 para cada ajudante;
/// acima do moral, ele foge à noite ou na primeira chance.
class NoiteDeLealdade implements Ficha {
  final int dia;
  final int moral;
  final List<(Ajudante, int)> testes;

  const NoiteDeLealdade(this.dia, this.moral, this.testes);

  List<Ajudante> get ficam => [
    for (final (a, d) in testes)
      if (d <= moral) a,
  ];

  List<Ajudante> get fogem => [
    for (final (a, d) in testes)
      if (d > moral) a,
  ];

  @override
  String get titulo {
    final n = fogem.length;
    return 'Fim do dia $dia: '
        '${n == 0 ? 'ninguém foge' : '$n ${n == 1 ? 'foge' : 'fogem'}'}';
  }

  @override
  List<MapEntry<String, String>> campos() => [
    for (final (a, d) in testes)
      MapEntry(
        '${a.pessoa.nome.nome}, moral $moral, 2d6: $d',
        d <= moral ? 'Passa e fica.' : 'Falha e foge esta noite.',
      ),
  ];
}

/// O que o aprendiz leva no fim da aventura: 3d6 × 10 PO (Livro I, p. 77).
class PagamentoDeAprendiz implements Ficha {
  final int dado;
  const PagamentoDeAprendiz(this.dado);

  int get po => dado * 10;

  @override
  String get titulo => 'Parte do aprendiz: $po PO';

  @override
  List<MapEntry<String, String>> campos() => [
    MapEntry('3d6 × 10: $dado', '$po PO do tesouro da aventura.'),
    const MapEntry(
      'Lealdade',
      'Sem teste de moral diário. Conta na divisão do XP, sem acumular.',
    ),
  ];
}

class GeradorDeAjudantes {
  final DiceRoller _dados;
  final GeradorDeNpc _npc;

  GeradorDeAjudantes([DiceRoller? dados])
    : _dados = dados ?? DiceRoller(),
      _npc = GeradorDeNpc(dados);

  /// Um ajudante: raça pela A3.1 (1d6, ou 1d8 com as raças do Livro II),
  /// sexo, nome, 3d6 em ordem e profissão anterior.
  Ajudante ajudante({bool comRacasDoLivroII = false}) {
    final (raca, rolagemDaRaca) = _npc.racaAleatoria(
      comRacasDoLivroII: comRacasDoLivroII,
    );
    final (sexo, rolagemDoSexo) = _npc.sexoAleatorio();
    final nome = _npc.nome(raca, sexo);
    final valores = [for (final _ in atributos) _dados.rollDice(3, 6)];
    final profissao = _dados.rollDice(1, 100);
    return Ajudante(
      pessoa: NpcCompleto(
        raca: raca,
        sexo: sexo,
        rolagemDaRaca: rolagemDaRaca,
        rolagemDoSexo: rolagemDoSexo,
        nome: nome,
        fonte: FonteDosTracos.livroI,
        aparencia: const [],
        personalidade: const [],
      ),
      valores: valores,
      dadoDaProfissao: profissao,
    );
  }

  /// Livro I, p. 78: no fim de cada dia, um teste de moral (2d6) para
  /// cada ajudante contratado.
  NoiteDeLealdade fimDoDia(
    int dia,
    List<Ajudante> ajudantes,
    TratoDoEmpregador trato,
  ) => NoiteDeLealdade(dia, trato.moral, [
    for (final a in ajudantes) (a, _dados.rollDice(2, 6)),
  ]);

  PagamentoDeAprendiz pagamentoDeAprendiz() =>
      PagamentoDeAprendiz(_dados.rollDice(3, 6));

  /// Livro II, p. 150: cada sobrevivente rola três vezes na A3.3 (o livro
  /// diz A3.2 nesse trecho, mas a tabela de equipamento é a A3.3).
  Pilhagem pilhar(String quem) =>
      Pilhagem(quem, [for (var i = 0; i < 3; i++) _equipamento()]);

  (int, String) _equipamento() {
    final d = _dados.rollDice(1, 100);
    final item = _equipamentos.firstWhere((e) => d <= e.$1).$2;
    return (d, _resolverQuantidades(item));
  }

  /// Troca "[1d4+2]" por "1d4+2 (5)".
  String _resolverQuantidades(String item) =>
      item.replaceAllMapped(RegExp(r'\[(\d+)d(\d+)(?:\+(\d+))?\]'), (m) {
        final vezes = int.parse(m[1]!);
        final lados = int.parse(m[2]!);
        final soma = int.parse(m[3] ?? '0');
        final total = _dados.rollDice(vezes, lados) + soma;
        return '$total (${m[0]!.substring(1, m[0]!.length - 1)})';
      });
}
