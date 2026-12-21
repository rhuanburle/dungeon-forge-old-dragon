// services/urban/perigos.dart
//
// Perigos urbanos (Guia de Campanha Urbana, apêndice A, pp. 102–107):
// alagamentos, cercos, incêndios, invasões, monstros gigantes, motins,
// pestes, tempestades, terremotos e desastres mágicos. Cada perigo traz
// seus efeitos resumidos e rola as chances em 1d6 que o livro dá.

import 'dart:math';

import '../../models/ficha.dart';
import '../../utils/dice_roller.dart';

enum PerigoUrbano {
  alagamento('Alagamento', 102),
  cerco('Cerco', 102),
  incendio('Incêndio', 103),
  invasao('Invasão', 103),
  monstro('Monstro gigante', 104),
  motim('Motim', 105),
  peste('Peste', 105),
  tempestade('Tempestade', 106),
  terremoto('Terremoto', 107),
  desastreMagico('Desastre mágico', 107);

  const PerigoUrbano(this.rotulo, this.pagina);
  final String rotulo;
  final int pagina;
}

String _chance(int n) => n == 1 ? '1 em 1d6' : '1–$n em 1d6';

/// Uma chance em 1d6 do perigo, já rolada.
class TesteDePerigo {
  final String nome;
  final int chance;
  final int dado;
  final String seSim;
  final String seNao;

  const TesteDePerigo(
    this.nome,
    this.chance,
    this.dado,
    this.seSim,
    this.seNao,
  );

  bool get ocorreu => dado <= chance;

  MapEntry<String, String> get campo =>
      MapEntry('$nome, ${_chance(chance)}: $dado', ocorreu ? seSim : seNao);
}

/// Um perigo rolado: os efeitos de sempre e as chances que caíram.
class FichaDePerigo implements Ficha {
  final PerigoUrbano perigo;
  final List<TesteDePerigo> testes;

  /// Campos na ordem em que aparecem, com os testes no meio.
  final List<MapEntry<String, String>> _campos;

  const FichaDePerigo(this.perigo, this.testes, this._campos);

  @override
  String get titulo => perigo.rotulo;

  @override
  List<MapEntry<String, String>> campos() => [
    MapEntry('Fonte', 'Guia de Campanha Urbana, p. ${perigo.pagina}.'),
    ..._campos,
  ];
}

const _desabastecido =
    'Sim: a cidade fica desabastecida; ligue Desabastecido no Mercado '
    '(p. 26).';
const _abastecida = 'Não: o abastecimento aguenta.';
const _turba =
    'Sim: uma turba em pânico varre as ruas; 1d6 de dano e derruba quem '
    'estiver na área (JPD evita o dano).';
const _semTurba = 'Não: o povo foge sem atropelar ninguém.';

/// Baixas da peste com quarentena: 10% por distrito fechado, até 80%
/// (p. 106).
int baixasDaPeste(int fechados) => min(fechados * 10, 80);

class GeradorDePerigos {
  final DiceRoller _dados;

  GeradorDePerigos([DiceRoller? dados]) : _dados = dados ?? DiceRoller();

  int _d6() => _dados.rollDice(1, 6);

  TesteDePerigo _teste(String nome, int chance, String seSim, String seNao) =>
      TesteDePerigo(nome, chance, _d6(), seSim, seNao);

  /// Rola o [perigo]. [rendicao] vale na invasão; [vizinhos], [fechados] e
  /// [distritos] valem na peste.
  FichaDePerigo rolar(
    PerigoUrbano perigo, {
    bool rendicao = false,
    int vizinhos = 2,
    int fechados = 1,
    int distritos = 5,
  }) {
    final testes = <TesteDePerigo>[];
    final campos = <MapEntry<String, String>>[];
    void fixo(String rotulo, String texto) =>
        campos.add(MapEntry(rotulo, texto));
    TesteDePerigo teste(String nome, int chance, String sim, String nao) {
      final t = _teste(nome, chance, sim, nao);
      testes.add(t);
      campos.add(t.campo);
      return t;
    }

    switch (perigo) {
      case PerigoUrbano.alagamento:
        fixo('Submerso', 'Só se move nadando (combate subaquático, LB2).');
        fixo(
          'Equipamento',
          'O que está solto se molha, e cada item tem 1–4 em 1d6 de ser '
              'levado pela água.',
        );
        fixo(
          'Luz',
          'Tocha ou lanterna fora de um lugar seco e firme se apaga na hora.',
        );
        teste('Desabastecimento', 2, _desabastecido, _abastecida);
        fixo(
          'Contramedidas',
          'Subir: do 2º andar para cima, ou ao telhado de um prédio baixo.',
        );
      case PerigoUrbano.cerco:
        for (final (classe, chance) in const [
          ('um mago', 2),
          ('um ladrão', 4),
          ('um clérigo', 4),
          ('um guerreiro', 5),
        ]) {
          teste(
            'Convocação de $classe',
            chance,
            'Sim: vai para as forças de defesa da cidade.',
            'Não é chamado.',
          );
        }
        fixo(
          'Lei marcial',
          'Crimes leves e médios têm julgamento sumário e a pena vira '
              'serviço militar; graves e especiais, morte. Toque de recolher '
              'ao anoitecer e a guarda mais dura.',
        );
        teste(
          'Desabastecimento',
          5,
          '$_desabastecido Pode virar motim.',
          _abastecida,
        );
        fixo(
          'Inanição',
          'Se faltar tudo, a população começa a passar fome (LB2, p. 78).',
        );
      case PerigoUrbano.incendio:
        fixo(
          'Fumaça',
          '1d4 de dano por turno a quem está no incêndio, até ficar a mais '
              'de 30 m da linha do fogo.',
        );
        teste('Turba descontrolada', 3, _turba, _semTurba);
        teste('Desabastecimento', 2, _desabastecido, _abastecida);
        fixo(
          'Contramedidas',
          'Fugir para o lado contrário ao do fogo, que em geral também '
              'escapa da turba.',
        );
      case PerigoUrbano.invasao:
        teste(
          'Bombardeio',
          1,
          'Sim: alguém (role para cada um) é atingido por projétil ou '
              'estilhaço.',
          'Os projéteis passam longe.',
        );
        teste(
          'Incêndio',
          5,
          'Sim: começa um incêndio (veja Incêndio).',
          'Sem fogo, por ora.',
        );
        teste(
          rendicao ? 'Brutalidade, a cidade se rendeu' : 'Brutalidade',
          rendicao ? 2 : 4,
          'Sim: este habitante morre na invasão (role para cada um).',
          'Este habitante sobrevive.',
        );
        teste('Turba descontrolada', 3, _turba, _semTurba);
        fixo(
          'Saque',
          'Casas revistadas, gente atacada, bens destruídos ou levados.',
        );
      case PerigoUrbano.monstro:
        fixo(
          'Sem defesa',
          'A cidade é destruída, a menos que alguém, como o grupo, detenha '
              'a criatura.',
        );
        fixo(
          'A cada rodada de combate',
          '1d10% das construções caem e morre 1d6 × 10% de quem ainda vive. '
              'Use "Rodada do monstro".',
        );
        fixo(
          'Abandono',
          'Mais de 80% das construções no chão ou mais de 60% da população '
              'morta: a cidade é abandonada de vez.',
        );
      case PerigoUrbano.motim:
        final repressao = teste(
          'Repressão',
          5,
          'Sim: o governo manda a guarda ou o exército dispersar.',
          'Não: o governo não reage.',
        );
        final turba = repressao.ocorreu
            ? teste('Turba descontrolada', 3, _turba, _semTurba)
            : null;
        if (turba == null || !turba.ocorreu) {
          teste(
            'Vox populi',
            1,
            'Sim: o governo cai, e vem um tempo de instabilidade.',
            'O governo se segura.',
          );
        }
        final meses = _dados.rollDice(1, 4) + 2;
        fixo(
          'Rigor, 1d4+2',
          'Por $meses meses depois do motim (ou até prenderem os líderes): '
              'patrulhas com o dobro de guardas, -2 nas reações da guarda e '
              'réus julgados como forasteiros (-1).',
        );
      case PerigoUrbano.peste:
        fixo(
          'Fechados',
          'Distrito com os primeiros doentes é isolado: ninguém entra, sai '
              'ou passa.',
        );
        for (var i = 1; i <= vizinhos; i++) {
          final d = _d6();
          final dias = d <= 3 ? _dados.rollDice(1, 4) : null;
          campos.add(
            MapEntry(
              'Vizinho $i, 1–3 em 1d6: $d',
              dias == null
                  ? 'Sem casos.'
                  : 'Aparecem casos em $dias ${dias == 1 ? 'dia' : 'dias'} '
                        '(1d4).',
            ),
          );
        }
        final quarentena = fechados * 2 > distritos;
        fixo(
          'Quarentena',
          quarentena
              ? '$fechados de $distritos distritos fechados: a cidade inteira '
                    'fecha para gente, animais e mercadorias.'
              : '$fechados de $distritos distritos fechados: a quarentena vem '
                    'quando passar da metade.',
        );
        if (quarentena) {
          teste(
            'Desabastecimento',
            5,
            '$_desabastecido Pode virar motim.',
            _abastecida,
          );
          fixo(
            'Baixas',
            '${baixasDaPeste(fechados)}% da população morre (10% por '
                'distrito fechado, até 80%).',
          );
        }
        teste(
          'Contágio num distrito fechado',
          3,
          'Sim: adoece.',
          'Não adoece.',
        );
        if (quarentena) {
          teste(
            'Contágio na cidade em quarentena',
            4,
            'Sim: adoece.',
            'Não adoece. Quem passa nos dois testes fica imune, mas não pode '
                'sair.',
          );
        }
      case PerigoUrbano.tempestade:
        fixo(
          'Combate',
          'Corpo a corpo é Difícil; à distância, impossível; magia, normal.',
        );
        fixo(
          'Equipamento',
          'O que não está guardado ou amarrado tem 1–5 em 1d6 de se perder, '
              'item a item.',
        );
        fixo('Luz', 'Tocha e lanterna descobertas se apagam na hora.');
        teste(
          'Alagamento',
          2,
          'Sim: as ruas alagam (veja Alagamento).',
          'Os bueiros dão conta.',
        );
        teste('Desabastecimento', 1, _desabastecido, _abastecida);
        fixo('Contramedidas', 'Procurar abrigo.');
      case PerigoUrbano.terremoto:
        teste(
          'Demolição de ruínas',
          5,
          'Sim: as construções em ruínas viram escombros.',
          'As ruínas aguentam.',
        );
        teste(
          'Demolição de construções resistentes',
          2,
          'Sim: até as construções resistentes vêm abaixo.',
          'As construções resistentes aguentam.',
        );
        teste(
          'Fenda',
          3,
          'Sim: o chão se abre sob alguém; JPD para se agarrar e não cair.',
          'O chão aguenta.',
        );
        teste('Desabastecimento', 3, _desabastecido, _abastecida);
        fixo(
          'Contramedidas',
          'Sair de lugar instável ou coberto e ir para um espaço aberto, '
              'como uma praça.',
        );
      case PerigoUrbano.desastreMagico:
        fixo(
          'Efeitos',
          'Monte com os efeitos dos outros perigos deste apêndice.',
        );
        fixo(
          'Na zona',
          'Mais de 1 turno ali pede JPS Difícil; na falha, um efeito '
              'temporário ou permanente à escolha do Mestre.',
        );
        fixo(
          'Aberrações',
          'Monstros Únicos (LB3, apêndice VIII, p. 196) servem para as '
              'criaturas mutadas.',
        );
    }
    return FichaDePerigo(perigo, testes, campos);
  }
}

/// Uma rodada de combate contra um monstro gigante na cidade.
class RodadaDoMonstro implements Ficha {
  final int numero;
  final int dadoDasConstrucoes;
  final int dadoDaPopulacao;

  /// Totais, em %, depois desta rodada.
  final int construcoesDestruidas;
  final int populacaoMorta;

  const RodadaDoMonstro({
    required this.numero,
    required this.dadoDasConstrucoes,
    required this.dadoDaPopulacao,
    required this.construcoesDestruidas,
    required this.populacaoMorta,
  });

  bool get abandonada => construcoesDestruidas > 80 || populacaoMorta > 60;

  @override
  String get titulo => abandonada
      ? 'Rodada $numero: a cidade será abandonada'
      : 'Rodada $numero do monstro';

  @override
  List<MapEntry<String, String>> campos() => [
    MapEntry(
      'Construções, 1d10%: $dadoDasConstrucoes',
      '$construcoesDestruidas% destruídas até agora.',
    ),
    MapEntry(
      'Vivos, 1d6 × 10%: $dadoDaPopulacao',
      'Morrem ${dadoDaPopulacao * 10}% de quem vivia; $populacaoMorta% da '
          'população já morreu.',
    ),
    if (abandonada)
      const MapEntry(
        'Abandono',
        'Passou de 80% das construções ou de 60% da população: ninguém fica.',
      ),
  ];
}

/// O ataque inteiro, rodada a rodada (p. 105).
class AtaqueDeMonstroGigante {
  final DiceRoller _dados;
  int _construcoes = 0;

  /// Fração da população que ainda vive.
  double _vivos = 1;
  final List<RodadaDoMonstro> rodadas = [];

  AtaqueDeMonstroGigante([DiceRoller? dados]) : _dados = dados ?? DiceRoller();

  bool get abandonada => rodadas.isNotEmpty && rodadas.last.abandonada;

  void recomecar() {
    _construcoes = 0;
    _vivos = 1;
    rodadas.clear();
  }

  RodadaDoMonstro rodada() {
    final c = _dados.rollDice(1, 10);
    final p = _dados.rollDice(1, 6);
    _construcoes = min(_construcoes + c, 100);
    _vivos *= 1 - p / 10;
    final r = RodadaDoMonstro(
      numero: rodadas.length + 1,
      dadoDasConstrucoes: c,
      dadoDaPopulacao: p,
      construcoesDestruidas: _construcoes,
      populacaoMorta: ((1 - _vivos) * 100).round(),
    );
    rodadas.add(r);
    return r;
  }
}
