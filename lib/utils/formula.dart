import 'dice_roller.dart';

/// Uma fórmula de dados como os livros escrevem: "3", "d6", "2d4",
/// "1d2+1", "5+1d3", "4d6+10", "1d4-1", "2d10 x 10", "1d6+1x10" e
/// "1d6 × 1.000".
///
/// O total é `(fixo + vezes·d·lados + ajuste) × multiplicador`: o
/// multiplicador vale para tudo o que vem antes dele, como em "1d6+1x10",
/// que é (1d6+1) × 10 (LB3 p. 185). O ponto do multiplicador separa
/// milhar ("1.000").
///
/// É o único leitor de fórmulas do app; quem rola passa um [DiceRoller],
/// então os testes controlam o resultado.
class Formula {
  /// Parcela fixa antes do dado ("5" em "5+1d3").
  final int fixo;

  /// Quantos dados; zero numa fórmula só de número ("3").
  final int vezes;

  /// Lados de cada dado; zero sem dado.
  final int lados;

  /// Soma (ou subtrai, se negativo) depois do dado ("+1" em "1d2+1").
  final int ajuste;

  /// Multiplica o total ("10" em "2d10 x 10").
  final int multiplicador;

  const Formula({
    this.fixo = 0,
    this.vezes = 0,
    this.lados = 0,
    this.ajuste = 0,
    this.multiplicador = 1,
  });

  static const _dado =
      r'(\d*)d(\d+)(?:\s*([+-])\s*(\d+))?'
      r'(?:\s*[x×*]\s*(\d{1,3}(?:\.\d{3})+|\d+))?';

  static final RegExp _inteira = RegExp(
    '^(?:(\\d+)\\+)?$_dado\$',
    caseSensitive: false,
  );

  /// Fórmula no meio de um texto: exige a quantidade de dados ("1d6", não
  /// "d6") e não pega número solto nem parcela fixa antes do dado, que no
  /// texto costumam ser outra coisa.
  static final RegExp _noTexto = RegExp(
    '(?<!\\w)(?=\\d+d\\d)$_dado',
    caseSensitive: false,
  );

  /// Lê uma fórmula inteira, sem ligar para espaços; [FormatException] se
  /// não for uma.
  static Formula parse(String texto) {
    final t = texto.replaceAll(RegExp(r'\s'), '');
    final numero = int.tryParse(t);
    if (numero != null && numero >= 0) return Formula(fixo: numero);
    final m = _inteira.firstMatch(t);
    if (m == null) throw FormatException('Fórmula de dados inválida', texto);
    return _de(m, comFixo: true);
  }

  /// Como [parse], mas nulo em vez de erro.
  static Formula? tentar(String texto) {
    try {
      return parse(texto);
    } on FormatException {
      return null;
    }
  }

  /// Cada fórmula escrita no meio de [texto], com o trecho onde está.
  static Iterable<(RegExpMatch, Formula)> noTexto(String texto) =>
      _noTexto.allMatches(texto).map((m) => (m, _de(m)));

  /// Troca cada fórmula do [texto] pelo que [valor] devolver para ela.
  static String trocarNoTexto(String texto, String Function(Formula) valor) =>
      texto.replaceAllMapped(_noTexto, (m) => valor(_de(m)));

  /// [comFixo]: o grupo 1 é a parcela fixa e os do dado vêm depois.
  static Formula _de(Match m, {bool comFixo = false}) {
    final i = comFixo ? 1 : 0;
    final vezes = m[i + 1]!.isEmpty ? 1 : int.parse(m[i + 1]!);
    final lados = int.parse(m[i + 2]!);
    if (vezes < 1 || lados < 1) {
      throw FormatException('Fórmula de dados inválida', m[0]);
    }
    final ajuste = m[i + 4] == null
        ? 0
        : int.parse(m[i + 4]!) * (m[i + 3] == '-' ? -1 : 1);
    return Formula(
      fixo: comFixo ? int.parse(m[1] ?? '0') : 0,
      vezes: vezes,
      lados: lados,
      ajuste: ajuste,
      multiplicador: int.parse((m[i + 5] ?? '1').replaceAll('.', '')),
    );
  }

  /// Tem dado a rolar (não é só um número).
  bool get temDado => vezes > 0;

  /// Total com os dados já rolados ([dados] é a soma deles).
  int totalCom(int dados) => (fixo + dados + ajuste) * multiplicador;

  /// Rola com [dados].
  int rolar(DiceRoller dados) =>
      totalCom(temDado ? dados.rollDice(vezes, lados) : 0);

  int get minimo => totalCom(vezes);

  int get maximo => totalCom(vezes * lados);

  @override
  String toString() {
    if (!temDado) return '${fixo * multiplicador}';
    final b = StringBuffer();
    if (fixo != 0) b.write('$fixo+');
    b.write('${vezes}d$lados');
    if (ajuste != 0) b.write(ajuste > 0 ? '+$ajuste' : '$ajuste');
    if (multiplicador != 1) b.write('x$multiplicador');
    return b.toString();
  }

  @override
  bool operator ==(Object other) =>
      other is Formula &&
      other.fixo == fixo &&
      other.vezes == vezes &&
      other.lados == lados &&
      other.ajuste == ajuste &&
      other.multiplicador == multiplicador;

  @override
  int get hashCode => Object.hash(fixo, vezes, lados, ajuste, multiplicador);
}
