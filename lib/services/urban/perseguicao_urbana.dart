// services/urban/perseguicao_urbana.dart
//
// Perseguições urbanas pela Matriz de Perseguição (Guia de Campanha
// Urbana pp. 68–71, Tabela 3.2): o dado de velocidade, as casas que cada
// grupo anda e os obstáculos nas ruas, nos telhados e nos esgotos. A
// regra do Livro II (p. 85) fica no cartão Fuga e perseguição, na Mesa.

import '../../models/ficha.dart';
import '../../utils/dice_roller.dart';

/// Dado de velocidade pelo movimento (p. 69).
int dadoDeVelocidade(int movimento) => switch (movimento) {
  <= 3 => 4,
  <= 6 => 6,
  <= 9 => 8,
  _ => 10,
};

/// Um nível acima na escada de dados; o d10 vai a d12, o d12 fica.
int subirNivel(int lados) => switch (lados) {
  4 => 6,
  6 => 8,
  8 => 10,
  _ => 12,
};

/// Um nível abaixo; o d4 fica.
int descerNivel(int lados) => switch (lados) {
  >= 12 => 10,
  10 => 8,
  8 => 6,
  _ => 4,
};

enum AmbienteDaPerseguicao {
  ruas('Nas ruas', 'nas ruas'),
  telhados('Nos telhados', 'nos telhados'),
  esgotos('Nos esgotos', 'nos esgotos');

  const AmbienteDaPerseguicao(this.rotulo, this.onde);
  final String rotulo;
  final String onde;
}

/// O que cada linha da Tabela 3.2 faz.
enum EfeitoDeObstaculo {
  perseguidosSemOMaior(
    'Na próxima rodada, os perseguidos não jogam o maior dado.',
  ),
  maiorDosPerseguidosDesce(
    'Na próxima rodada, o maior dado dos perseguidos desce um nível.',
  ),
  perseguidosRolamDoisDeNovo(
    'Na próxima rodada, os perseguidos jogam de novo dois dos seus dados '
    '(aqui, os dois menores).',
  ),
  perseguidoresSemOMaior(
    'Na próxima rodada, os perseguidores não jogam o maior dado.',
  ),
  duasCasasExtras(
    'Agora mesmo, os perseguidos andam 2 casas a mais, para onde quiserem.',
  ),
  menorDosPerseguidosSobe(
    'Na próxima rodada, o menor dado dos perseguidos sobe um nível.',
  );

  const EfeitoDeObstaculo(this.descricao);
  final String descricao;
}

/// Nomes curtos de cada linha, por ambiente (p. 71).
const _nomesDosObstaculos = {
  AmbienteDaPerseguicao.ruas: [
    'Uma carroça no caminho',
    'Rua lotada',
    'Atalho pelo meio do mercado',
    'Maçãs rolando pelo chão',
    'Um atalho conhecido',
    'Barris derrubados',
  ],
  AmbienteDaPerseguicao.telhados: [
    'Longe demais para o salto',
    'Varais cheios de roupa',
    'Atalho pelo meio de uma festa',
    'Uma revoada de pássaros',
    'Um atalho conhecido',
    'Telhas atiradas',
  ],
  AmbienteDaPerseguicao.esgotos: [
    'Um mergulho na imundície',
    'Lama por toda parte',
    'Atalho pela correnteza',
    'Os perseguidores escorregam',
    'Um atalho conhecido',
    'Sujeira chutada para trás',
  ],
};

/// Uma linha da Tabela 3.2.
class ObstaculoDePerseguicao implements Ficha {
  final AmbienteDaPerseguicao ambiente;
  final int dado;

  const ObstaculoDePerseguicao(this.ambiente, this.dado);

  String get nome => _nomesDosObstaculos[ambiente]![dado - 1];

  EfeitoDeObstaculo get efeito => switch (dado) {
    1 => EfeitoDeObstaculo.perseguidosSemOMaior,
    2 when ambiente == AmbienteDaPerseguicao.ruas =>
      EfeitoDeObstaculo.maiorDosPerseguidosDesce,
    2 => EfeitoDeObstaculo.perseguidosSemOMaior,
    3 => EfeitoDeObstaculo.perseguidosRolamDoisDeNovo,
    4 => EfeitoDeObstaculo.perseguidoresSemOMaior,
    5 => EfeitoDeObstaculo.duasCasasExtras,
    _ => EfeitoDeObstaculo.menorDosPerseguidosSobe,
  };

  @override
  String get titulo => 'Obstáculo ${ambiente.onde}: $nome';

  @override
  List<MapEntry<String, String>> campos() => [
    MapEntry('Tabela 3.2, 1d6: $dado', efeito.descricao),
  ];
}

ObstaculoDePerseguicao obstaculoDaTabela(
  AmbienteDaPerseguicao ambiente,
  int dado,
) => ObstaculoDePerseguicao(ambiente, dado);

/// Os dados de um grupo numa rodada.
class LancamentoDoGrupo {
  /// Lados de cada dado jogado, já com os efeitos.
  final List<int> lados;
  final List<int> resultados;

  /// Resultados depois de jogar de novo os dois menores, quando houve.
  final List<int>? relancados;

  /// Efeitos da Tabela 3.2 que valeram nesta rodada.
  final List<String> notas;

  const LancamentoDoGrupo({
    required this.lados,
    required this.resultados,
    this.relancados,
    this.notas = const [],
  });

  List<int> get _finais => relancados ?? resultados;

  /// Os dois menores resultados (ou o único).
  List<int> get menores => ([..._finais]..sort()).take(2).toList();

  int get casas => menores.fold(0, (a, b) => a + b);

  String rotulo(String grupo) =>
      '$grupo, ${lados.map((l) => 'd$l').join(' ')}: ${resultados.join(', ')}';

  String get descricao {
    final partes = <String>[
      ...notas,
      if (relancados case final r?) 'Jogam de novo os dois menores: ${r.join(', ')}.',
      if (lados.isEmpty)
        'Ficam parados.'
      else
        'Andam $casas ${casas == 1 ? 'casa' : 'casas'}'
            '${menores.length == 2 ? ' (${menores.join(' + ')})' : ''}.',
    ];
    return partes.join(' ');
  }
}

/// Uma rodada da perseguição.
class RodadaDePerseguicaoUrbana implements Ficha {
  final int numero;
  final LancamentoDoGrupo perseguidos;
  final LancamentoDoGrupo perseguidores;

  const RodadaDePerseguicaoUrbana(
    this.numero,
    this.perseguidos,
    this.perseguidores,
  );

  @override
  String get titulo => 'Rodada $numero';

  @override
  List<MapEntry<String, String>> campos() => [
    MapEntry(perseguidos.rotulo('Perseguidos'), perseguidos.descricao),
    MapEntry(perseguidores.rotulo('Perseguidores'), perseguidores.descricao),
    const MapEntry(
      'Na matriz',
      'Em qualquer sentido pelas linhas, nunca na diagonal; quem para no '
          'começo de uma seta vai até a ponta. Se os perseguidos param numa '
          'casa !, role um obstáculo.',
    ),
    const MapEntry(
      'Fim',
      'Captura se os perseguidores param na casa dos perseguidos, ou se os '
          'perseguidos passam pela casa deles. Quem chega ao Fim primeiro '
          'escapa.',
    ),
  ];
}

/// Uma perseguição, rodada a rodada, com os efeitos que ficam para a
/// rodada seguinte.
class PerseguicaoUrbana {
  final DiceRoller _dados;

  /// Movimento de cada membro.
  List<int> perseguidos;
  List<int> perseguidores;
  AmbienteDaPerseguicao ambiente;

  final List<RodadaDePerseguicaoUrbana> rodadas = [];
  final List<EfeitoDeObstaculo> _pendentes = [];

  PerseguicaoUrbana({
    DiceRoller? dados,
    required this.perseguidos,
    required this.perseguidores,
    this.ambiente = AmbienteDaPerseguicao.ruas,
  }) : _dados = dados ?? DiceRoller();

  /// Efeitos guardados para a próxima rodada.
  List<EfeitoDeObstaculo> get pendentes => List.unmodifiable(_pendentes);

  void recomecar() {
    rodadas.clear();
    _pendentes.clear();
  }

  ObstaculoDePerseguicao obstaculo() {
    final o = ObstaculoDePerseguicao(ambiente, _dados.rollDice(1, 6));
    if (o.efeito != EfeitoDeObstaculo.duasCasasExtras) _pendentes.add(o.efeito);
    return o;
  }

  RodadaDePerseguicaoUrbana rodada() {
    final efeitos = [..._pendentes];
    _pendentes.clear();
    final r = RodadaDePerseguicaoUrbana(
      rodadas.length + 1,
      _lancar(perseguidos, efeitos, perseguidos: true),
      _lancar(perseguidores, efeitos, perseguidos: false),
    );
    rodadas.add(r);
    return r;
  }

  LancamentoDoGrupo _lancar(
    List<int> movimentos,
    List<EfeitoDeObstaculo> efeitos, {
    required bool perseguidos,
  }) {
    final lados = [for (final m in movimentos) dadoDeVelocidade(m)];
    final notas = <String>[];
    var relancar = false;
    int indiceDoMaior() => lados.indexOf(lados.reduce((a, b) => a > b ? a : b));
    int indiceDoMenor() => lados.indexOf(lados.reduce((a, b) => a < b ? a : b));
    for (final e in efeitos) {
      if (lados.isEmpty) break;
      switch (e) {
        case EfeitoDeObstaculo.maiorDosPerseguidosDesce when perseguidos:
          final i = indiceDoMaior();
          lados[i] = descerNivel(lados[i]);
          notas.add('O maior dado desceu um nível.');
        case EfeitoDeObstaculo.menorDosPerseguidosSobe when perseguidos:
          final i = indiceDoMenor();
          lados[i] = subirNivel(lados[i]);
          notas.add('O menor dado subiu um nível.');
        case EfeitoDeObstaculo.perseguidosRolamDoisDeNovo when perseguidos:
          relancar = true;
        default:
      }
    }
    // Tirar o maior vem depois de subir ou descer: vale o dado já mudado.
    final semOMaior = perseguidos
        ? EfeitoDeObstaculo.perseguidosSemOMaior
        : EfeitoDeObstaculo.perseguidoresSemOMaior;
    for (final e in efeitos) {
      if (e == semOMaior && lados.isNotEmpty) {
        lados.removeAt(indiceDoMaior());
        notas.add('Jogam sem o maior dado.');
      }
    }
    final resultados = [for (final l in lados) _dados.rollDice(1, l)];
    List<int>? relancados;
    if (relancar && resultados.isNotEmpty) {
      final ordem = [for (var i = 0; i < resultados.length; i++) i]
        ..sort((a, b) => resultados[a].compareTo(resultados[b]));
      relancados = [...resultados];
      for (final i in ordem.take(2).toList()..sort()) {
        relancados[i] = _dados.rollDice(1, lados[i]);
      }
    }
    return LancamentoDoGrupo(
      lados: lados,
      resultados: resultados,
      relancados: relancados,
      notas: notas,
    );
  }
}
