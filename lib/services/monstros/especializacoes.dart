// services/monstros/especializacoes.dart
//
// Especializações para monstros (Livro III, Apêndice X, pp. 202–204):
// modificadores somados à ficha da criatura e as habilidades que cada uma
// traz. O XP novo sai da Tabela A7.5 (p. 195), igual à 9.4 do Livro I.

import '../../models/ficha.dart';
import '../../utils/dice_roller.dart';
import '../../utils/experiencia.dart';
import 'sorteio.dart';

/// O que a especialização soma a cada estatística da ficha.
class Modificadores {
  final int dv;
  final int ca;
  final int jp;
  final int mv;
  final int mo;
  final int ataque;
  final int dano;

  /// Filhote: os DV caem pela metade em vez de somar.
  final bool dvPelaMetade;

  /// Possuído: a moral passa a ser 12, seja qual for.
  final bool moralSempre12;

  const Modificadores({
    this.dv = 0,
    this.ca = 0,
    this.jp = 0,
    this.mv = 0,
    this.mo = 0,
    this.ataque = 0,
    this.dano = 0,
    this.dvPelaMetade = false,
    this.moralSempre12 = false,
  });

  Modificadores vezes(int n) => Modificadores(
    dv: dv * n,
    ca: ca * n,
    jp: jp * n,
    mv: mv * n,
    mo: mo * n,
    ataque: ataque * n,
    dano: dano * n,
    dvPelaMetade: dvPelaMetade,
    moralSempre12: moralSempre12,
  );

  /// DV depois da especialização (0 = menos de 1 DV). A metade arredonda
  /// para baixo.
  int aplicarDv(int base) => dvPelaMetade ? base ~/ 2 : base + dv;

  /// "CA +3, JP -1, MV +3, MO +2, ataque +4, dano +3", sem o que não muda.
  String get texto {
    String s(int v) => v > 0 ? '+$v' : '$v';
    final partes = [
      if (ca != 0) 'CA ${s(ca)}',
      if (jp != 0) 'JP ${s(jp)}',
      if (mv != 0) 'MV ${s(mv)}',
      if (moralSempre12) 'MO sempre 12' else if (mo != 0) 'MO ${s(mo)}',
      if (ataque != 0) 'ataque ${s(ataque)}',
      if (dano != 0) 'dano ${s(dano)}',
    ];
    return partes.isEmpty ? 'nenhum' : partes.join(', ');
  }
}

/// As dez especializações, com a página e os modificadores da tabela de
/// cada uma.
enum Especializacao {
  aberracao(
    'Aberração',
    202,
    Modificadores(dv: 2, ca: 2, mv: -1, mo: 1, ataque: 1, dano: 2),
    sorteiaHabilidades: true,
  ),
  batedor('Batedor', 203, Modificadores()),
  brutal(
    'Brutal',
    203,
    Modificadores(dv: 3, ca: 3, jp: -1, mv: 3, mo: 2, ataque: 4, dano: 3),
    sorteiaHabilidades: true,
  ),
  campeao(
    'Campeão',
    203,
    Modificadores(dv: 3, ca: 1, jp: 2, mo: 2, ataque: 5, dano: 3),
  ),
  filhote(
    'Filhote',
    203,
    Modificadores(ca: -3, jp: -2, ataque: -5, dano: -3, dvPelaMetade: true),
  ),
  gigante(
    'Gigante',
    203,
    Modificadores(dv: 4, ca: -1, jp: -1, mv: 3, mo: 1, ataque: 3, dano: 4),
  ),
  lider(
    'Líder',
    204,
    Modificadores(dv: 2, ca: 3, jp: 1, mo: 2, ataque: 2, dano: 1),
  ),
  possuido(
    'Possuído',
    204,
    Modificadores(dv: 3, ca: 4, jp: 2, ataque: 4, dano: 4, moralSempre12: true),
    sorteiaHabilidades: true,
  ),
  velho('Velho', 204, Modificadores(dv: 5, jp: -2, ataque: 1, dano: 3)),
  xama('Xamã', 204, Modificadores(dv: 1, ca: -1, jp: 2));

  const Especializacao(
    this.nome,
    this.pagina,
    this.modificadores, {
    this.sorteiaHabilidades = false,
  });

  final String nome;

  /// Página impressa do Livro III.
  final int pagina;
  final Modificadores modificadores;

  /// Aberração, Brutal e Possuído: uma habilidade à escolha e mais uma
  /// sorteada a cada 3 DV, sem repetir. As outras levam todas as suas.
  final bool sorteiaHabilidades;

  List<HabilidadeDeEspecializacao> get habilidades => [
    for (final h in HabilidadeDeEspecializacao.values)
      if (h.de == this) h,
  ];
}

/// Habilidades das especializações, com o nome do livro.
enum HabilidadeDeEspecializacao {
  gosma(Especializacao.aberracao, 'Gosma'),
  veneno(Especializacao.aberracao, 'Veneno', contaXp: true),
  anatomiaTosca(Especializacao.aberracao, 'Anatomia Tosca'),
  acido(Especializacao.aberracao, 'Ácido'),
  membrosExtras(Especializacao.aberracao, 'Membros Extras'),
  duasCabecas(Especializacao.aberracao, 'Duas Cabeças'),
  montaria(Especializacao.batedor, 'Montaria'),
  tamanho(Especializacao.brutal, 'Tamanho'),
  atropelar(Especializacao.brutal, 'Atropelar'),
  inquebravel(Especializacao.brutal, 'Inquebrável'),
  ataques2(Especializacao.brutal, 'Ataques 2'),
  agarrar(Especializacao.brutal, 'Agarrar'),
  moral(Especializacao.lider, 'Moral'),
  encantar(Especializacao.possuido, 'Encantar', contaXp: true),
  imunidade(Especializacao.possuido, 'Imunidade'),
  auraAterrorizante(Especializacao.possuido, 'Aura Aterrorizante'),
  menteForte(Especializacao.possuido, 'Mente Forte'),
  abracarOCaos(Especializacao.possuido, 'Abraçar o Caos', contaXp: true),
  magia(Especializacao.xama, 'Magia', contaXp: true),
  transe(Especializacao.xama, 'Transe');

  const HabilidadeDeEspecializacao(this.de, this.nome, {this.contaXp = false});

  final Especializacao de;
  final String nome;

  /// Conta como habilidade especial na Tabela A7.5 (p. 195): magia ou algo
  /// parecido, e ataques que matam como o veneno. Agarrar não conta.
  final bool contaXp;
}

/// Venenos que a Aberração pode ter, no 1d3 (p. 202; detalhes no Livro II).
const venenosDaAberracao = ['paralisante', 'sonífero', 'alucinógeno'];

/// Uma habilidade aplicada, já com os números da criatura.
class HabilidadeAplicada {
  final HabilidadeDeEspecializacao habilidade;

  /// A que o Mestre escolheu (ou que o cartão sorteou no lugar dele).
  final bool escolhida;
  final String detalhe;

  const HabilidadeAplicada(
    this.habilidade,
    this.detalhe, {
    this.escolhida = false,
  });
}

/// Uma criatura com especialização.
class MonstroEspecializado implements Ficha {
  final Especializacao especializacao;
  final int dvBase;

  /// Gigante: quantas categorias de tamanho acima da original.
  final int categorias;
  final List<HabilidadeAplicada> habilidades;

  const MonstroEspecializado({
    required this.especializacao,
    required this.dvBase,
    this.categorias = 1,
    this.habilidades = const [],
  });

  /// Gigante soma os bônus uma vez por categoria de tamanho (p. 203).
  Modificadores get modificadores => especializacao == Especializacao.gigante
      ? especializacao.modificadores.vezes(categorias)
      : especializacao.modificadores;

  int get dv => modificadores.aplicarDv(dvBase);

  int get habilidadesQueContamXp =>
      habilidades.where((h) => h.habilidade.contaXp).length;

  int get xp => xpDoMonstro(dv, habilidades: habilidadesQueContamXp);

  static String dvTexto(int dv) => dv == 0 ? 'menos de 1' : '$dv';

  @override
  String get titulo => especializacao.nome;

  @override
  List<MapEntry<String, String>> campos() {
    final e = especializacao;
    final xpTexto = switch (habilidadesQueContamXp) {
      0 => '$xp',
      1 => '$xp, com 1 habilidade especial da especialização',
      final n => '$xp, com $n habilidades especiais da especialização',
    };
    return [
      MapEntry('Ficha', 'Livro III, Apêndice X, p. ${e.pagina}'),
      MapEntry('Dados de Vida', '${dvTexto(dvBase)} → ${dvTexto(dv)}'),
      if (e == Especializacao.gigante)
        MapEntry(
          'Tamanho',
          categorias == 1
              ? '1 categoria acima'
              : '$categorias categorias acima, bônus contados $categorias vezes',
        ),
      MapEntry('Modificadores', modificadores.texto),
      if (e.sorteiaHabilidades)
        MapEntry(
          'Habilidades',
          '1 à escolha e 1 sorteada a cada 3 DV: ${habilidades.length}',
        ),
      for (final h in habilidades)
        MapEntry(
          h.escolhida ? '${h.habilidade.nome} (escolhida)' : h.habilidade.nome,
          h.detalhe,
        ),
      MapEntry(
        'XP',
        '$xpTexto; some as da ficha original (Tabela A7.5, p. 195)',
      ),
    ];
  }
}

/// Aplica as especializações com os dados de [dados].
class GeradorDeEspecializacoes {
  final DiceRoller dados;

  GeradorDeEspecializacoes([DiceRoller? dados]) : dados = dados ?? DiceRoller();

  /// Uma das dez, no 1d10.
  Especializacao sortear() => Especializacao.values[dados.rollDice(1, 10) - 1];

  /// Quantas habilidades leva uma criatura de [dv] DV, já especializada:
  /// uma mais uma a cada 3 DV (9 DV dão 4), até acabar a lista.
  static int quantasHabilidades(Especializacao e, int dv) {
    if (!e.sorteiaHabilidades) return e.habilidades.length;
    final n = 1 + dv ~/ 3;
    final total = e.habilidades.length;
    return n > total ? total : n;
  }

  /// Aplica [e] a uma criatura de [dvBase] DV (0 = menos de 1). Nas que
  /// sorteiam habilidades, [escolhida] é a do Mestre; sem ela, sorteia
  /// também essa. A contagem usa os DV depois da especialização.
  MonstroEspecializado aplicar(
    Especializacao e, {
    required int dvBase,
    int categorias = 1,
    HabilidadeDeEspecializacao? escolhida,
  }) {
    if (dvBase < 0) throw ArgumentError.value(dvBase, 'dvBase', 'negativo');
    if (categorias < 1) {
      throw ArgumentError.value(categorias, 'categorias', 'a partir de 1');
    }
    if (escolhida != null && escolhida.de != e) {
      throw ArgumentError.value(escolhida, 'escolhida', 'não é de ${e.nome}');
    }
    final base = MonstroEspecializado(
      especializacao: e,
      dvBase: dvBase,
      categorias: categorias,
    );
    final dv = base.dv;
    final escolhidas = <(HabilidadeDeEspecializacao, bool)>[];
    if (e.sorteiaHabilidades) {
      final restantes = e.habilidades;
      final primeira = escolhida ?? sortearDe(dados, restantes).$1;
      restantes.remove(primeira);
      escolhidas.add((primeira, true));
      final quantas = quantasHabilidades(e, dv);
      while (escolhidas.length < quantas) {
        final (h, _) = sortearDe(dados, restantes);
        restantes.remove(h);
        escolhidas.add((h, false));
      }
    } else {
      escolhidas.addAll([for (final h in e.habilidades) (h, false)]);
    }
    return MonstroEspecializado(
      especializacao: e,
      dvBase: dvBase,
      categorias: categorias,
      habilidades: [
        for (final (h, escolhida) in escolhidas)
          HabilidadeAplicada(h, _detalhe(h, dv), escolhida: escolhida),
      ],
    );
  }

  /// Resumo curto, com o que é preciso rolar já rolado.
  String _detalhe(HabilidadeDeEspecializacao h, int dv) {
    final porDv = dv < 1 ? 1 : dv;
    return switch (h) {
      HabilidadeDeEspecializacao.gosma =>
        'Coberta de gosma: 1 em 1d6 de grudar no que tocar.',
      HabilidadeDeEspecializacao.veneno => () {
        final d = dados.rollDice(1, 3);
        return 'Ataque natural envenena, JPC evita; age 1d6+5 rodadas '
            'depois. Veneno ${venenosDaAberracao[d - 1]} (1d3: $d).';
      }(),
      HabilidadeDeEspecializacao.anatomiaTosca =>
        'Imune a crítico; tira $porDv de todo dano que sofre.',
      HabilidadeDeEspecializacao.acido => 'Cospe ácido: 1d4 de dano.',
      HabilidadeDeEspecializacao.membrosExtras => () {
        final d = dados.rollDice(1, 4);
        return '$d ${d == 1 ? 'membro' : 'membros'} a mais (1d4): ataca 2 '
            'alvos, ou 2 vezes o mesmo com duas armas.';
      }(),
      HabilidadeDeEspecializacao.duasCabecas => 'Surpresa contra ela no 1d8.',
      HabilidadeDeEspecializacao.montaria => () {
        final d = dados.rollDice(1, 6);
        return d <= 2
            ? 'Vem montado (1d6: $d, monta com 1-2).'
            : 'Vem a pé (1d6: $d, monta com 1-2).';
      }(),
      HabilidadeDeEspecializacao.tamanho =>
        'Uma categoria de tamanho acima (média vira grande).',
      HabilidadeDeEspecializacao.atropelar =>
        'Faz investida contra quantos inimigos quiser.',
      HabilidadeDeEspecializacao.inquebravel =>
        'Segue lutando 1d4 rodadas depois de chegar a 0 PV, então morre.',
      // O livro só dá o nome, sem regra ao lado.
      HabilidadeDeEspecializacao.ataques2 =>
        'O livro traz só o nome; leia como dois ataques.',
      HabilidadeDeEspecializacao.agarrar =>
        'Dois acertos seguidos com arma natural agarram: 2d8 enquanto segura.',
      HabilidadeDeEspecializacao.moral =>
        'Os da mesma espécie testam moral com +1 enquanto ele luta.',
      HabilidadeDeEspecializacao.encantar =>
        'Olhar nos olhos por 1 rodada: como Enfeitiçar Pessoas; JPS com -2 '
            'evita.',
      HabilidadeDeEspecializacao.imunidade =>
        'Só magia e arma mágica ferem; água benta, 1d6 por frasco.',
      HabilidadeDeEspecializacao.auraAterrorizante =>
        'Quem tem menos de $porDv DV: JPS ou foge 1d4 turnos, com 1-3 em '
            '1d6 de largar o que segura.',
      HabilidadeDeEspecializacao.menteForte =>
        'Imune a magia que mexe com a mente.',
      HabilidadeDeEspecializacao.abracarOCaos =>
        'Proteção Contra Alinhamento (Ordem) $porDv '
            '${porDv == 1 ? 'vez' : 'vezes'} por dia.',
      HabilidadeDeEspecializacao.magia =>
        'Conjura como Clérigo de $porDvº nível.',
      HabilidadeDeEspecializacao.transe =>
        'Enquanto luta, os da mesma espécie fazem ataques fáceis.',
    };
  }
}
