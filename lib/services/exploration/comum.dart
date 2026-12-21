import '../../utils/dice_roller.dart';
import '../../utils/formula.dart';

/// Troca cada fórmula de dados do texto ("1d4+1", "2d6") pelo total.
String trocarFormulas(String text, DiceRoller dados) =>
    Formula.trocarNoTexto(text, (f) => '${f.rolar(dados)}');

/// Converte uma rolagem de 1d6 no índice da linha (0-5).
int linhaDoD6(int roll) => (roll.clamp(1, 6)) - 1;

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
