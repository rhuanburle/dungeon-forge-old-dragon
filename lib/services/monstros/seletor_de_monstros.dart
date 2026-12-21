// services/monstros/seletor_de_monstros.dart
//
// Escolher monstro por DV, habitat ou conceito, pelas listas do Livro III
// (Apêndice XIV, pp. 220–227). Lista os que servem ou sorteia um.

import '../../data/listas_lb3.dart';
import '../../data/monstros_lb3.dart';
import '../../models/ficha.dart';
import '../../utils/dice_roller.dart';
import 'sorteio.dart';

/// Uma criatura das listas por DV, com o que as outras listas dizem dela.
class MonstroDoLb3 implements Ficha {
  /// Nome como na lista por DV ("Dragão Branco Jovem").
  final String nome;

  /// Quase sempre uma; o Espectro está em duas.
  final List<FaixaDeDv> faixas;

  const MonstroDoLb3(this.nome, this.faixas);

  /// Nome sem idade, tamanho ou cabeças, o das listas de habitat e conceito.
  String get base => nomeBaseLb3(nome);

  int get pagina => paginasLb3[base]!;

  Set<HabitatLb3> get habitats => {
    for (final e in monstrosPorHabitat.entries)
      if (e.value.contains(base)) e.key,
  };

  Set<ConceitoLb3> get conceitos => {
    for (final e in monstrosPorConceito.entries)
      if (e.value.contains(base)) e.key,
  };

  /// Quantidade, XP e tesouro, quando o índice das tabelas de encontro tem
  /// esta criatura com este nome.
  EntradaLb3? get entrada => entradaLb3(nome);

  @override
  String get titulo => nome;

  @override
  List<MapEntry<String, String>> campos() {
    final hs = habitats;
    final e = entrada;
    return [
      MapEntry('Dados de Vida', faixas.map((f) => f.rotulo).join(' ou ')),
      MapEntry(
        'Habitat',
        hs.isEmpty
            ? 'Nenhum nas listas'
            : [
                for (final h in HabitatLb3.values)
                  if (hs.contains(h)) h.rotulo,
              ].join(', '),
      ),
      MapEntry(
        'Conceito',
        [
          for (final c in ConceitoLb3.values)
            if (conceitos.contains(c)) c.rotulo,
        ].join(', '),
      ),
      MapEntry('Ficha', 'Livro III, p. $pagina'),
      if (e != null && e.errantes != null)
        MapEntry(
          'Quantidade',
          '${e.vaga ? '${e.errantes} vagando' : 'não vaga'}, '
              '${e.temCovil ? '${e.covil} no covil' : 'sem covil'}',
        ),
      if (e?.xp case final xp?) MapEntry('XP', '$xp cada'),
      if (e?.tesouro case final t?) MapEntry('Tesouro', t),
    ];
  }
}

/// O que o Mestre pediu. Nulo é "qualquer um".
class FiltroDeMonstros {
  final FaixaDeDv? faixa;
  final HabitatLb3? habitat;
  final ConceitoLb3? conceito;

  /// Com um habitat escolhido, inclui também os da lista "Qualquer".
  final bool comOsDeQualquerHabitat;

  const FiltroDeMonstros({
    this.faixa,
    this.habitat,
    this.conceito,
    this.comOsDeQualquerHabitat = true,
  });

  bool serve(MonstroDoLb3 m) {
    if (faixa != null && !m.faixas.contains(faixa)) return false;
    if (conceito != null && !m.conceitos.contains(conceito)) return false;
    final h = habitat;
    if (h == null) return true;
    final hs = m.habitats;
    return hs.contains(h) ||
        (comOsDeQualquerHabitat &&
            h != HabitatLb3.qualquer &&
            hs.contains(HabitatLb3.qualquer));
  }

  /// "4 DV, Florestas (e qualquer habitat), Animal".
  String get descricao {
    final partes = [
      if (faixa case final f?) f.rotulo,
      if (habitat case final h?)
        comOsDeQualquerHabitat && h != HabitatLb3.qualquer
            ? '${h.rotulo} (e qualquer habitat)'
            : h.rotulo,
      if (conceito case final c?) c.rotulo,
    ];
    return partes.isEmpty ? 'Todos' : partes.join(', ');
  }
}

/// Todas as criaturas das listas por DV, cada nome uma vez, na ordem das
/// faixas.
final List<MonstroDoLb3> monstrosDoLb3 = () {
  final faixas = <String, List<FaixaDeDv>>{};
  for (final e in monstrosPorDv.entries) {
    for (final nome in e.value) {
      (faixas[nome] ??= []).add(e.key);
    }
  }
  return [for (final e in faixas.entries) MonstroDoLb3(e.key, e.value)];
}();

List<MonstroDoLb3> monstrosQueServem(FiltroDeMonstros filtro) =>
    monstrosDoLb3.where(filtro.serve).toList();

/// Os que servem, agrupados pela faixa de DV.
class ListaDeMonstros implements Ficha {
  final FiltroDeMonstros filtro;
  final List<MonstroDoLb3> monstros;

  ListaDeMonstros(this.filtro) : monstros = monstrosQueServem(filtro);

  @override
  String get titulo => switch (monstros.length) {
    0 => 'Nenhum monstro',
    1 => '1 monstro',
    final n => '$n monstros',
  };

  @override
  List<MapEntry<String, String>> campos() {
    if (monstros.isEmpty) {
      return [
        MapEntry('Filtros', filtro.descricao),
        const MapEntry('Dica', 'Nada nas listas do livro; solte um filtro.'),
      ];
    }
    return [
      MapEntry('Filtros', filtro.descricao),
      for (final f in FaixaDeDv.values)
        if (filtro.faixa == null || filtro.faixa == f)
          if (monstros.where((m) => m.faixas.contains(f)).toList()
              case final daFaixa when daFaixa.isNotEmpty)
            MapEntry(
              f.rotulo,
              daFaixa.map((m) => '${m.nome} (p. ${m.pagina})').join(', '),
            ),
      const MapEntry('Fonte', 'Livro III, Apêndice XIV, p. 220 a 227'),
    ];
  }
}

/// Um monstro sorteado entre os que servem.
class MonstroSorteado implements Ficha {
  final MonstroDoLb3 monstro;
  final FiltroDeMonstros filtro;
  final int numero;
  final int entre;

  const MonstroSorteado(this.monstro, this.filtro, this.numero, this.entre);

  @override
  String get titulo => monstro.titulo;

  @override
  List<MapEntry<String, String>> campos() => [
    ...monstro.campos(),
    MapEntry('Sorteio', '$numero de $entre (${filtro.descricao})'),
  ];
}

class SeletorDeMonstros {
  final DiceRoller dados;

  SeletorDeMonstros([DiceRoller? dados]) : dados = dados ?? DiceRoller();

  /// Nulo quando nenhum serve.
  MonstroSorteado? sortear(FiltroDeMonstros filtro) {
    final ms = monstrosQueServem(filtro);
    if (ms.isEmpty) return null;
    final (m, n) = sortearDe(dados, ms);
    return MonstroSorteado(m, filtro, n, ms.length);
  }
}
