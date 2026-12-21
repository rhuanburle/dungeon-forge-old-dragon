// services/urban/urbancrawl.dart
//
// Urbancrawl (Guia de Campanha Urbana pp. 96–101): trajetos entre pontos
// conhecidos, exploração por turnos e a abertura de atalhos pelas ruas,
// pelos telhados e pelos esgotos. Os eventos de rua, as galerias e a
// travessia dos telhados vêm dos geradores que já existem.

import '../../models/ficha.dart';
import '../../utils/dice_roller.dart';
import 'telhados.dart';
import 'urban_enums.dart';

/// Chance em 1d6 de evento no trajeto, pelo menor Status (p. 101).
int chanceDeEventoNoTrajeto(int status) => 6 - status;

String _chance(int n) => n == 1 ? '1 em 1d6' : '1–$n em 1d6';

/// Turnos de 10 minutos escritos em horas.
String tempoDeTurnos(int turnos) {
  final minutos = turnos * 10;
  final h = minutos ~/ 60;
  final m = minutos % 60;
  if (h == 0) return '$m min';
  return m == 0 ? '$h h' : '$h h $m min';
}

String _turnos(int n) => n == 1 ? '1 turno' : '$n turnos';

/// Por onde o grupo vai entre dois pontos.
enum CaminhoUrbano {
  ruas('Pelas ruas', 'pelas ruas'),
  atalhoRuas('Atalho pelas ruas e becos (bardo)', 'atalho pelas ruas'),
  atalhoTelhados('Atalho pelos telhados (ladrão)', 'atalho pelos telhados'),
  atalhoEsgotos('Atalho pelos esgotos', 'atalho pelos esgotos');

  const CaminhoUrbano(this.rotulo, this.curto);
  final String rotulo;
  final String curto;

  bool get atalho => this != ruas;
}

/// O ponto onde o grupo está, e as tentativas de atalho dele (p. 98).
class PontoDoUrbancrawl {
  int tentativas = 0;
  int abertos = 0;
  bool exaurido = false;
}

class _Relato implements Ficha {
  @override
  final String titulo;
  final List<MapEntry<String, String>> _campos;

  const _Relato(this.titulo, this._campos);

  @override
  List<MapEntry<String, String>> campos() => _campos;
}

/// Uma tentativa de abrir atalho.
class TentativaDeAtalho implements Ficha {
  final int chance;
  final int dado;
  final bool ladraoOuBardo;
  final int turnosGastos;
  final PontoDoUrbancrawl ponto;

  const TentativaDeAtalho({
    required this.chance,
    required this.dado,
    required this.ladraoOuBardo,
    required this.turnosGastos,
    required this.ponto,
  });

  bool get sucesso => dado <= chance;

  @override
  String get titulo => sucesso ? 'Atalho aberto' : 'Sem atalho';

  @override
  List<MapEntry<String, String>> campos() => [
    MapEntry(
      'Atalho, ${_chance(chance)}: $dado',
      sucesso
          ? 'Um atalho liga os dois pontos: marque com uma linha pontilhada. '
                '${ladraoOuBardo ? 'O do ladrão vai pelos telhados; o do bardo, pelas ruas e becos. ' : ''}'
                'Por ele, o trajeto gasta 1 turno a menos.'
          : 'Não há caminho melhor, ou o grupo se perdeu nas vielas. Este '
                'ponto não abre mais atalhos.',
    ),
    MapEntry(
      'Exploração',
      '${_turnos(turnosGastos)} procurando (1 por distrito do caminho).',
    ),
    MapEntry(
      'Neste ponto',
      ponto.exaurido
          ? 'Exaurido. Ainda dá para abrir um atalho pelos esgotos, se '
                'acharem um acesso por perto; esse não gasta tentativa.'
          : 'Resta 1 tentativa, com ${ladraoOuBardo ? '2' : '1'} em 1d6.',
    ),
  ];
}

/// Um Urbancrawl em andamento: o relógio e o ponto atual.
class Urbancrawl {
  final DiceRoller _dados;

  /// Evento urbano no distrito (Eventos Urbanos, pp. 58–68).
  final Ficha Function(StatusDistrito) evento;

  /// Um reconhecimento de galeria, para o atalho pelos esgotos (p. 50).
  final Ficha Function() galeria;

  int turnos = 0;
  PontoDoUrbancrawl ponto = PontoDoUrbancrawl();

  Urbancrawl({DiceRoller? dados, required this.evento, required this.galeria})
    : _dados = dados ?? DiceRoller();

  void zerarRelogio() => turnos = 0;
  void novoPonto() => ponto = PontoDoUrbancrawl();

  String get _relogio =>
      'Relógio: ${_turnos(turnos)} (${tempoDeTurnos(turnos)}).';

  /// Passo 2, o trajeto (p. 101): [status] de cada distrito do caminho.
  List<Ficha> trajeto({
    required List<int> status,
    required int hexagonos,
    CaminhoUrbano caminho = CaminhoUrbano.ruas,
    int naoLadroes = 0,
    int andares = 2,
  }) {
    final menor = status.reduce((a, b) => a < b ? a : b);
    final campos = <MapEntry<String, String>>[
      MapEntry(
        'Distritos',
        'Status ${status.join(', ')}${status.length > 1 ? '; o menor é $menor' : ''}.',
      ),
    ];
    final extras = <Ficha>[];
    var gasto = caminho.atalho && hexagonos > 1 ? hexagonos - 1 : hexagonos;
    switch (caminho) {
      case CaminhoUrbano.atalhoTelhados:
        final t = atravessarTelhados(
          hexagonos: hexagonos,
          naoLadroes: naoLadroes,
          andares: andares,
          atalho: true,
          dados: _dados,
        );
        gasto = t.turnos;
        extras.add(t);
        campos.add(
          const MapEntry(
            'Eventos urbanos',
            'Nenhum por cima dos telhados; quem não é ladrão testa a queda.',
          ),
        );
      case CaminhoUrbano.atalhoEsgotos:
        extras.add(galeria());
        campos.add(
          const MapEntry(
            'Pelos esgotos',
            'Sem evento de rua; vale o que as galerias trazem (abaixo).',
          ),
        );
      case CaminhoUrbano.ruas || CaminhoUrbano.atalhoRuas:
        final chance = chanceDeEventoNoTrajeto(menor);
        final d = _dados.rollDice(1, 6);
        final houve = d <= chance;
        campos.add(
          MapEntry(
            'Evento, ${_chance(chance)}: $d',
            houve
                ? 'Acontece um evento no distrito de Status $menor (abaixo). '
                      'Se o grupo se envolver, some 1 turno ou mais.'
                : 'Nada no caminho.',
          ),
        );
        if (houve) extras.add(evento(StatusDistrito.deValor(menor)));
    }
    turnos += gasto;
    campos.add(
      MapEntry(
        'Tempo',
        '$hexagonos ${hexagonos == 1 ? 'hexágono' : 'hexágonos'}: '
            '${_turnos(gasto)}${caminho.atalho ? ' (atalho, 1 a menos)' : ''}. '
            '$_relogio',
      ),
    );
    return [_Relato('Trajeto: ${caminho.curto}', campos), ...extras];
  }

  /// Passo 3, um turno de exploração no distrito (p. 101).
  List<Ficha> explorar(StatusDistrito status) {
    final chance = chanceDeEventoNoTrajeto(status.valor);
    final d = _dados.rollDice(1, 6);
    final houve = d <= chance;
    turnos++;
    return [
      _Relato('Um turno explorando', [
        MapEntry('Distrito', status.rotulo),
        MapEntry(
          'Evento, ${_chance(chance)}: $d',
          houve ? 'Acontece um evento (abaixo).' : 'Nada fora do comum.',
        ),
        const MapEntry(
          'Neste turno',
          'Achar pessoas, lugares ou coisas, procurar um acesso aos esgotos '
              '(cartão Galerias) ou um atalho. Lugar importante vira ponto, '
              'com uma rota até ele.',
        ),
        MapEntry('Tempo', _relogio),
      ]),
      if (houve) evento(status),
    ];
  }

  /// Tenta abrir um atalho a partir do ponto atual (p. 98): 1–3 em 1d6
  /// (ladrão e bardo, 1–4); depois de um aberto, 1 (ladrão e bardo, 2).
  /// Dois testes por ponto; uma falha esgota o ponto.
  TentativaDeAtalho abrirAtalho({
    required int distritos,
    bool ladraoOuBardo = false,
  }) {
    if (ponto.exaurido) {
      throw StateError('Este ponto não abre mais atalhos.');
    }
    final chance = ponto.abertos == 0
        ? (ladraoOuBardo ? 4 : 3)
        : (ladraoOuBardo ? 2 : 1);
    final d = _dados.rollDice(1, 6);
    final gasto = distritos < 1 ? 1 : distritos;
    turnos += gasto;
    ponto.tentativas++;
    if (d <= chance) {
      ponto.abertos++;
    } else {
      ponto.exaurido = true;
    }
    if (ponto.tentativas >= 2) ponto.exaurido = true;
    return TentativaDeAtalho(
      chance: chance,
      dado: d,
      ladraoOuBardo: ladraoOuBardo,
      turnosGastos: gasto,
      ponto: ponto,
    );
  }
}
