// services/urban/marco_urbano.dart
//
// Marcos Urbanos e Rejornada (Guia de Campanha Urbana pp. 80–87): a
// cidade-base entre as expedições, dia a dia, com a Trilha de Ocorrências
// (Tabela 4.1), as dez localidades, o Arredor e a bebedeira na taverna.

import '../../models/ficha.dart';
import '../../utils/dice_roller.dart';

/// Treinar ou farrear: 100 PO por nível, que voltam como o mesmo XP
/// (pp. 84–87).
int custoDoTreino(int nivel) => 100 * nivel;

/// As localidades da Folha de Marcos Urbanos, na ordem do 1d10 (p. 82).
enum LocalidadeDoMarco {
  igreja('Igreja', [
    MapEntry(
      'Vende',
      'Curar Ferimentos (1d8 PV) 150 PO; Curar Doenças 450 PO; Neutralizar '
          'Veneno 600 PO; Poção de Cura (1d8+1), 1d4 por estadia, 1.000 PO '
          'cada; aprendiz de clérigo, 3d6 × 10 PO por missão.',
    ),
    MapEntry('Compra', 'Nada.'),
    MapEntry('Treino', 'Clérigos e especialistas, um por estadia.'),
  ]),
  loja('Loja', [
    MapEntry(
      'Vende',
      'Itens gerais, recipientes e vasilhames de uma aldeia (Tabela 2.4, '
          'p. 25; cartão Mercado, Aldeia).',
    ),
    MapEntry('Compra', 'Itens gerais e vasilhames, pela metade do preço.'),
    MapEntry('Treino', 'Nenhum.'),
  ]),
  torre('Torre do Mago', [
    MapEntry(
      'Vende',
      'Grimório em branco 100 PO; sábio para perguntas simples 400 PO (LB1, '
          'p. 76); identificar item mágico 5.000 PO, pronto só na próxima '
          'estadia; aprendiz de mago, 3d6 × 10 PO por missão.',
    ),
    MapEntry('Compra', 'Carcaças e partes de monstros (LB3, p. 10).'),
    MapEntry(
      'Treino',
      'Magos e especialistas, um por estadia, com a biblioteca da torre.',
    ),
  ]),
  ferreiro('Ferreiro', [
    MapEntry(
      'Vende',
      'Armas de uma aldeia, a preço normal; armaduras de uma cidade, a '
          'preço de escassez (× 2).',
    ),
    MapEntry('Compra', 'Armas e armaduras, pela metade do preço.'),
    MapEntry('Treino', 'Nenhum.'),
  ]),
  penhor('Penhor', [
    MapEntry(
      'Vende',
      'Avaliação de gemas e objetos de valor por 10% do valor; banco por '
          '10% do que for guardado.',
    ),
    MapEntry(
      'Compra',
      'Gemas e objetos de valor pela metade do preço; quem avaliou ali tem a '
          'avaliação de volta.',
    ),
    MapEntry('Treino', 'Nenhum.'),
  ]),
  taverna('Taverna', [
    MapEntry(
      'Bebedeira',
      'Cada dia custa 1d4+2 × 10 PO e rende 1d4 rumores e 1d6 ajudantes, a '
          '1 PO por missão cada.',
    ),
    MapEntry(
      'Farra',
      'Uma por grupo por estadia: 100 PO por nível viram o mesmo XP, mas '
          'subir de nível ainda pede o treino da classe. 1 em 1d6 de virar '
          'briga.',
    ),
    MapEntry('Compra', 'Nada.'),
  ]),
  guilda('Guilda de Ladrões', [
    MapEntry('Quem entra', 'Só ladrões e ladrões especialistas.'),
    MapEntry(
      'Vende',
      'Ferramentas de ladrão 50 PO; adaga 1 PO; besta de mão 30 PO; '
          'virotes, 2d10+10 por estadia, 2 PP cada; aprendiz de ladrão, '
          '3d6 × 10 PO por missão.',
    ),
    MapEntry('Compra', 'Nada.'),
    MapEntry('Treino', 'Ladrões e especialistas, um por estadia e jogador.'),
  ]),
  posto('Posto da Guarda', [
    MapEntry(
      'Vende',
      'Mercenários: 1d4 arqueiros a 10 PO e 1d6 soldados leves a 5 PO, por '
          'missão cada; montarias, transporte e carga de uma cidade, a '
          'preço de escassez (× 2); mensagem 1 PO por dia de viagem; '
          'aprendiz de guerreiro, 3d6 × 10 PO por missão.',
    ),
    MapEntry('Compra', 'Nada.'),
    MapEntry('Treino', 'Guerreiros e especialistas, um por estadia.'),
  ]),
  estalagem('Estalagem', [
    MapEntry('Pouso', '10 PO por dia, com todas as refeições.'),
    MapEntry('Repouso', 'Um dia de repouso cura 1d3+1 PV.'),
  ]),
  arredor('Arredor', [
    MapEntry(
      'Pouso',
      'De graça, mas gasta 1 ração de viagem por dia e rola um evento a '
          'cada manhã.',
    ),
    MapEntry('Repouso', 'Um dia de repouso cura 1d3+1 PV.'),
  ]);

  const LocalidadeDoMarco(this.rotulo, this.detalhes);
  final String rotulo;
  final List<MapEntry<String, String>> detalhes;

  int get numero => index + 1;

  static LocalidadeDoMarco doDado(int d) => values[d - 1];
}

/// Uma ficha com título e campos prontos.
class _Relato implements Ficha {
  @override
  final String titulo;
  final List<MapEntry<String, String>> _campos;

  const _Relato(this.titulo, this._campos);

  @override
  List<MapEntry<String, String>> campos() => _campos;
}

/// Uma estadia no Marco Urbano, dia a dia.
class EstadiaNoMarco {
  final DiceRoller _dados;

  int dia = 1;

  /// O dado da Trilha de Ocorrências, de 1 a 6 (p. 82).
  int trilha = 1;

  /// Depois de um Clima Estranho, as ocorrências vão às especiais.
  bool climaEstranho = false;
  bool caravanaAtrasada = false;
  bool encerrada = false;
  final Set<LocalidadeDoMarco> destruidas = {};

  /// O que o dia seguinte não deixa fazer.
  String? restricao;

  EstadiaNoMarco([DiceRoller? dados]) : _dados = dados ?? DiceRoller();

  void recomecar() {
    dia = 1;
    trilha = 1;
    climaEstranho = false;
    caravanaAtrasada = false;
    encerrada = false;
    destruidas.clear();
    restricao = null;
  }

  int _d(int vezes, int lados) => _dados.rollDice(vezes, lados);

  /// Teste de Ocorrência no fim do dia (p. 83, Tabela 4.1).
  Ficha fimDoDia() {
    final numero = dia;
    final campos = <MapEntry<String, String>>[];
    final d = _d(1, 6);
    restricao = null;
    String nome;
    if (d > trilha) {
      nome = 'sem incidentes';
      campos.add(
        MapEntry(
          'Ocorrência, ${trilha == 1 ? '1' : '1–$trilha'} em 1d6: $d',
          'O dia acaba em paz; a trilha sobe para ${trilha + 1}.',
        ),
      );
      trilha = (trilha + 1).clamp(1, 6);
    } else {
      campos.add(
        MapEntry(
          'Ocorrência, ${trilha == 1 ? '1' : '1–$trilha'} em 1d6: $d',
          climaEstranho
              ? 'Acontece algo, direto nas Ocorrências Especiais.'
              : 'Acontece algo.',
        ),
      );
      final r = _d(2, 6);
      if (climaEstranho) {
        // Só a ocorrência seguinte ao clima estranho vai às especiais.
        climaEstranho = false;
        nome = _especial(r, campos);
      } else {
        nome = _comum(r, campos);
      }
    }
    dia++;
    return _Relato('Fim do dia $numero: $nome', [...campos, ...estado()]);
  }

  String _comum(int r, List<MapEntry<String, String>> campos) {
    final rotulo = 'Ocorrência, 2d6: $r';
    switch (r) {
      case <= 3:
        climaEstranho = true;
        trilha = (trilha + 1).clamp(1, 6);
        campos.add(
          MapEntry(
            rotulo,
            'Clima estranho: algo está para acontecer. A trilha sobe para '
            '$trilha em vez de voltar a 1, e a próxima ocorrência da '
            'estadia vai direto às especiais.',
          ),
        );
        return 'clima estranho';
      case <= 5:
        final quantas = _d(1, 3);
        final novas = <LocalidadeDoMarco>[];
        for (var i = 0; i < quantas && destruidas.length < 10; i++) {
          var l = LocalidadeDoMarco.doDado(_d(1, 10));
          while (destruidas.contains(l)) {
            l = LocalidadeDoMarco.doDado(_d(1, 10));
          }
          destruidas.add(l);
          novas.add(l);
        }
        trilha = 1;
        campos.add(
          MapEntry(
            rotulo,
            'Incêndio à noite: $quantas ${quantas == 1 ? 'localidade' : 'localidades'} '
            '(1d3, cada uma no 1d10) ficam destruídas até o fim da '
            'estadia: ${novas.map((l) => '${l.numero}. ${l.rotulo}').join(', ')}.',
          ),
        );
        return 'incêndio';
      case <= 8:
        caravanaAtrasada = true;
        trilha = 1;
        campos.add(
          MapEntry(
            rotulo,
            'Caravana atrasada: tudo à venda fica em escassez, pelo dobro, '
            'até o fim da estadia; o que já era de escassez custa o '
            'quádruplo.',
          ),
        );
        return 'caravana atrasada';
      case <= 10:
        campos.add(MapEntry(rotulo, 'Vai para as Ocorrências Especiais.'));
        return _especial(_d(2, 6), campos);
      default:
        final bandidos = _d(2, 4);
        trilha = 1;
        campos.add(
          MapEntry(
            rotulo,
            'Ataque: $bandidos bandidos (2d4) investem contra o Marco. '
            'Defender ou fugir, o que encerra a estadia.',
          ),
        );
        return 'ataque';
    }
  }

  String _especial(int r, List<MapEntry<String, String>> campos) {
    final rotulo = 'Especial, 2d6: $r';
    switch (r) {
      case <= 3:
        campos.add(
          MapEntry(rotulo, 'Nada acontece, e a trilha fica em $trilha.'),
        );
        return 'nada acontece';
      case <= 5:
        trilha = 1;
        restricao = 'Desabastecimento: só treinos funcionam.';
        campos.add(
          MapEntry(
            rotulo,
            'Desabastecimento: nada para comprar; só dá para treinar.',
          ),
        );
        return 'desabastecimento';
      case <= 8:
        trilha = 1;
        restricao = 'Feriado santo: só compra e venda.';
        campos.add(
          MapEntry(
            rotulo,
            'Feriado santo: só compra e venda; nada de treino, farra ou '
            'contratação.',
          ),
        );
        return 'feriado santo';
      case <= 10:
        trilha = 1;
        restricao = 'Medo: só a Estalagem e o Arredor abrem.';
        campos.add(
          MapEntry(
            rotulo,
            'Medo: um rumor fala de um mal por perto. Amanhã só a Estalagem '
            'e o Arredor funcionam.',
          ),
        );
        return 'medo';
      default:
        encerrada = true;
        destruidas.addAll(LocalidadeDoMarco.values);
        campos.add(
          MapEntry(
            rotulo,
            'Incêndio completo: o Marco Urbano acaba de vez e todos se '
            'mudam. A estadia termina, e o grupo precisa achar outro '
            'Marco.',
          ),
        );
        return 'incêndio completo';
    }
  }

  /// Evento do Arredor para cada um que acorda acampado ali (p. 87).
  Ficha arredor(int acampados) {
    final campos = <MapEntry<String, String>>[];
    for (var i = 1; i <= acampados; i++) {
      final r = _d(2, 6);
      final rotulo = 'Acampado $i, 2d6: $r';
      switch (r) {
        case 2:
          final f = _d(1, 6);
          campos.add(
            MapEntry(
              rotulo,
              f <= 3
                  ? 'Incêndio (1–3 em 1d6: $f): a barraca pegou fogo; teste a '
                        'JP do equipamento (LB2, p. 53).'
                  : 'Incêndio (1–3 em 1d6: $f): o fogo poupou a barraca.',
            ),
          );
        case 3:
          campos.add(
            MapEntry(rotulo, 'Roubo de madrugada: some metade do dinheiro.'),
          );
        case 4:
          campos.add(
            MapEntry(
              rotulo,
              'Ataque à noite: ${_d(2, 4)} bandidos (2d4) contra o '
              'Arredor.',
            ),
          );
        case 5:
          campos.add(
            MapEntry(
              rotulo,
              'Farra dos outros acampados: passa o dia seguinte dormindo.',
            ),
          );
        default:
          campos.add(MapEntry(rotulo, 'Nada acontece.'));
      }
    }
    if (acampados == 0) {
      campos.add(const MapEntry('Arredor', 'Ninguém dormiu no Arredor.'));
    }
    return _Relato('Manhã do dia $dia no Arredor', campos);
  }

  /// Um dia de bebedeira na taverna (p. 86); os rumores vêm à parte.
  Ficha bebedeira() {
    final gasto = (_d(1, 4) + 2) * 10;
    final ajudantes = _d(1, 6);
    final briga = _d(1, 6);
    return _Relato('Bebedeira na taverna', [
      MapEntry('Gasto, 1d4+2 × 10', '$gasto PO.'),
      MapEntry(
        'Ajudantes, 1d6',
        '$ajudantes dispostos, a 1 PO por missão cada.',
      ),
      MapEntry(
        'Briga, 1 em 1d6: $briga',
        briga == 1
            ? 'Numa farra, isto vira briga: use o cartão Briga de taverna.'
            : 'Numa farra, a noite passa sem briga.',
      ),
    ]);
  }

  /// O que vem em quantidade limitada nesta estadia (pp. 83–86).
  Ficha estoques() => _Relato('Estoques da estadia', [
    MapEntry('Poções de Cura, 1d4', '${_d(1, 4)} na Igreja.'),
    MapEntry('Virotes, 2d10+10', '${_d(2, 10) + 10} na Guilda.'),
    MapEntry('Arqueiros, 1d4', '${_d(1, 4)} no Posto da Guarda.'),
    MapEntry('Soldados leves, 1d6', '${_d(1, 6)} no Posto da Guarda.'),
    for (final a in const ['clérigo', 'mago', 'ladrão', 'guerreiro'])
      MapEntry('Aprendiz de $a, 3d6 × 10', '${_d(3, 6) * 10} PO por missão.'),
  ]);

  /// As localidades, com as destruídas marcadas.
  Ficha localidades() => _Relato('Localidades do Marco Urbano', [
    for (final l in LocalidadeDoMarco.values)
      for (final d in l.detalhes)
        MapEntry(
          '${l.numero}. ${l.rotulo}, ${d.key.toLowerCase()}',
          destruidas.contains(l) ? 'Destruída nesta estadia.' : d.value,
        ),
    const MapEntry(
      'Treino e farra',
      'Custam 100 PO por nível e dão o mesmo em XP. Só o treino faz subir de '
          'nível, mesmo que o XP venha da expedição.',
    ),
  ]);

  /// Como está a estadia.
  List<MapEntry<String, String>> estado() => [
    MapEntry(
      'Estadia',
      encerrada ? 'Encerrada.' : 'Dia $dia; trilha de ocorrências em $trilha.',
    ),
    if (destruidas.isNotEmpty && !encerrada)
      MapEntry('Destruídas', destruidas.map((l) => l.rotulo).join(', ')),
    if (caravanaAtrasada && !encerrada)
      const MapEntry('Escassez', 'Preços em dobro (o que já era, quádruplo).'),
    if (restricao case final r? when !encerrada) MapEntry('Amanhã', r),
  ];

  Ficha resumo() => _Relato('Estadia no Marco Urbano', [
    ...estado(),
    const MapEntry(
      'Cada dia',
      'Partir ou ficar (quem parte não volta até o fim da próxima sessão). '
          'Onde dormir: Estalagem ou Arredor. Uma localidade por personagem. '
          'No fim, o teste de ocorrência.',
    ),
  ]);
}
