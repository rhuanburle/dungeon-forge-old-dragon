// services/urban/faccoes.dart
//
// Facções da cidade (Guia de Campanha Urbana pp. 38–41): influência e
// dado de ação, recursos com PV, XP e níveis, a reação com o grupo
// (Tabela 2.10), as vinganças e o Turno de Facções entre as sessões.

import '../../models/ficha.dart';
import '../../utils/dice_roller.dart';

/// Extensão da influência de cada nível (p. 39).
const alcanceDaInfluencia = [
  'Distrital',
  'Local',
  'Regional',
  'Nacional',
  'Mundial',
];

/// XP para cumprir a meta e passar do nível 1 ao 4 (p. 39). O livro lista
/// também 100 XP no nível 5, que já não sobe.
const _xpParaSubir = [10, 20, 35, 60];

/// Teto de PV de um recurso em cada nível (p. 39).
const _pvMaximo = [10, 10, 15, 15, 20];

/// Tabela 2.10 Teste de Reação com Facções (p. 40).
enum ReacaoDaFaccao {
  hostil('Hostil', 'Vingança total: quer tirar o personagem do caminho.'),
  ameaca('Ameaça', 'Vingança: põe um recurso contra o personagem.'),
  neutra('Neutra', 'Não vê nada de mais no personagem e o ignora.'),
  contato(
    'Contato',
    'Põe um recurso à disposição do personagem numa oportunidade.',
  ),
  aliada('Aliada', 'Oferece filiação ou passa a ser aliada do personagem.');

  const ReacaoDaFaccao(this.rotulo, this.atitude);
  final String rotulo;
  final String atitude;

  static ReacaoDaFaccao doTotal(int total) => switch (total) {
    <= 3 => hostil,
    <= 5 => ameaca,
    <= 8 => neutra,
    <= 10 => contato,
    _ => aliada,
  };
}

/// A vingança em curso contra o grupo.
enum Vinganca {
  /// Da reação Ameaça: um teste só, na sessão seguinte (p. 40).
  simples('vingança'),

  /// Da reação Hostil: um teste por sessão, até fugirem ou a facção cair
  /// (p. 41).
  total('vingança total');

  const Vinganca(this.rotulo);
  final String rotulo;
}

/// Uma facção e a sua ficha.
class Faccao {
  String nome;
  int nivel;
  int xp;

  /// PV de cada recurso; 0 é recurso destruído, para sempre.
  final List<int> recursos;
  Vinganca? vinganca;
  int trilha;

  Faccao(this.nome, {this.nivel = 1, this.xp = 0})
    : recursos = _recursosDoNivel(nivel),
      trilha = 0;

  /// Os recursos de quem já começa no [nivel], com o PV cheio.
  static List<int> _recursosDoNivel(int nivel) {
    final quantos = switch (nivel) {
      1 => 2,
      2 || 3 => 3,
      4 => 4,
      _ => 5,
    };
    return List.filled(quantos, _pvMaximo[nivel - 1], growable: true);
  }

  /// Dado de Ação Política (p. 39).
  int get dado => const [4, 6, 8, 10, 12][nivel - 1];
  int get pvMaximo => _pvMaximo[nivel - 1];
  int? get xpParaSubir => nivel >= 5 ? null : _xpParaSubir[nivel - 1];
  bool get destruida => recursos.every((r) => r <= 0);

  String get resumo {
    if (destruida) return 'Destruída: todos os recursos a zero.';
    final partes = [
      'Nível $nivel, ${alcanceDaInfluencia[nivel - 1].toLowerCase()} (1d$dado)',
      xpParaSubir == null ? 'nível máximo' : '$xp de $xpParaSubir XP',
      'recursos ${recursos.map((r) => r <= 0 ? 'destruído' : '$r').join(', ')} '
          '(até $pvMaximo PV)',
      if (vinganca case final v?) '${v.rotulo}, trilha $trilha',
    ];
    return '${partes.join('; ')}.';
  }
}

/// Uma ficha simples, com título e campos já prontos.
class _Relato implements Ficha {
  @override
  final String titulo;
  final List<MapEntry<String, String>> _campos;

  const _Relato(this.titulo, this._campos);

  @override
  List<MapEntry<String, String>> campos() => _campos;
}

/// O resultado de um teste de reação.
class ReacaoComFaccao implements Ficha {
  final Faccao faccao;
  final int dados;
  final int modificador;

  const ReacaoComFaccao(this.faccao, this.dados, this.modificador);

  int get total => dados + modificador;
  ReacaoDaFaccao get reacao => ReacaoDaFaccao.doTotal(total);

  @override
  String get titulo => '${faccao.nome}: ${reacao.rotulo.toLowerCase()}';

  @override
  List<MapEntry<String, String>> campos() => [
    MapEntry(
      modificador == 0
          ? 'Reação, 2d6: $dados'
          : 'Reação, 2d6: $dados ${modificador > 0 ? '+' : ''}$modificador = '
                '$total',
      '${reacao.rotulo}. ${reacao.atitude}',
    ),
    if (faccao.vinganca case final v?)
      MapEntry(
        'Vingança',
        'Marque a trilha em ${faccao.trilha} e teste a ${v.rotulo} na '
            'próxima sessão na região da facção.',
      ),
  ];
}

/// Um teste de vingança.
class TesteDeVinganca implements Ficha {
  final Faccao faccao;
  final Vinganca tipo;
  final int trilha;
  final int dado;

  const TesteDeVinganca(this.faccao, this.tipo, this.trilha, this.dado);

  bool get veio => dado <= trilha;

  @override
  String get titulo => veio
      ? '${faccao.nome} vem atrás do personagem'
      : '${faccao.nome} não aparece';

  @override
  List<MapEntry<String, String>> campos() => [
    MapEntry(
      '${tipo == Vinganca.total ? 'Vingança total' : 'Vingança'}, '
      '${trilha == 1 ? '1' : '1–$trilha'} em 1d6: $dado',
      switch ((tipo, veio)) {
        (Vinganca.simples, true) =>
          'A facção cria um contratempo para o personagem. A vingança acaba.',
        (Vinganca.simples, false) =>
          'Nada acontece, e a vingança acaba: só volta com outra Ameaça.',
        (Vinganca.total, true) => 'A facção tenta eliminar o personagem.',
        (Vinganca.total, false) =>
          'Nada nesta sessão. A trilha sobe para ${trilha + 1}.',
      },
    ),
    if (tipo == Vinganca.total)
      const MapEntry(
        'Até quando',
        'Só acaba se o grupo deixar a região da facção ou se ela for '
            'destruída.',
      ),
  ];
}

/// As facções de uma cidade e o que acontece com elas.
class Faccoes {
  final DiceRoller _dados;
  final List<Faccao> todas = [];

  Faccoes([DiceRoller? dados]) : _dados = dados ?? DiceRoller();

  List<Faccao> get ativas => [
    for (final f in todas)
      if (!f.destruida) f,
  ];

  /// Tira [pv] do recurso com mais PV, que é o que aguenta (o livro deixa
  /// a escolha ao Mestre). O que passa de zero se perde.
  String danificar(Faccao f, int pv) {
    var i = -1;
    for (var j = 0; j < f.recursos.length; j++) {
      if (f.recursos[j] > 0 && (i < 0 || f.recursos[j] > f.recursos[i])) i = j;
    }
    if (i < 0) return '${f.nome} já não tem recursos.';
    f.recursos[i] = (f.recursos[i] - pv).clamp(0, 999);
    final destruido = f.recursos[i] == 0;
    return '${f.nome} perde $pv PV no recurso ${i + 1}'
        '${destruido ? ', que é destruído' : ''}'
        '${f.destruida ? '. Sem recursos, a facção acaba' : ''}.';
  }

  /// Soma [xp] e sobe de nível quantas vezes der. No nível 5 o XP vira PV
  /// para os recursos feridos, o mais ferido primeiro (p. 40).
  List<String> ganharXp(Faccao f, int xp) {
    if (f.nivel >= 5) {
      var resto = xp;
      while (resto > 0) {
        final feridos = [
          for (var i = 0; i < f.recursos.length; i++)
            if (f.recursos[i] > 0 && f.recursos[i] < f.pvMaximo) i,
        ]..sort((a, b) => f.recursos[a].compareTo(f.recursos[b]));
        if (feridos.isEmpty) break;
        final i = feridos.first;
        final cura = (f.pvMaximo - f.recursos[i]).clamp(0, resto);
        f.recursos[i] += cura;
        resto -= cura;
      }
      return xp == resto ? [] : ['${f.nome} recupera ${xp - resto} PV.'];
    }
    f.xp += xp;
    return _subir(f);
  }

  List<String> _subir(Faccao f) {
    final notas = <String>[];
    while (true) {
      final limiar = f.xpParaSubir;
      if (limiar == null || f.xp < limiar) break;
      f.xp -= limiar;
      f.nivel++;
      final max = f.pvMaximo;
      switch (f.nivel) {
        case 2:
          f.recursos.add(10);
        case 3:
          _restaurar(f, max);
        case 4:
          f.recursos.add(15);
        case 5:
          _restaurar(f, max);
          f.recursos.add(20);
          f.xp = 0;
      }
      notas.add(
        'Chega ao nível ${f.nivel} (1d${f.dado}, '
        '${alcanceDaInfluencia[f.nivel - 1].toLowerCase()}): reveja a meta.',
      );
    }
    return notas;
  }

  /// No 3º e no 5º nível os recursos vivos voltam ao PV cheio (p. 39).
  void _restaurar(Faccao f, int max) {
    for (var i = 0; i < f.recursos.length; i++) {
      if (f.recursos[i] > 0) f.recursos[i] = max;
    }
  }

  /// Turno de Facções (p. 41): ação política, conflitos e novo nível.
  Ficha turno() {
    final campos = <MapEntry<String, String>>[];
    final rolagens = {for (final f in ativas) f: _dados.rollDice(1, f.dado)};
    final ganhos = {for (final f in rolagens.keys) f: 0};
    for (final MapEntry(key: f, value: d) in rolagens.entries) {
      final sucesso = d <= f.nivel;
      if (sucesso) ganhos[f] = ganhos[f]! + d;
      campos.add(
        MapEntry(
          '${f.nome}, 1d${f.dado}: $d',
          sucesso
              ? 'Sucesso na ação política: +$d XP.'
              : 'A ação política falha (precisava de ${f.nivel} ou menos).',
        ),
      );
    }
    // Empates viram conflito, par a par.
    final porResultado = <int, List<Faccao>>{};
    for (final MapEntry(key: f, value: d) in rolagens.entries) {
      porResultado.putIfAbsent(d, () => []).add(f);
    }
    for (final MapEntry(key: d, value: fs) in porResultado.entries) {
      if (fs.length < 2) continue;
      final danos = <String>[];
      for (var i = 0; i < fs.length; i++) {
        for (var j = i + 1; j < fs.length; j++) {
          danos
            ..add(danificar(fs[i], d))
            ..add(danificar(fs[j], d));
          ganhos[fs[i]] = ganhos[fs[i]]! + d;
          ganhos[fs[j]] = ganhos[fs[j]]! + d;
        }
      }
      final nomes = fs.map((f) => f.nome).toList();
      final lista = nomes.length == 2
          ? nomes.join(' e ')
          : '${nomes.sublist(0, nomes.length - 1).join(', ')} e ${nomes.last}';
      campos.add(
        MapEntry(
          'Conflito no $d',
          '$lista se enfrentam: ${danos.join(' ')} Cada uma ganha $d XP por '
              'rival.',
        ),
      );
    }
    for (final MapEntry(key: f, value: xp) in ganhos.entries) {
      if (xp == 0 || f.destruida) continue;
      for (final n in ganharXp(f, xp)) {
        campos.add(MapEntry('${f.nome} sobe', n));
      }
    }
    if (rolagens.isEmpty) {
      campos.add(const MapEntry('Sem facções', 'Crie uma facção antes.'));
    }
    return _Relato('Turno de facções', campos);
  }

  /// O grupo atrapalhou a facção: ela perde PV pelo próprio dado (p. 40).
  Ficha grupoAtrapalhou(Faccao f) {
    final d = _dados.rollDice(1, f.dado);
    return _Relato('O grupo atrapalhou ${f.nome}', [
      MapEntry('Perda, 1d${f.dado}: $d', danificar(f, d)),
    ]);
  }

  /// A facção atrapalhou o grupo: ganha XP pelo próprio dado (p. 40).
  Ficha faccaoAtrapalhou(Faccao f) {
    // O dado e o nível de antes do ganho: o XP pode subir a facção.
    final dado = f.dado;
    final jaNoQuinto = f.nivel >= 5;
    final d = _dados.rollDice(1, dado);
    final notas = ganharXp(f, d);
    return _Relato('${f.nome} atrapalhou o grupo', [
      MapEntry(
        'Ganho, 1d$dado: $d',
        jaNoQuinto && notas.isEmpty
            ? 'No nível 5 o XP cura recursos, e nenhum está ferido.'
            : '+$d ${jaNoQuinto ? 'PV nos recursos feridos' : 'XP'}.',
      ),
      for (final n in notas) MapEntry('Nível', n),
    ]);
  }

  /// Teste de reação (Tabela 2.10): +4 se o grupo ajudou a facção, -4 se
  /// a prejudicou.
  ReacaoComFaccao reagir(Faccao f, {int modificador = 0}) {
    final r = ReacaoComFaccao(f, _dados.rollDice(2, 6), modificador);
    switch (r.reacao) {
      case ReacaoDaFaccao.hostil:
        // Já em vingança total, a trilha segue de onde estava.
        if (f.vinganca != Vinganca.total) f.trilha = 1;
        f.vinganca = Vinganca.total;
      case ReacaoDaFaccao.ameaca when f.vinganca != Vinganca.total:
        f.vinganca = Vinganca.simples;
        f.trilha = 1;
      default:
    }
    return r;
  }

  /// Teste de vingança da sessão; só com uma vingança em curso.
  TesteDeVinganca testarVinganca(Faccao f) {
    final tipo = f.vinganca;
    if (tipo == null) {
      throw StateError('${f.nome} não está em vingança.');
    }
    final t = TesteDeVinganca(f, tipo, f.trilha, _dados.rollDice(1, 6));
    if (tipo == Vinganca.simples) {
      f.vinganca = null;
      f.trilha = 0;
    } else if (!t.veio) {
      f.trilha++;
    }
    return t;
  }

  /// A ficha de todas as facções.
  Ficha estado() => _Relato('Facções da cidade', [
    for (final f in todas) MapEntry(f.nome, f.resumo),
    if (todas.every((f) => !f.nome.toLowerCase().contains('governo')))
      const MapEntry(
        'Lembrete',
        'Crie também a facção do governo: ela cai se perder todos os '
            'recursos.',
      ),
  ]);
}
