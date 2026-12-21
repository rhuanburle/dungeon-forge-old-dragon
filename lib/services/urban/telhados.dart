// services/urban/telhados.dart
//
// Trajeto pelos telhados (Guia de Campanha Urbana pp. 47–48 e p. 100):
// quedas de quem não é ladrão, o tempo e o risco de ser visto do chão.

import '../../models/ficha.dart';
import '../../utils/dice_roller.dart';

/// Um personagem que não é ladrão, testando a queda a cada hexágono.
class CaminhanteDeTelhado {
  final bool sobrecarga;

  /// O 1d6 de cada hexágono, até a queda.
  final List<int> dados;
  final int? hexagonoDaQueda;

  /// 1d6 por andar (p. 100).
  final int? dano;

  const CaminhanteDeTelhado({
    required this.sobrecarga,
    required this.dados,
    this.hexagonoDaQueda,
    this.dano,
  });

  /// 1 em 1d6; 1–2 com sobrecarga (p. 100).
  int get chance => sobrecarga ? 2 : 1;
  bool get caiu => hexagonoDaQueda != null;
}

/// Um trajeto inteiro por cima dos telhados.
class TravessiaPelosTelhados implements Ficha {
  final int hexagonos;
  final int andares;
  final bool atalho;
  final List<CaminhanteDeTelhado> caminhantes;

  /// 1 em 1d6 de ser visto, só quando alguém no chão procura (p. 48).
  final int? dadoDoChao;

  const TravessiaPelosTelhados({
    required this.hexagonos,
    required this.andares,
    required this.atalho,
    required this.caminhantes,
    this.dadoDoChao,
  });

  /// 1 turno por hexágono; o atalho tira 1, até o mínimo de 1 (p. 100).
  int get turnos => atalho && hexagonos > 1 ? hexagonos - 1 : hexagonos;

  bool get visto => dadoDoChao == 1;

  int get quedas => caminhantes.where((c) => c.caiu).length;

  @override
  String get titulo => switch (quedas) {
    0 when visto => 'Pelos telhados: avistados',
    0 => 'Pelos telhados: ninguém caiu',
    1 => 'Pelos telhados: 1 queda',
    final n => 'Pelos telhados: $n quedas',
  };

  String _andares(int n) => n == 1 ? '1 andar' : '$n andares';

  @override
  List<MapEntry<String, String>> campos() => [
    MapEntry(
      'Trajeto',
      '$hexagonos ${hexagonos == 1 ? 'hexágono' : 'hexágonos'}, $turnos '
          '${turnos == 1 ? 'turno' : 'turnos'}'
          '${atalho ? ' (por um atalho, 1 a menos)' : ''}.',
    ),
    const MapEntry('Eventos urbanos', 'Não acontecem por cima dos telhados.'),
    if (dadoDoChao case final d?)
      MapEntry(
        'Visto do chão, 1 em 1d6: $d',
        visto
            ? 'Quem procura no chão avista o grupo.'
            : 'Quem procura no chão não vê ninguém.',
      )
    else
      const MapEntry(
        'Visto do chão',
        'Ninguém procura pelos telhados: o grupo passa oculto.',
      ),
    for (final (i, c) in caminhantes.indexed)
      MapEntry(
        'Não ladrão ${i + 1}${c.sobrecarga ? ' (sobrecarga)' : ''}, '
        '${c.chance == 1 ? '1' : '1–2'} em 1d6 por hexágono: '
        '${c.dados.join(', ')}',
        c.caiu
            ? 'Cai no ${c.hexagonoDaQueda}º hexágono: ${_andares(andares)}, '
                  '${c.dano} de dano (${andares}d6).'
            : 'Atravessa.',
      ),
    MapEntry(
      'Ladrões',
      caminhantes.isEmpty
          ? 'Só ladrões no grupo: ninguém testa queda.'
          : 'Não testam queda.',
    ),
    const MapEntry(
      'Pelo caminho',
      'Para subir: escalar, ir por dentro da construção ou pular de uma '
          'janela. No mesmo quarteirão os telhados ficam a até 1 m; entre '
          'quarteirões, um salto de até 2,5 m sobre a ruela. Avenidas, '
          'praças, canais e rios obrigam a desviar.',
    ),
  ];
}

/// Rola um trajeto de [hexagonos] por cima dos telhados. [naoLadroes] é
/// quantos não são ladrões, dos quais [comSobrecarga] carregam demais.
/// [andares] dá a altura da queda; [procurando] diz se alguém no chão
/// procura o grupo nos telhados.
TravessiaPelosTelhados atravessarTelhados({
  required int hexagonos,
  int naoLadroes = 0,
  int comSobrecarga = 0,
  int andares = 2,
  bool atalho = false,
  bool procurando = false,
  required DiceRoller dados,
}) {
  final caminhantes = <CaminhanteDeTelhado>[];
  for (var i = 0; i < naoLadroes; i++) {
    // Os de sobrecarga vêm por último na lista.
    final sobrecarga = i >= naoLadroes - comSobrecarga;
    final chance = sobrecarga ? 2 : 1;
    final rolados = <int>[];
    int? queda;
    for (var h = 1; h <= hexagonos; h++) {
      final d = dados.rollDice(1, 6);
      rolados.add(d);
      if (d <= chance) {
        queda = h;
        break;
      }
    }
    caminhantes.add(
      CaminhanteDeTelhado(
        sobrecarga: sobrecarga,
        dados: rolados,
        hexagonoDaQueda: queda,
        dano: queda == null ? null : dados.rollDice(andares, 6),
      ),
    );
  }
  return TravessiaPelosTelhados(
    hexagonos: hexagonos,
    andares: andares,
    atalho: atalho,
    caminhantes: caminhantes,
    dadoDoChao: procurando ? dados.rollDice(1, 6) : null,
  );
}
