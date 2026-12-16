// tables/urban/tabela_urbana.dart
//
// Estrutura mínima e autocontida das tabelas do módulo Urbano
// (OD2 Guia de Campanha Urbana).

/// Uma faixa de resultados de dado que aponta para uma entrada da tabela.
class FaixaUrbana<T> {
  final int minimo;
  final int maximo;
  final T valor;

  const FaixaUrbana(this.minimo, this.maximo, this.valor);

  /// Atalho para uma faixa de um único resultado.
  const FaixaUrbana.unico(int resultado, this.valor)
    : minimo = resultado,
      maximo = resultado;

  bool contem(int resultado) => resultado >= minimo && resultado <= maximo;

  /// Texto da faixa como impresso no livro (ex.: "2–98" ou "7").
  String get rotulo => minimo == maximo ? '$minimo' : '$minimo–$maximo';
}

/// Tabela aleatória do Guia Urbano: um dado e uma lista de faixas.
class TabelaUrbana<T> {
  /// Nome da tabela como impresso (ex.: "Tabela 1.2 Classe Social").
  final String nome;

  /// Página impressa do Guia de Campanha Urbana.
  final int pagina;

  /// Notação do dado jogado (ex.: "1d100", "2d6").
  final String dado;

  final List<FaixaUrbana<T>> faixas;

  const TabelaUrbana({
    required this.nome,
    required this.pagina,
    required this.dado,
    required this.faixas,
  });

  /// Cria uma tabela em que a entrada `i` corresponde ao resultado `i + 1`.
  factory TabelaUrbana.sequencial({
    required String nome,
    required int pagina,
    required String dado,
    required List<T> valores,
  }) {
    return TabelaUrbana<T>(
      nome: nome,
      pagina: pagina,
      dado: dado,
      faixas: [
        for (var i = 0; i < valores.length; i++)
          FaixaUrbana<T>.unico(i + 1, valores[i]),
      ],
    );
  }

  int get minimo => faixas.first.minimo;
  int get maximo => faixas.last.maximo;

  /// Referência curta para exibição (ex.: "Tabela 1.2, p. 16").
  String get referencia => '$nome, p. $pagina';

  /// Devolve a entrada correspondente ao [resultado] do dado.
  T consultar(int resultado) {
    for (final faixa in faixas) {
      if (faixa.contem(resultado)) return faixa.valor;
    }
    throw RangeError(
      'Resultado $resultado fora da $nome ($dado: $minimo–$maximo)',
    );
  }
}
