/// Relógio de turnos da exploração de masmorras (LB1 p.72-73).
///
/// Cada turno vale 10 minutos. A cada 2 turnos há um teste de encontro
/// aleatório; uma tocha dura 6 turnos e uma lanterna 24; o grupo precisa de
/// 1 turno de descanso a cada 5 de exploração, ou fica exausto (p.73).
///
/// O relógio só conta: quem rola o encontro é quem o usa (a masmorra rola
/// 1d6, o Solo Dragon tira o monstro da coluna Encontros).
class RelogioTurnos {
  static const duracaoTocha = 6;
  static const duracaoLanterna = 24;
  static const turnosEntreTestes = 2;
  static const exploracaoAntesDeDescansar = 5;

  /// Turnos passados desde a entrada.
  int turno = 0;

  /// Turnos de exploração desde o último descanso.
  int semDescanso = 0;

  /// Turnos que faltam para a tocha ou a lanterna acesa apagar.
  int? tocha;
  int? lanterna;

  RelogioTurnos();

  /// Com mais de 5 turnos de exploração sem descanso o grupo fica exausto:
  /// testes, JP e ataques difíceis até descansar 1 turno (LB1 p.73).
  bool get exausto => semDescanso > exploracaoAntesDeDescansar;

  /// O turno que acabou de passar pede teste de encontro aleatório.
  bool get testeDeEncontro => turno > 0 && turno % turnosEntreTestes == 0;

  /// Tempo dentro da masmorra, ex.: "1h20".
  String get tempo {
    final minutos = turno * 10;
    final h = minutos ~/ 60;
    final m = minutos % 60;
    if (h == 0) return '$m min';
    return m == 0 ? '${h}h' : '${h}h${m.toString().padLeft(2, '0')}';
  }

  void acenderTocha() => tocha = duracaoTocha;
  void acenderLanterna() => lanterna = duracaoLanterna;

  /// Passa um turno, de exploração ou de descanso, e devolve o que o Mestre
  /// precisa anotar no fim dele (luz que apaga, descanso devido).
  List<String> passar({bool descanso = false}) {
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
    if (tocha != null) {
      tocha = tocha! - 1;
      if (tocha == 0) {
        tocha = null;
        avisos.add('A tocha apaga.');
      }
    }
    if (lanterna != null) {
      lanterna = lanterna! - 1;
      if (lanterna == 0) {
        lanterna = null;
        avisos.add('A lanterna apaga.');
      }
    }
    return avisos;
  }

  /// Uma linha com o estado da luz e do descanso, para a tela.
  String get situacao {
    final partes = <String>[
      if (tocha != null) 'tocha: ${_turnos(tocha!)}',
      if (lanterna != null) 'lanterna: ${_turnos(lanterna!)}',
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
    'tocha': tocha,
    'lanterna': lanterna,
  };

  factory RelogioTurnos.fromJson(Map<String, dynamic> j) => RelogioTurnos()
    ..turno = j['turno'] as int
    ..semDescanso = j['semDescanso'] as int
    ..tocha = j['tocha'] as int?
    ..lanterna = j['lanterna'] as int?;
}
