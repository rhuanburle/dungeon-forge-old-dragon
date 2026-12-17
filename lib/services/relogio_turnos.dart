/// Relógio de turnos da exploração de masmorras (LB1 p.70-73).
///
/// Cada turno vale 10 minutos. A cada 2 turnos há um teste de encontro
/// aleatório, 1 em 1d6, ou 1-2 com luz acesa ou barulho alto (p.72). O
/// grupo precisa de 1 turno de descanso a cada 5 de exploração, ou fica
/// exausto (p.73). As luzes são as do LB1 (p.70).
///
/// O relógio só conta: quem rola o encontro é quem o usa (a masmorra rola
/// 1d6, o Solo Dragon tira o monstro da coluna Encontros).
library;

/// Fontes de luz do LB1 (p.70) e quantos turnos de 10 minutos duram.
enum FonteDeLuz {
  /// 1 hora.
  tocha('Tocha', 'tocha', 6),

  /// 4 horas por frasco de óleo.
  lamparina('Lamparina', 'lamparina', 24),

  /// 4 horas por frasco de óleo, em cone.
  lanternaFurtaFogo('Lanterna furta-fogo', 'lanterna furta-fogo', 24);

  const FonteDeLuz(this.nome, this.minusculo, this.turnos);

  final String nome;
  final String minusculo;
  final int turnos;

  /// "A tocha", "A lamparina", "A lanterna furta-fogo".
  String get comArtigo => 'A $minusculo';
}

/// Uma luz acesa e os turnos que faltam para apagar.
class LuzAcesa {
  final FonteDeLuz fonte;
  int restam;

  LuzAcesa(this.fonte) : restam = fonte.turnos;
  LuzAcesa._(this.fonte, this.restam);

  Map<String, dynamic> toJson() => {'fonte': fonte.name, 'restam': restam};

  factory LuzAcesa.fromJson(Map<String, dynamic> j) => LuzAcesa._(
    FonteDeLuz.values.byName(j['fonte'] as String),
    j['restam'] as int,
  );
}

/// O que aconteceu num turno: o teste de encontro, se houve, e o que o
/// Mestre precisa anotar (luz que apaga, descanso devido).
class TurnoPassado {
  final int turno;
  final bool descanso;

  /// O turno pede teste de encontro aleatório (a cada 2).
  final bool teste;

  /// A chance valeu 1-2 em 1d6: havia luz acesa ou barulho alto no turno.
  final bool chanceMaior;
  final List<String> avisos;

  const TurnoPassado({
    required this.turno,
    required this.descanso,
    required this.teste,
    required this.chanceMaior,
    required this.avisos,
  });

  String get chance => chanceMaior ? '1-2 em 1d6' : '1 em 1d6';

  /// O 1d6 do teste trouxe um monstro errante.
  bool errante(int d6) => chanceMaior ? d6 <= 2 : d6 == 1;

  String get rotulo => descanso ? 'Turno $turno, descanso' : 'Turno $turno';
}

class RelogioTurnos {
  static const turnosEntreTestes = 2;
  static const exploracaoAntesDeDescansar = 5;

  /// O LB1 recomenda um relógio de 24 divisões de 10 minutos (p.72).
  static const divisoes = 24;

  /// Turnos passados desde a entrada.
  int turno = 0;

  /// Turnos de exploração desde o último descanso.
  int semDescanso = 0;

  /// Luzes acesas, na ordem em que foram acesas.
  final List<LuzAcesa> luzes = [];

  /// Barulho alto: junto com a luz, sobe a chance de encontro (p.72).
  bool barulho = false;

  RelogioTurnos();

  /// Com mais de 5 turnos de exploração sem descanso o grupo fica exausto:
  /// testes, JP e ataques difíceis até descansar 1 turno (LB1 p.73).
  bool get exausto => semDescanso > exploracaoAntesDeDescansar;

  /// O turno que acabou de passar pede teste de encontro aleatório.
  bool get testeDeEncontro => turno > 0 && turno % turnosEntreTestes == 0;

  /// Luz de tochas, lanternas e lamparinas ou barulho alto: 1-2 em 1d6
  /// em vez de 1 em 1d6 (LB1 p.72).
  bool get chanceMaior => barulho || luzes.isNotEmpty;

  String get chance => chanceMaior ? '1-2 em 1d6' : '1 em 1d6';

  /// O próximo turno com teste de encontro.
  int get proximoTeste => (turno ~/ turnosEntreTestes + 1) * turnosEntreTestes;

  /// O turno que deve ser de descanso para o grupo não ficar exausto, ou
  /// nulo se o grupo já está exausto.
  int? get turnoDoDescanso =>
      exausto ? null : turno + exploracaoAntesDeDescansar + 1 - semDescanso;

  /// Tempo dentro da masmorra, ex.: "1h20".
  String get tempo {
    final minutos = turno * 10;
    final h = minutos ~/ 60;
    final m = minutos % 60;
    if (h == 0) return '$m min';
    return m == 0 ? '${h}h' : '${h}h${m.toString().padLeft(2, '0')}';
  }

  void acender(FonteDeLuz fonte) => luzes.add(LuzAcesa(fonte));

  /// Apaga antes da hora a luz [i] (tocha jogada na água, óleo poupado).
  void apagar(int i) => luzes.removeAt(i);

  /// Passa um turno, de exploração ou de descanso. A chance do teste vale
  /// para as luzes acesas durante o turno, mesmo as que apagam no fim dele.
  TurnoPassado passar({bool descanso = false}) {
    final chanceNoTurno = chanceMaior;
    turno++;
    final avisos = <String>[];
    if (descanso) {
      if (exausto) avisos.add('O descanso tira o grupo da exaustão.');
      semDescanso = 0;
    } else {
      semDescanso++;
      if (semDescanso == exploracaoAntesDeDescansar) {
        avisos.add(
          '5 turnos sem descanso: o próximo deve ser de descanso, ou o grupo '
          'fica exausto.',
        );
      } else if (semDescanso == exploracaoAntesDeDescansar + 1) {
        avisos.add(
          'O grupo está exausto: testes, JP e ataques difíceis até 1 turno '
          'de descanso.',
        );
      }
    }
    for (final l in luzes) {
      l.restam--;
    }
    for (final l in luzes.where((l) => l.restam <= 0)) {
      avisos.add('${l.fonte.comArtigo} apaga.');
    }
    luzes.removeWhere((l) => l.restam <= 0);
    return TurnoPassado(
      turno: turno,
      descanso: descanso,
      teste: testeDeEncontro,
      chanceMaior: chanceNoTurno,
      avisos: avisos,
    );
  }

  /// Uma linha com o estado da luz e do descanso, para a tela.
  String get situacao {
    final partes = <String>[
      for (final l in luzes) '${l.fonte.minusculo}: ${_turnos(l.restam)}',
      if (exausto)
        'grupo exausto'
      else if (semDescanso == exploracaoAntesDeDescansar)
        'hora de descansar'
      else
        'descanso depois de '
            '${_turnos(exploracaoAntesDeDescansar - semDescanso)}',
    ];
    return partes.join(' · ');
  }

  static String _turnos(int n) => n == 1 ? '1 turno' : '$n turnos';

  Map<String, dynamic> toJson() => {
    'turno': turno,
    'semDescanso': semDescanso,
    'luzes': [for (final l in luzes) l.toJson()],
    'barulho': barulho,
  };

  /// Lê também o relógio de antes das várias luzes, que guardava uma tocha
  /// e uma "lanterna" de 24 turnos.
  factory RelogioTurnos.fromJson(Map<String, dynamic> j) {
    final r = RelogioTurnos()
      ..turno = j['turno'] as int
      ..semDescanso = j['semDescanso'] as int
      ..barulho = j['barulho'] as bool? ?? false;
    final luzes = j['luzes'] as List?;
    if (luzes != null) {
      for (final l in luzes) {
        r.luzes.add(LuzAcesa.fromJson(Map<String, dynamic>.from(l as Map)));
      }
    } else {
      final tocha = j['tocha'] as int?;
      final lanterna = j['lanterna'] as int?;
      if (tocha != null) r.luzes.add(LuzAcesa._(FonteDeLuz.tocha, tocha));
      if (lanterna != null) {
        r.luzes.add(LuzAcesa._(FonteDeLuz.lanternaFurtaFogo, lanterna));
      }
    }
    return r;
  }

  /// Relógio guardado numa sessão, ou um novo se ela é de antes dele. A
  /// caixa antiga "Tochas acesas ou barulho" ficava fora do relógio: marcada,
  /// vira barulho, para a chance do errante não mudar.
  static RelogioTurnos daSessao(Object? json, {Object? luzOuBarulho}) {
    final r = json == null
        ? RelogioTurnos()
        : RelogioTurnos.fromJson(Map<String, dynamic>.from(json as Map));
    final semBarulho = json is! Map || !json.containsKey('barulho');
    if (semBarulho && luzOuBarulho == true) r.barulho = true;
    return r;
  }

  /// Cópia independente, para desfazer.
  RelogioTurnos copia() => RelogioTurnos.fromJson(toJson());
}

/// Os últimos estados do relógio, para o Mestre desfazer um clique errado.
/// Fica só na memória: recarregar a página esquece o que dá para desfazer.
class PilhaDesfazer<T> {
  static const limite = 30;
  final _pilha = <T>[];

  bool get vazia => _pilha.isEmpty;

  void guardar(T estado) {
    _pilha.add(estado);
    if (_pilha.length > limite) _pilha.removeAt(0);
  }

  T? voltar() => _pilha.isEmpty ? null : _pilha.removeLast();

  void limpar() => _pilha.clear();
}
