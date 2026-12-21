import '../../utils/dice_roller.dart';
import '../../utils/formula.dart';

/// Troca cada fórmula de dados do texto ("1d4+1", "2d6") pelo total.
String trocarFormulas(String text, DiceRoller dados) =>
    Formula.trocarNoTexto(text, (f) => '${f.rolar(dados)}');

/// Converte uma rolagem de 1d6 no índice da linha (0-5).
int linhaDoD6(int roll) {
  if (roll < 1 || roll > 6) throw foraDaTabela(roll, 6);
  return roll - 1;
}

/// A linha da tabela que a rolagem indica (1 é a primeira linha).
T linhaDaTabela<T>(List<T> tabela, int roll) {
  if (roll < 1 || roll > tabela.length) {
    throw foraDaTabela(roll, tabela.length);
  }
  return tabela[roll - 1];
}

/// Rolagem que não existe na tabela: erro de quem chamou, e não a primeira
/// linha em silêncio.
RangeError foraDaTabela(int roll, int linhas) =>
    RangeError.range(roll, 1, linhas, 'roll');

/// "1 sala", "3 salas".
String quantidade(int n, String singular, String plural) =>
    '${milhar(n)} ${n == 1 ? singular : plural}';

/// Número com separador de milhar, como no livro ("2.000 habitantes").
String milhar(int n) {
  final digitos = n.abs().toString();
  final buf = StringBuffer(n < 0 ? '-' : '');
  for (var i = 0; i < digitos.length; i++) {
    if (i > 0 && (digitos.length - i) % 3 == 0) buf.write('.');
    buf.write(digitos[i]);
  }
  return buf.toString();
}
