// services/urban/dados_urbanos.dart
//
// Rolagens do módulo Urbano: consulta de tabelas, notação de dados e
// resolução dos colchetes de variação "[1d4 – 1. a | 2. b | ...]".

import '../../tables/urban/tabela_urbana.dart';
import '../../utils/dice_roller.dart';

/// Resultado de uma consulta a uma tabela: qual tabela, o dado, o valor
/// obtido no dado e a entrada correspondente.
class Sorteio<T> {
  final String tabela;
  final int pagina;
  final String dado;
  final int resultado;
  final T valor;

  const Sorteio({
    required this.tabela,
    required this.pagina,
    required this.dado,
    required this.resultado,
    required this.valor,
  });

  /// Ex.: "1d100: 57".
  String get rolagem => '$dado: $resultado';

  /// Ex.: "Tabela 1.2 Classe Social, p. 16".
  String get referencia => '$tabela, p. $pagina';
}

/// Uma rolagem de quantidade encontrada em um texto (ex.: "2d4" = 5).
class RolagemQuantidade {
  final String expressao;
  final int total;

  const RolagemQuantidade(this.expressao, this.total);

  @override
  String toString() => '$expressao = $total';
}

/// Uma variação resolvida de um colchete "[1d4 – ...]".
class VariacaoResolvida {
  final String dado;
  final int resultado;
  final String escolha;

  const VariacaoResolvida(this.dado, this.resultado, this.escolha);

  @override
  String toString() => '$dado: $resultado → $escolha';
}

/// Texto com os colchetes de variação já resolvidos.
class TextoResolvido {
  final String texto;
  final List<VariacaoResolvida> variacoes;

  const TextoResolvido(this.texto, this.variacoes);
}

final RegExp _notacao = RegExp(r'^(\d*)d(\d+)$');
final RegExp _colchete = RegExp(r'\[(\d*d\d+)\s*–\s*(.*?)\]');
final RegExp _opcao = RegExp(r'^(\d+)(?:\s*[–-]\s*(\d+))?\.\s*(.+)$');
final RegExp _quantidade = RegExp(
  r'(\d+)d(\d+)(?:\s*([+-])\s*(\d+))?(?:\s*x\s*(\d+))?',
);

/// Envoltório do [DiceRoller] do app usado por todos os geradores urbanos.
///
/// Todas as rolagens passam por [DiceRoller.rollDice], então testes podem
/// injetar um `DiceRoller` com resultados determinísticos.
class RoladorUrbano {
  final DiceRoller _roller;

  RoladorUrbano([DiceRoller? roller]) : _roller = roller ?? DiceRoller();

  /// Rola [vezes] dados de [lados] lados e soma.
  int rolar(int lados, [int vezes = 1]) => _roller.rollDice(vezes, lados);

  /// Rola uma notação simples ("1d6", "2d6", "1d100").
  int rolarNotacao(String notacao) {
    final m = _notacao.firstMatch(notacao.trim().toLowerCase());
    if (m == null) {
      throw FormatException('Notação de dado inválida: $notacao');
    }
    final vezes = m[1]!.isEmpty ? 1 : int.parse(m[1]!);
    return rolar(int.parse(m[2]!), vezes);
  }

  /// Joga o dado da [tabela] e devolve a entrada sorteada.
  Sorteio<T> consultar<T>(TabelaUrbana<T> tabela) =>
      consultarCom(tabela, rolarNotacao(tabela.dado));

  /// Devolve a entrada da [tabela] para um [resultado] já obtido.
  Sorteio<T> consultarCom<T>(TabelaUrbana<T> tabela, int resultado) {
    return Sorteio<T>(
      tabela: tabela.nome,
      pagina: tabela.pagina,
      dado: tabela.dado,
      resultado: resultado,
      valor: tabela.consultar(resultado),
    );
  }

  /// Resolve cada "[1d4 – 1. a | 2. b | 3. c | 4. d]" do [texto] jogando o
  /// dado indicado e trocando o colchete pela opção sorteada.
  TextoResolvido resolverVariacoes(String texto) {
    final variacoes = <VariacaoResolvida>[];
    final resolvido = texto.replaceAllMapped(_colchete, (m) {
      final dado = m[1]!;
      final opcoes = m[2]!.split('|').map((o) => o.trim()).toList();
      final resultado = rolarNotacao(dado);
      for (final opcao in opcoes) {
        final om = _opcao.firstMatch(opcao);
        if (om == null) continue;
        final de = int.parse(om[1]!);
        final ate = om[2] == null ? de : int.parse(om[2]!);
        if (resultado >= de && resultado <= ate) {
          variacoes.add(VariacaoResolvida(dado, resultado, om[3]!));
          // No começo de uma frase ("... fumaça. [1d4 – ...]") a opção
          // sorteada ganha maiúscula.
          final antes = texto.substring(0, m.start).trimRight();
          final inicio = RegExp(r'[.!?]$').hasMatch(antes);
          final escolha = om[3]!;
          return inicio
              ? escolha[0].toUpperCase() + escolha.substring(1)
              : escolha;
        }
      }
      throw StateError('Sem opção para $dado = $resultado em "${m[0]}"');
    });
    return TextoResolvido(resolvido, variacoes);
  }

  /// Rola as quantidades escritas no [texto] (ex.: "2d4", "1d2+1",
  /// "2d10 x 10") e devolve cada total. O texto não é alterado.
  List<RolagemQuantidade> rolarQuantidades(String texto) {
    return [
      for (final m in _quantidade.allMatches(texto))
        RolagemQuantidade(m[0]!.trim(), _totalQuantidade(m)),
    ];
  }

  int _totalQuantidade(RegExpMatch m) {
    var total = rolar(int.parse(m[2]!), int.parse(m[1]!));
    if (m[3] != null) {
      final mod = int.parse(m[4]!);
      total += m[3] == '+' ? mod : -mod;
    }
    if (m[5] != null) total *= int.parse(m[5]!);
    return total;
  }
}
