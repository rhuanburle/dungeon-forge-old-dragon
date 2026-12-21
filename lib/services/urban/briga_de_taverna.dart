// services/urban/briga_de_taverna.dart
//
// Brigas de taverna (Guia de Campanha Urbana pp. 73–76): as regras não
// escritas, a multidão como um inimigo só, o nocaute, o fim da briga e a
// guarda que espera do lado de fora.

import '../../models/ficha.dart';
import '../../utils/dice_roller.dart';
import 'urban_results.dart';

/// Alguns brigões de taverna, com CA e chance de nocaute em 1d6 (p. 76).
enum Brigao {
  arruaceiros('Arruaceiros', 10, 1),
  estudantes('Estudantes', 11, 1),
  marinheiros('Marinheiros', 10, 2),
  corpulentos('Corpulentos', 11, 2),
  exAventureiros('Ex-aventureiros', 12, 2),
  poderoso('Aventureiro poderoso', 14, 3);

  const Brigao(this.rotulo, this.ca, this.nocaute);
  final String rotulo;
  final int ca;
  final int nocaute;
}

/// Chance de um golpe certeiro nocautear, em 1d6 (p. 75): 1, ou o
/// modificador de Força quando positivo e maior; +1 com arma improvisada e
/// +1 na rodada seguinte a improvisar uma arma.
int chanceDeNocaute({
  int forca = 0,
  bool armaImprovisada = false,
  bool improvisouAntes = false,
}) {
  final base = forca > 1 ? forca : 1;
  return (base + (armaImprovisada ? 1 : 0) + (improvisouAntes ? 1 : 0)).clamp(
    1,
    6,
  );
}

String _chance(int n) => n == 1 ? '1 em 1d6' : '1–$n em 1d6';

/// As regras não escritas, resumidas (p. 74).
const regrasDaBriga = [
  MapEntry('1. Desculpas', 'Um pedido de desculpas sincero encerra tudo.'),
  MapEntry(
    '2. Sem aço',
    'Só punhos e o que estiver à mão. Nada de armas nem de magia.',
  ),
  MapEntry('3. O ofendido abre', 'Ninguém bate antes do insultado.'),
  MapEntry(
    '4. Ajuda',
    'Os dois lados podem chamar ajuda; se um lado for muito maior, os '
        'neutros equilibram.',
  ),
  MapEntry('5. Quem perde paga', 'O estrago da casa fica com os perdedores.'),
  MapEntry('6. Caiu, acabou', 'O primeiro nocaute encerra a briga.'),
  MapEntry(
    '7. Quebrou, perdeu',
    'Quem quebra uma regra perde; quem saca uma arma vence, mas sai '
        'desonrado.',
  ),
];

/// O começo da briga: a multidão como um inimigo só e a guarda a caminho.
class InicioDaBriga implements Ficha {
  final Map<Brigao, int> contagem;

  /// 1d3+1 soldados em 2d6+1 rodadas (p. 76).
  final int soldados;
  final int rodadasDaGuarda;

  const InicioDaBriga({
    required this.contagem,
    required this.soldados,
    required this.rodadasDaGuarda,
  });

  int get brigoes => contagem.values.fold(0, (a, b) => a + b);

  double _media(int Function(Brigao) valor) =>
      contagem.entries.fold(0, (s, e) => s + valor(e.key) * e.value) / brigoes;

  /// Média da CA dos brigões, arredondada.
  int get ca => _media((b) => b.ca).round();

  /// Média da chance de nocaute, arredondada.
  int get nocaute => _media((b) => b.nocaute).round();

  @override
  String get titulo =>
      'A briga começa: $brigoes ${brigoes == 1 ? 'brigão' : 'brigões'}';

  @override
  List<MapEntry<String, String>> campos() => [
    MapEntry(
      'Brigões',
      [
        for (final e in contagem.entries)
          if (e.value > 0) '${e.value} ${e.key.rotulo.toLowerCase()}',
      ].join(', '),
    ),
    MapEntry(
      'Multidão',
      'Um inimigo só: CA $ca, nocaute ${_chance(nocaute)}; a BA é a média '
          'da dos brigões. Ataque desarmado (LB1, p. 83). Cada nocaute nela '
          'é um brigão a menos.',
    ),
    const MapEntry(
      'Começo',
      'Sem surpresa: o ofendido dá o primeiro golpe, e só então rola-se a '
          'iniciativa. Ninguém sai da briga até o fim, a não ser um bardo, '
          'que escapa sem ser visto.',
    ),
    const MapEntry(
      'Ações de briga',
      'No lugar do golpe: usar uma habilidade (não magia); mexer no cenário '
          '(não ataca nem é atacado, e o próximo ataque é Fácil); improvisar '
          'uma arma (não ataca, +1 no nocaute da rodada seguinte; a arma '
          'quebra ao usar).',
    ),
    const MapEntry(
      'Erro crítico',
      'Um 1 no d20 de um personagem acerta um aliado sorteado, que testa o '
          'nocaute.',
    ),
    MapEntry(
      'A guarda, 1d3+1 e 2d6+1',
      '$soldados soldados chegam em $rodadasDaGuarda rodadas, mas não '
          'entram: cercam a taverna e prendem os perdedores na saída.',
    ),
    for (final r in regrasDaBriga) MapEntry('Regra ${r.key}', r.value),
  ];
}

/// Um golpe que acertou: nocauteia ou não.
class GolpeDeBriga implements Ficha {
  final int chance;
  final int dado;

  const GolpeDeBriga(this.chance, this.dado);

  bool get nocaute => dado <= chance;

  @override
  String get titulo => nocaute ? 'Nocaute! A briga acabou' : 'Ainda de pé';

  @override
  List<MapEntry<String, String>> campos() => [
    MapEntry(
      'Nocaute, ${_chance(chance)}: $dado',
      nocaute
          ? 'O alvo cai desacordado, e com ele a briga acaba.'
          : 'O golpe acerta, mas o alvo continua de pé.',
    ),
  ];
}

/// O que acontece quando o primeiro cai (p. 75).
class FimDaBriga implements Ficha {
  final int diasDeOlhoRoxo;

  /// O rumor que os vencedores ganham, já confirmado.
  final RumorGerado rumor;

  const FimDaBriga(this.diasDeOlhoRoxo, this.rumor);

  @override
  String get titulo => 'Fim da briga';

  @override
  List<MapEntry<String, String>> campos() => [
    MapEntry(
      'Olho roxo, 1d4+1',
      'O nocauteado fica $diasDeOlhoRoxo dias com o olho roxo.',
    ),
    const MapEntry(
      'Perdedores',
      'Levantam o caído em silêncio, pagam o quebra-quebra e são postos '
          'para fora: perdem a hospedagem e o que já pagaram. Se a guarda '
          'chegou, vão presos.',
    ),
    const MapEntry(
      'Vencedores',
      'Arrumam a mesa e pedem uma rodada; hoje a casa toda paga por eles. '
          'Ninguém os provoca pelos próximos 30 dias. A guarda não os '
          'prende.',
    ),
    const MapEntry(
      'Desonrados',
      'Quem quebrou uma regra conta como perdedor e é quem a guarda leva.',
    ),
    for (final c in rumor.campos()) MapEntry('Rumor ganho: ${c.key}', c.value),
  ];
}

/// Alguém sacou uma arma: reforços para prender os culpados (p. 76).
class ArmasNaBriga implements Ficha {
  final int guardas;
  final int rodadas;

  const ArmasNaBriga(this.guardas, this.rodadas);

  @override
  String get titulo => 'Armas na briga';

  @override
  List<MapEntry<String, String>> campos() => [
    MapEntry(
      'Reforços, 2d4+1 em até 2d6 rodadas',
      '$guardas guardas chegam em até $rodadas rodadas para prender quem '
          'usou armas. Pode virar crime, até homicídio.',
    ),
  ];
}

class GeradorDeBriga {
  final DiceRoller _dados;

  GeradorDeBriga([DiceRoller? dados]) : _dados = dados ?? DiceRoller();

  /// Começa a briga com os brigões contados; sem nenhum, uma multidão de
  /// arruaceiros.
  InicioDaBriga comecar(Map<Brigao, int> contagem) {
    final validos = {
      for (final e in contagem.entries)
        if (e.value > 0) e.key: e.value,
    };
    return InicioDaBriga(
      contagem: validos.isEmpty ? {Brigao.arruaceiros: 1} : validos,
      soldados: _dados.rollDice(1, 3) + 1,
      rodadasDaGuarda: _dados.rollDice(2, 6) + 1,
    );
  }

  GolpeDeBriga golpe({
    int forca = 0,
    bool armaImprovisada = false,
    bool improvisouAntes = false,
  }) => GolpeDeBriga(
    chanceDeNocaute(
      forca: forca,
      armaImprovisada: armaImprovisada,
      improvisouAntes: improvisouAntes,
    ),
    _dados.rollDice(1, 6),
  );

  FimDaBriga terminar(RumorGerado rumor) =>
      FimDaBriga(_dados.rollDice(1, 4) + 1, rumor);

  ArmasNaBriga armasSacadas() =>
      ArmasNaBriga(_dados.rollDice(2, 4) + 1, _dados.rollDice(2, 6));
}
