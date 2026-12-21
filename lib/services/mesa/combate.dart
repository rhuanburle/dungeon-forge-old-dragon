// services/mesa/combate.dart
//
// Acertos críticos (Livro II, Tabela 7.3, p. 98) e eventos de batalha
// (Livro II, Tabela 7.2, p. 95).

import '../../models/ficha.dart';
import '../../utils/dice_roller.dart';

/// Dano de uma arma: [vezes]d[lados] + [bonus].
class DanoDaArma {
  final int vezes;
  final int lados;
  final int bonus;

  const DanoDaArma(this.vezes, this.lados, [this.bonus = 0]);

  /// Os dados de dano das armas do Livro I (Tabela 5.1).
  static const opcoes = [
    DanoDaArma(1, 2),
    DanoDaArma(1, 3),
    DanoDaArma(1, 4),
    DanoDaArma(1, 6),
    DanoDaArma(1, 8),
    DanoDaArma(1, 10),
    DanoDaArma(1, 12),
    DanoDaArma(2, 4),
    DanoDaArma(2, 6),
  ];

  DanoDaArma comBonus(int b) => DanoDaArma(vezes, lados, b);

  int get maximo => vezes * lados + bonus;

  /// Sobe uma categoria (Livro II, p. 98): d3 > d4 > d6 > d8 > d12 > 2d6, e
  /// com mais de um dado sobe o tipo do dado (2d6 vira 2d8). O d2 sobe para
  /// d3 e o d10, que fica fora da sequência, para d12.
  DanoDaArma get aumentado {
    if (vezes == 1 && lados == 12) return DanoDaArma(2, 6, bonus);
    final proximo = switch (lados) {
      2 => 3,
      3 => 4,
      4 => 6,
      6 => 8,
      8 => vezes == 1 ? 12 : 10,
      10 => 12,
      _ => lados,
    };
    return DanoDaArma(vezes, proximo, bonus);
  }

  String get dado => '${vezes}d$lados';

  @override
  String toString() => switch (bonus) {
    0 => dado,
    > 0 => '$dado+$bonus',
    _ => '$dado$bonus',
  };

  @override
  bool operator ==(Object other) =>
      other is DanoDaArma &&
      other.vezes == vezes &&
      other.lados == lados &&
      other.bonus == bonus;

  @override
  int get hashCode => Object.hash(vezes, lados, bonus);
}

enum DanoCritico {
  aumentado('Dano aumentado'),
  maximo('Dano máximo'),
  duplo('Dano duplo'),
  maximoDuplo('Dano máximo duplo'),
  maximoTriplo('Dano máximo triplo'),
  morte('Morte imediata');

  final String rotulo;
  const DanoCritico(this.rotulo);
}

enum EfeitoCritico {
  morteEmRodadas,
  cicatriz,
  sangramento,
  nenhum,
  morteImediata,
}

class _LinhaCritica {
  final String descricao;
  final DanoCritico dano;
  final EfeitoCritico efeito;

  /// Onde fica a cicatriz.
  final String? onde;

  const _LinhaCritica(this.descricao, this.dano, this.efeito, [this.onde]);
}

/// Livro II, Tabela 7.3 (p. 98), do 2 ao 12 no 2d6.
const _criticos = <_LinhaCritica>[
  _LinhaCritica(
    'Golpe profundo na garganta',
    DanoCritico.maximoTriplo,
    EfeitoCritico.morteEmRodadas,
  ),
  _LinhaCritica(
    'Golpe devastador',
    DanoCritico.maximoDuplo,
    EfeitoCritico.cicatriz,
    'na cabeça ou na face',
  ),
  _LinhaCritica(
    'Golpe severo na perna esquerda',
    DanoCritico.duplo,
    EfeitoCritico.cicatriz,
    'no braço ou na mão',
  ),
  _LinhaCritica(
    'Golpe severo no ombro esquerdo',
    DanoCritico.maximo,
    EfeitoCritico.sangramento,
  ),
  _LinhaCritica(
    'Golpe no braço esquerdo',
    DanoCritico.aumentado,
    EfeitoCritico.sangramento,
  ),
  _LinhaCritica('Golpe dolorido', DanoCritico.aumentado, EfeitoCritico.nenhum),
  _LinhaCritica(
    'Golpe no braço direito',
    DanoCritico.aumentado,
    EfeitoCritico.sangramento,
  ),
  _LinhaCritica(
    'Golpe severo no ombro direito',
    DanoCritico.maximo,
    EfeitoCritico.sangramento,
  ),
  _LinhaCritica(
    'Golpe severo na perna direita',
    DanoCritico.duplo,
    EfeitoCritico.cicatriz,
    'na perna ou no pé',
  ),
  _LinhaCritica(
    'Golpe devastador',
    DanoCritico.maximoDuplo,
    EfeitoCritico.cicatriz,
    'no abdômen ou no tórax',
  ),
  _LinhaCritica(
    'Morte imediata',
    DanoCritico.morte,
    EfeitoCritico.morteImediata,
  ),
];

/// Um acerto crítico rolado na Tabela 7.3.
class AcertoCritico implements Ficha {
  final int dado;
  final DanoDaArma arma;
  final String descricao;
  final DanoCritico tipoDeDano;
  final EfeitoCritico efeito;
  final String? ondeACicatriz;

  /// Dados rolados para o dano (dano duplo e aumentado); nulo quando o
  /// dano não depende de rolagem.
  final int? rolagemDoDano;

  /// Dano total do crítico; nulo na morte imediata.
  final int? dano;

  /// 1d4 de rodadas até morrer, ou 1d6 do sangramento.
  final int? dadoDoEfeito;

  const AcertoCritico({
    required this.dado,
    required this.arma,
    required this.descricao,
    required this.tipoDeDano,
    required this.efeito,
    this.ondeACicatriz,
    this.rolagemDoDano,
    this.dano,
    this.dadoDoEfeito,
  });

  @override
  String get titulo => descricao;

  String get _comoDano => switch (tipoDeDano) {
    DanoCritico.aumentado =>
      '${arma.aumentado}, rolado: $rolagemDoDano${_bonus()}',
    DanoCritico.maximo => 'o máximo de $arma',
    DanoCritico.duplo => '$arma rolado: $rolagemDoDano${_bonus()}, vezes 2',
    DanoCritico.maximoDuplo => 'o máximo de $arma (${arma.maximo}) vezes 2',
    DanoCritico.maximoTriplo => 'o máximo de $arma (${arma.maximo}) vezes 3',
    DanoCritico.morte => 'sem dano a contar',
  };

  String _bonus() => arma.bonus == 0
      ? ''
      : (arma.bonus > 0 ? ' + ${arma.bonus}' : ' − ${-arma.bonus}');

  String get textoDoEfeito => switch (efeito) {
    EfeitoCritico.morteEmRodadas => 'Morre em $dadoDoEfeito rodadas (1d4).',
    EfeitoCritico.cicatriz => 'Cicatriz permanente $ondeACicatriz.',
    EfeitoCritico.sangramento => _sangramento(dadoDoEfeito!),
    EfeitoCritico.nenhum => 'Nenhum efeito além do dano.',
    EfeitoCritico.morteImediata => 'O alvo morre na hora.',
  };

  static String _sangramento(int d) {
    final seq = [for (var i = d; i >= 1; i--) i];
    if (seq.length == 1) {
      return 'Sangramento (1d6: 1): 1 de dano extra na próxima rodada, e '
          'estanca.';
    }
    final partes = seq.map((n) => '$n').toList();
    final texto =
        '${partes.sublist(0, partes.length - 1).join(', ')} e ${partes.last}';
    return 'Sangramento (1d6: $d): $texto de dano extra nas próximas '
        'rodadas, um a cada rodada, e estanca.';
  }

  @override
  List<MapEntry<String, String>> campos() => [
    MapEntry(
      'Tabela 7.3, 2d6: $dado; ${tipoDeDano.rotulo.toLowerCase()}, '
      '$_comoDano',
      dano == null ? 'Morte imediata' : '$dano de dano',
    ),
    MapEntry('Efeito', textoDoEfeito),
  ];
}

/// Eventos de batalha da Tabela 7.2 (Livro II, p. 95).
enum EventoDeBatalha {
  fechandoBrecha(
    'Fechando uma brecha',
    'A linha de uma unidade aliada está cedendo; o grupo precisa segurar o '
        'ponto até chegar reforço.',
  ),
  resgatandoAliado(
    'Resgatando um aliado',
    'Um campeão aliado foi capturado e está sendo levado para trás das '
        'linhas inimigas.',
  ),
  mudancaDePlanos(
    'Mudança de planos',
    'Uma ordem nova chegou da retaguarda; o grupo leva os planos à unidade '
        'e ajuda a manter a posição.',
  ),
  campeaoInimigo(
    'Campeão inimigo',
    'Um general inimigo está nesta unidade. Vencê-lo pode virar a batalha.',
  ),
  neutralizarArtilharia(
    'Neutralizar a artilharia',
    'Arqueiros, besteiros, uma máquina de cerco ou um mago castigam uma '
        'unidade aliada; é preciso furar a linha e calá-los.',
  ),
  guardaDeElite(
    'Guarda de elite',
    'A guarda de elite inimiga está na frente desta unidade e vai massacrá-la '
        'se o grupo não intervier.',
  ),
  liderInimigo(
    'Líder inimigo',
    'O comandante inimigo lidera a unidade em pessoa; derrotá-lo ou fazê-lo '
        'fugir abala as tropas dele.',
  );

  final String nome;
  final String resumo;
  const EventoDeBatalha(this.nome, this.resumo);

  /// 2d6: 2–3, 4, 5, 6–8, 9–10, 11, 12.
  static EventoDeBatalha doDado(int d) => switch (d) {
    <= 3 => fechandoBrecha,
    4 => resgatandoAliado,
    5 => mudancaDePlanos,
    <= 8 => campeaoInimigo,
    <= 10 => neutralizarArtilharia,
    11 => guardaDeElite,
    _ => liderInimigo,
  };
}

/// O que sai de um combate entre unidades, quanto a eventos.
class ResultadoDeEvento implements Ficha {
  /// 1d6 da chance de evento (1–2); nulo quando o evento foi rolado direto.
  final int? dadoDaChance;

  /// 2d6 da Tabela 7.2; nulo quando não houve evento.
  final int? dadoDoEvento;

  const ResultadoDeEvento({this.dadoDaChance, this.dadoDoEvento});

  EventoDeBatalha? get evento =>
      dadoDoEvento == null ? null : EventoDeBatalha.doDado(dadoDoEvento!);

  @override
  String get titulo => evento?.nome ?? 'Sem evento';

  @override
  List<MapEntry<String, String>> campos() => [
    if (dadoDaChance case final c?)
      MapEntry(
        'Evento no combate, 1–2 em 1d6: $c',
        c <= 2 ? 'Há um evento.' : 'Nenhum; resolva o combate entre unidades.',
      ),
    if (evento case final e?) ...[
      MapEntry('Tabela 7.2, 2d6: $dadoDoEvento', e.resumo),
      const MapEntry(
        'Resultado',
        'Sucesso: a unidade do grupo causa 2 de dano à unidade inimiga. '
            'Falha: a unidade do grupo recebe 2 de dano.',
      ),
    ],
  ];
}

class GeradorDeCombate {
  final DiceRoller _dados;

  GeradorDeCombate([DiceRoller? dados]) : _dados = dados ?? DiceRoller();

  /// Livro II, Tabela 7.3 (p. 98), num 20 natural.
  AcertoCritico critico(DanoDaArma arma) {
    final d = _dados.rollDice(2, 6);
    final linha = _criticos[d - 2];
    int? rolagem;
    int? dano;
    switch (linha.dano) {
      case DanoCritico.aumentado:
        final a = arma.aumentado;
        rolagem = _dados.rollDice(a.vezes, a.lados);
        dano = rolagem + a.bonus;
      case DanoCritico.maximo:
        dano = arma.maximo;
      case DanoCritico.duplo:
        rolagem = _dados.rollDice(arma.vezes, arma.lados);
        dano = (rolagem + arma.bonus) * 2;
      case DanoCritico.maximoDuplo:
        dano = arma.maximo * 2;
      case DanoCritico.maximoTriplo:
        dano = arma.maximo * 3;
      case DanoCritico.morte:
        dano = null;
    }
    if (dano != null && dano < 1) dano = 1;
    final efeito = switch (linha.efeito) {
      EfeitoCritico.morteEmRodadas => _dados.rollDice(1, 4),
      EfeitoCritico.sangramento => _dados.rollDice(1, 6),
      _ => null,
    };
    return AcertoCritico(
      dado: d,
      arma: arma,
      descricao: linha.descricao,
      tipoDeDano: linha.dano,
      efeito: linha.efeito,
      ondeACicatriz: linha.onde,
      rolagemDoDano: rolagem,
      dano: dano,
      dadoDoEfeito: efeito,
    );
  }

  /// Combate entre unidades (Livro II, p. 95): 1–2 em 1d6 de evento, e o
  /// evento no 2d6 da Tabela 7.2.
  ResultadoDeEvento combateEntreUnidades() {
    final c = _dados.rollDice(1, 6);
    return ResultadoDeEvento(
      dadoDaChance: c,
      dadoDoEvento: c <= 2 ? _dados.rollDice(2, 6) : null,
    );
  }

  /// Só o evento, quando o Mestre já sabe que há um.
  ResultadoDeEvento evento() =>
      ResultadoDeEvento(dadoDoEvento: _dados.rollDice(2, 6));
}
