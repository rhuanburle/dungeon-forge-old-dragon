// services/mesa/modo_legado.dart
//
// Modo Legado: argumento de aventura (Livro II, Tabela 9.10, p. 136),
// pontos de vitória (p. 135) e Turnos de Legado (Tabelas 9.11 a 9.14,
// p. 137 a 139).

import '../../models/ficha.dart';
import '../../utils/dice_roller.dart';

// ---------------------------------------------------------------------------
// Aventuras do Modo Legado
// ---------------------------------------------------------------------------

const _temas = [
  'Defesa',
  'Espionagem',
  'Monstros',
  'Investigação',
  'Invasão',
  'Intriga',
  'Perseguição',
  'Exploração',
  'Resgate',
  'Administração',
];

const _ameacas = [
  'Dragões',
  'Horda goblinoide',
  'Exército inimigo',
  'Cultista poderoso',
  'Mago fora de controle',
  'Peste',
  'Dissidente político',
  'Criatura extraplanar',
  'Item mágico poderoso',
  'Morto-vivo poderoso',
];

const _lugares = [
  'No seu domínio',
  'No reino inteiro',
  'No reino vizinho',
  'Em outro plano',
  'Num reino distante',
  'Numa terra desconhecida',
  'Numa ilha remota',
  'Na capital do reino',
  'Num reino inimigo',
  'No subterrâneo',
];

/// Como ler cada tema com a ameaça e o lugar (p. 136), em poucas palavras.
const _leituraDoTema = [
  'Proteger o lugar contra a ameaça.',
  'Descobrir um segredo antes que a ameaça atinja um lugar importante.',
  'Monstros estão no centro do problema, mesmo sem ser o inimigo principal.',
  'Investigar a ameaça que cresce no lugar.',
  'Uma invasão às terras do domínio ou de um aliado está para começar; o '
      'lugar guarda a saída.',
  'Política na corte: a ameaça é o pano de fundo, a causa ou a ferramenta.',
  'Caçar a ameaça, que se esconde no lugar ou ameaça coisa pior.',
  'Explorar o lugar; a ameaça é o motivo ou o maior perigo lá dentro.',
  'A ameaça levou algo ou alguém importante; o lugar tem a pista.',
  'A ameaça atinge o domínio ou a construção de um personagem; o lugar '
      'tem a origem ou a solução.',
];

/// Pontos de vitória para vencer: metade mais um (p. 135).
int pontosParaVencer(int objetivos) => objetivos ~/ 2 + 1;

/// 25.000 XP por ponto de vitória, divididos pelo grupo (p. 135).
int xpDeLegado(int pontos) => pontos * 25000;

class AventuraDeLegado implements Ficha {
  final int dadoDoTema;
  final int dadoDaAmeaca;
  final int dadoDoLugar;

  const AventuraDeLegado(this.dadoDoTema, this.dadoDaAmeaca, this.dadoDoLugar);

  String get tema => _temas[dadoDoTema - 1];
  String get ameaca => _ameacas[dadoDaAmeaca - 1];
  String get onde => _lugares[dadoDoLugar - 1];

  @override
  String get titulo => '$tema: ${ameaca.toLowerCase()}, ${onde.toLowerCase()}';

  @override
  List<MapEntry<String, String>> campos() => [
    MapEntry(
      'Tema, 1d10: $dadoDoTema',
      '$tema. ${_leituraDoTema[dadoDoTema - 1]}',
    ),
    MapEntry('Ameaça, 1d10: $dadoDaAmeaca', ameaca),
    MapEntry('Onde, 1d10: $dadoDoLugar', onde),
    const MapEntry(
      'Objetivos',
      'De 3 a 5 miniobjetivos, um ponto de vitória cada. Vence com metade '
          'mais um; cada ponto vale 25.000 XP para o grupo.',
    ),
  ];
}

// ---------------------------------------------------------------------------
// Turnos de Legado
// ---------------------------------------------------------------------------

enum TemaDoTurno {
  dominio('Domínio', '9.11', 137),
  missao('Missão', '9.12', 138),
  solitario('Solitário', '9.13', 139),
  pessoal('Pessoal', '9.14', 139);

  final String rotulo;
  final String tabela;
  final int pagina;
  const TemaDoTurno(this.rotulo, this.tabela, this.pagina);
}

enum SituacaoPessoal {
  cortejando('Solteiro, cortejando'),
  casado('Casado, sem filhos'),
  casadoComFilhos('Com filhos');

  final String rotulo;
  const SituacaoPessoal(this.rotulo);
}

/// Um acontecimento e o ajuste que ele dá ao próximo teste de governo.
typedef _Evento = (String, String?);

const _resolvido =
    '+1 se resolvido (detido, preso, expulso ou morto), −1 se '
    'não';

/// Tabela 9.11: as colunas que o 1d6 do acontecimento escolhe (6: nada).
const _turnoDeDominio = <(String, List<_Evento>)>[
  (
    'Climático',
    [
      ('Chuva torrencial', '−1'),
      ('Inundações', '−1'),
      ('Seca severa', '−1'),
      ('Clima favorável', '+1'),
      ('Clima favorável', '+1'),
      ('Clima favorável', '+1'),
    ],
  ),
  (
    'Místico',
    [
      ('Um cometa surge no céu', '−1'),
      ('Um mago misterioso no domínio', '−1'),
      ('Praga no domínio', '−1'),
      ('Um acadêmico monta uma escola', '+1'),
      ('Clérigos cuidam do povo', '+1'),
      ('Um druida ajuda a produção', '+1'),
    ],
  ),
  (
    'Monstros',
    [
      ('Dragões são vistos', _resolvido),
      ('Orcs nas fronteiras', _resolvido),
      ('Licantropos no domínio', _resolvido),
      ('Goblins migram pela região', _resolvido),
      ('Gigantes vistos nos arredores', _resolvido),
      ('Uma masmorra é descoberta', _resolvido),
    ],
  ),
  (
    'Crime',
    [
      ('Bandidos se escondem no domínio', _resolvido),
      ('Um espião é descoberto', _resolvido),
      ('Assassinato no domínio', _resolvido),
      ('Roubo de animais nas fazendas', _resolvido),
      ('Escaramuça na fronteira', _resolvido),
      ('Caravana comercial assaltada', '−1; e $_resolvido'),
    ],
  ),
  (
    'Alimentar',
    [
      ('Escassez no mercado', '−1'),
      ('Praga de ratos nos depósitos', '−1'),
      ('Caça ausente e fraca', '−1'),
      ('Superprodução de cerveja', '+1'),
      ('Caça abundante nos bosques', '+1'),
      ('Fartura na produção', '+1'),
    ],
  ),
];

/// Tabela 9.12: 1–2 a corte, 3–4 política, 5–6 militar.
const _turnoDeMissao = <(String, List<_Evento>)>[
  (
    'A corte',
    [
      ('O rei morre', '−1'),
      ('Morte na corte', null),
      ('Adultério na corte', null),
      ('Aniversário para prestigiar', null),
      ('Nascimento na corte', null),
      ('Nasce herdeiro do rei', '+1'),
    ],
  ),
  (
    'Política',
    [
      ('Inimigo local ganha poder', '−1'),
      ('Fim de um acordo comercial', '−1'),
      ('Insurreição contra o rei', '−1'),
      ('Rei prende traidores', '+1'),
      ('Novo acordo comercial', '+1'),
      ('Aliado local ganha poder', '+1'),
    ],
  ),
  (
    'Militar',
    [
      ('Mandar soldados ao rei', null),
      ('Patrulhar as fronteiras', null),
      ('Escoltar bandidos presos', null),
      ('Resgatar um prisioneiro', null),
      ('Tomar parte num cerco', null),
      ('Declaração de guerra', null),
    ],
  ),
];

// O livro imprime "[=1]" no aprisionamento; fica como está.
const _aprisionado = ('É aprisionado', '"=1", como o livro imprime');

/// Tabela 9.13: 1–2 na estrada, 3–4 está perdido, 5–6 no domínio.
const _turnoSolitario = <(String, List<_Evento>)>[
  (
    'Na estrada',
    [
      _aprisionado,
      ('Encontra um monstro', null),
      ('Encontra um inimigo', null),
      ('Encontra tropas inimigas', null),
      ('Encontra um espião', null),
      ('Encontra um aliado', null),
    ],
  ),
  (
    'Está perdido',
    [
      _aprisionado,
      ('Chega a terras hostis', null),
      ('Encontra um inimigo', null),
      ('Encontra um aliado', null),
      ('Chega a terras amigas', null),
      ('Acha uma masmorra nova', null),
    ],
  ),
  (
    'No domínio',
    [
      _aprisionado,
      ('Executa bandidos', null),
      ('Recebe a visita de um inimigo', null),
      ('Preside um julgamento', null),
      ('Feriado no domínio', null),
      ('É visitado pelo rei', '+1'),
    ],
  ),
];

/// Tabela 9.14, pelo 2d6: cortejando, casamento e filhos.
String _cortejo(int d) => switch (d) {
  <= 4 => 'O pretendente encerra o cortejo',
  <= 8 => 'Você corteja alguém',
  _ => 'Enfim, o casamento',
};

String _casamento(int d) => switch (d) {
  2 => 'O cônjuge morre',
  <= 4 => 'O cônjuge trai',
  <= 8 => 'Casamento feliz',
  <= 11 => 'Casamento feliz, com um filho',
  _ => 'O cônjuge foge',
};

String _filho(int d) => d == 2 ? 'Morre.' : 'Nasce ou cresce sem novidade.';

class TurnoDeLegado implements Ficha {
  final TemaDoTurno tema;

  /// 1d6 do acontecimento (Domínio, Missão, Solitário).
  final int? dadoDoAcontecimento;
  final String? coluna;
  final int dadoDoEvento;
  final String evento;
  final String? ajuste;

  /// Pessoal: 1d6 do sexo do filho que nasce, e 2d6 de cada filho.
  final int? dadoDoSexo;
  final List<int> dadosDosFilhos;

  const TurnoDeLegado({
    required this.tema,
    this.dadoDoAcontecimento,
    this.coluna,
    required this.dadoDoEvento,
    required this.evento,
    this.ajuste,
    this.dadoDoSexo,
    this.dadosDosFilhos = const [],
  });

  @override
  String get titulo => '${tema.rotulo}: ${evento.toLowerCase()}';

  @override
  List<MapEntry<String, String>> campos() => [
    if (dadoDoAcontecimento case final a?)
      MapEntry('Acontecimento, 1d6: $a', coluna ?? 'Nada acontece'),
    if (coluna != null || tema == TemaDoTurno.pessoal)
      MapEntry(
        '${coluna ?? 'Pessoal'}, '
        '${tema == TemaDoTurno.pessoal ? '2d6' : '1d6'}: $dadoDoEvento',
        evento,
      ),
    if (ajuste case final a?) MapEntry('Próximo teste de governo', a),
    if (dadoDoSexo case final s?)
      MapEntry('Filho, 1d6: $s', s <= 3 ? 'Menino.' : 'Menina.'),
    for (var i = 0; i < dadosDosFilhos.length; i++)
      MapEntry(
        'Filho ${i + 1}, 2d6: ${dadosDosFilhos[i]}',
        _filho(dadosDosFilhos[i]),
      ),
  ];
}

class GeradorDeLegado {
  final DiceRoller _dados;
  GeradorDeLegado([DiceRoller? dados]) : _dados = dados ?? DiceRoller();

  AventuraDeLegado aventura() => AventuraDeLegado(
    _dados.rollDice(1, 10),
    _dados.rollDice(1, 10),
    _dados.rollDice(1, 10),
  );

  /// Um Turno de Legado. No Pessoal, [situacao] diz a coluna e [filhos]
  /// quantos 2d6 rolar na coluna Filhos.
  TurnoDeLegado turno(
    TemaDoTurno tema, {
    SituacaoPessoal situacao = SituacaoPessoal.cortejando,
    int filhos = 1,
  }) {
    if (tema == TemaDoTurno.pessoal) return _pessoal(situacao, filhos);
    final a = _dados.rollDice(1, 6);
    final (colunas, indice) = switch (tema) {
      TemaDoTurno.dominio => (_turnoDeDominio, a <= 5 ? a - 1 : null),
      TemaDoTurno.missao => (_turnoDeMissao, (a - 1) ~/ 2),
      _ => (_turnoSolitario, (a - 1) ~/ 2),
    };
    if (indice == null) {
      return TurnoDeLegado(
        tema: tema,
        dadoDoAcontecimento: a,
        dadoDoEvento: a,
        evento: 'Nada acontece',
      );
    }
    final (nome, eventos) = colunas[indice];
    final d = _dados.rollDice(1, 6);
    final (evento, ajuste) = eventos[d - 1];
    return TurnoDeLegado(
      tema: tema,
      dadoDoAcontecimento: a,
      coluna: nome,
      dadoDoEvento: d,
      evento: evento,
      ajuste: ajuste,
    );
  }

  TurnoDeLegado _pessoal(SituacaoPessoal situacao, int filhos) {
    final d = _dados.rollDice(2, 6);
    if (situacao == SituacaoPessoal.cortejando) {
      return TurnoDeLegado(
        tema: TemaDoTurno.pessoal,
        coluna: 'Cortejando',
        dadoDoEvento: d,
        evento: _cortejo(d),
      );
    }
    final evento = _casamento(d);
    final sexo = d >= 9 && d <= 11 ? _dados.rollDice(1, 6) : null;
    return TurnoDeLegado(
      tema: TemaDoTurno.pessoal,
      coluna: 'Casamento',
      dadoDoEvento: d,
      evento: evento,
      dadoDoSexo: sexo,
      dadosDosFilhos: situacao == SituacaoPessoal.casadoComFilhos
          ? [for (var i = 0; i < filhos; i++) _dados.rollDice(2, 6)]
          : const [],
    );
  }
}
