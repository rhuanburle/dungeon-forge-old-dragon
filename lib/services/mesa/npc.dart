// services/mesa/npc.dart
//
// NPC avulso: nome (Livro II, Tabela 4.1), aparência e personalidade
// (Livro I, Tabelas 4.1 e 4.2, ou Livro II, Tabelas 4.2 e 4.3) e histórico
// (Livro I, Tabela 4.3).

import '../../models/ficha.dart';
import '../../utils/dice_roller.dart';
import 'tabelas_de_personagem.dart';

export 'tabelas_de_personagem.dart' show RacaNpc, SexoNpc;

/// De que livro vêm a aparência e a personalidade.
enum FonteDosTracos {
  /// Três traços de cada, um por coluna, com a coluna especial no 6.
  livroI('Livro I, rápido'),

  /// Dois traços de cada, em colunas diferentes, das listas maiores.
  livroII('Livro II, detalhado');

  final String rotulo;
  const FonteDosTracos(this.rotulo);
}

/// Um traço sorteado, com o dado que o trouxe.
class Traco {
  final String valor;

  /// Os dados, sem o nome deles: "3", "6 e especial 2" (Livro I) ou
  /// "2 e 14" (Livro II, coluna e traço).
  final String rolagem;

  const Traco(this.valor, this.rolagem);
}

/// Nome sorteado pela Tabela 4.1 do Livro II.
class NomeSorteado {
  final String nome;
  final int dadoPrefixo;
  final int dadoSufixo;

  const NomeSorteado(this.nome, this.dadoPrefixo, this.dadoSufixo);
}

class NpcCompleto implements Ficha {
  final RacaNpc raca;
  final SexoNpc sexo;

  /// Dado da raça e do sexo, quando sorteados ("Tabela A3.1, 1d8: 5").
  final String? rolagemDaRaca;
  final String? rolagemDoSexo;

  final NomeSorteado nome;
  final FonteDosTracos fonte;
  final List<Traco> aparencia;
  final List<Traco> personalidade;

  /// Lugar, motivo, família e tragédia (Livro I, Tabela 4.3); nulo quando
  /// não foi pedido.
  final Map<String, Traco>? historico;

  const NpcCompleto({
    required this.raca,
    required this.sexo,
    this.rolagemDaRaca,
    this.rolagemDoSexo,
    required this.nome,
    required this.fonte,
    required this.aparencia,
    required this.personalidade,
    this.historico,
  });

  @override
  String get titulo => nome.nome;

  String get _tabelaAparencia => fonte == FonteDosTracos.livroI
      ? 'Livro I, 4.1, 1d6'
      : 'Livro II, 4.3, 1d4 e 1d20';
  String get _tabelaPersonalidade => fonte == FonteDosTracos.livroI
      ? 'Livro I, 4.2, 1d6'
      : 'Livro II, 4.2, 1d4 e 1d20';

  static String _lista(List<Traco> ts) =>
      ts.map((t) => t.valor.toLowerCase()).join(', ');

  static String _dados(List<Traco> ts) => ts.map((t) => t.rolagem).join('; ');

  @override
  List<MapEntry<String, String>> campos() => [
    MapEntry(
      ['Raça e sexo', ?rolagemDaRaca, ?rolagemDoSexo].join(', '),
      '${raca.rotulo}, ${sexo.rotulo.toLowerCase()}',
    ),
    MapEntry(
      'Nome, Livro II, 4.1, 1d6: ${nome.dadoPrefixo} e ${nome.dadoSufixo}',
      nome.nome,
    ),
    MapEntry(
      'Aparência, $_tabelaAparencia: ${_dados(aparencia)}',
      _lista(aparencia),
    ),
    MapEntry(
      'Personalidade, $_tabelaPersonalidade: ${_dados(personalidade)}',
      _lista(personalidade),
    ),
    if (historico case final h?)
      for (final e in h.entries)
        MapEntry(
          '${e.key}, Livro I, 4.3, 1d6: ${e.value.rolagem}',
          e.value.valor,
        ),
    if (historico != null)
      const MapEntry(
        'Histórico',
        'Encaixe nos seis modelos de frase do Livro I, p. 53 e 54.',
      ),
  ];
}

/// Sorteia NPCs pelas tabelas de personagem do Livro I e do Livro II.
class GeradorDeNpc {
  final DiceRoller _dados;

  GeradorDeNpc([DiceRoller? dados]) : _dados = dados ?? DiceRoller();

  /// Raça pela Tabela A3.1 do Livro II (p. 149), a dos plebeus que viram
  /// ajudantes: 1d6 só com as raças do Livro I, 1d8 com as do Livro II.
  (RacaNpc, String) racaAleatoria({bool comRacasDoLivroII = true}) {
    final lados = comRacasDoLivroII ? 8 : 6;
    final d = _dados.rollDice(1, lados);
    return (RacaNpc.daTabelaA31(d), 'Tabela A3.1, 1d$lados: $d');
  }

  (SexoNpc, String) sexoAleatorio() {
    final d = _dados.rollDice(1, 2);
    return (d == 1 ? SexoNpc.masculino : SexoNpc.feminino, '1d2: $d');
  }

  /// Livro II, Tabela 4.1 (p. 38): 1d6 para o prefixo e 1d6 para o sufixo.
  NomeSorteado nome(RacaNpc raca, SexoNpc sexo) {
    final coluna = nomesDoLivroII[raca]![sexo]!;
    final p = _dados.rollDice(1, 6);
    final s = _dados.rollDice(1, 6);
    return NomeSorteado('${coluna[p - 1].$1}${coluna[s - 1].$2}', p, s);
  }

  /// Livro I, Tabelas 4.1 e 4.2 (p. 52 e 53): 1d6 em cada uma das três
  /// primeiras colunas; o 6 manda jogar 1d6 na coluna especial. A especial
  /// vale uma vez só (duas dariam "horrível" e "lindo" juntos): outro 6
  /// rola de novo na própria coluna.
  List<Traco> tracosDoLivroI(TabelaDeTracosLivroI tabela) {
    final tracos = <Traco>[];
    var especialUsada = false;
    for (var c = 0; c < tabela.colunas.length; c++) {
      var d = _dados.rollDice(1, 6);
      final dados = <int>[d];
      while (d == 6 && especialUsada) {
        d = _dados.rollDice(1, 6);
        dados.add(d);
      }
      if (d < 6) {
        tracos.add(Traco(tabela.entradas[c][d - 1], dados.join(', ')));
        continue;
      }
      especialUsada = true;
      final e = _dados.rollDice(1, 6);
      tracos.add(
        Traco(tabela.especial[e - 1], '${dados.join(', ')} e especial $e'),
      );
    }
    return tracos;
  }

  /// Livro II, Tabelas 4.2 e 4.3 (p. 39 e 41): 1d4 para a coluna e 1d20
  /// para o traço, [quantos] traços em colunas diferentes (o livro sugere
  /// 2 ou 3). Coluna repetida rola o 1d4 de novo. O 20 manda jogar mais
  /// duas vezes: a coluna dele fica gasta e a conta sobe dois, até as
  /// quatro colunas acabarem.
  List<Traco> tracosDoLivroII(List<List<String>> tabela, {int quantos = 2}) {
    final tracos = <Traco>[];
    final usadas = <int>{};
    var faltam = quantos;
    while (faltam > 0 && usadas.length < tabela.length) {
      int coluna;
      do {
        coluna = _dados.rollDice(1, 4);
      } while (usadas.contains(coluna));
      usadas.add(coluna);
      final d = _dados.rollDice(1, 20);
      if (d == 20) {
        faltam += 1; // gasta esta coluna e pede mais duas jogadas
        continue;
      }
      tracos.add(Traco(tabela[coluna - 1][d - 1], '$coluna e $d'));
      faltam--;
    }
    return tracos;
  }

  /// Livro I, Tabela 4.3 (p. 54): 1d6 em cada coluna.
  Map<String, Traco> historico() => {
    for (final e in historicoDoLivroI.entries)
      e.key: () {
        final d = _dados.rollDice(1, 6);
        return Traco(e.value[d - 1], '$d');
      }(),
  };

  /// NPC completo. Sem [raca] ou [sexo], sorteia os dois.
  NpcCompleto gerar({
    RacaNpc? raca,
    SexoNpc? sexo,
    FonteDosTracos fonte = FonteDosTracos.livroI,
    bool comHistorico = true,
  }) {
    String? rolagemDaRaca;
    String? rolagemDoSexo;
    if (raca == null) (raca, rolagemDaRaca) = racaAleatoria();
    if (sexo == null) (sexo, rolagemDoSexo) = sexoAleatorio();
    final n = nome(raca, sexo);
    final (aparencia, personalidade) = switch (fonte) {
      FonteDosTracos.livroI => (
        tracosDoLivroI(aparenciaDoLivroI),
        tracosDoLivroI(personalidadeDoLivroI),
      ),
      FonteDosTracos.livroII => (
        tracosDoLivroII(aparenciaDoLivroII),
        tracosDoLivroII(personalidadeDoLivroII),
      ),
    };
    return NpcCompleto(
      raca: raca,
      sexo: sexo,
      rolagemDaRaca: rolagemDaRaca,
      rolagemDoSexo: rolagemDoSexo,
      nome: n,
      fonte: fonte,
      aparencia: aparencia,
      personalidade: personalidade,
      historico: comHistorico ? historico() : null,
    );
  }
}
