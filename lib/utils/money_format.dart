// utils/money_format.dart

/// Número inteiro com ponto de milhar, como no livro ("1.000", "15.000").
String formatMilhar(int value) {
  final negative = value < 0;
  final digits = value.abs().toString();
  final buffer = StringBuffer();
  for (int i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) buffer.write('.');
    buffer.write(digits[i]);
  }
  return negative ? '-$buffer' : buffer.toString();
}

/// Formata um valor em peças de ouro no padrão do livro:
/// milhar com ponto e decimais com vírgula ("1.000 PO", "187,5 PO").
String formatPo(double value) {
  final whole = value.truncate();
  final cents = ((value - whole) * 100).round();
  final buffer = StringBuffer(formatMilhar(whole));
  if (cents > 0) {
    var decimals = cents.toString().padLeft(2, '0');
    if (decimals.endsWith('0')) decimals = decimals.substring(0, 1);
    buffer.write(',$decimals');
  }
  return '$buffer PO';
}

/// Valor de moedas com a unidade, ex.: "6.000 PP".
String formatMoedas(int value, String unidade) =>
    '${formatMilhar(value)} $unidade';

/// Valor em peças de cobre escrito nas três moedas, da maior para a menor
/// (1 PO = 10 PP = 100 PC): 750 → "7 PO e 5 PP", 5 → "5 PC".
String formatarPc(int pc) {
  if (pc == 0) return '0 PC';
  final partes = [
    if (pc >= 100) '${formatMilhar(pc ~/ 100)} PO',
    if (pc % 100 >= 10) '${pc % 100 ~/ 10} PP',
    if (pc % 10 > 0) '${pc % 10} PC',
  ];
  if (partes.length == 1) return partes.first;
  return '${partes.sublist(0, partes.length - 1).join(', ')} e ${partes.last}';
}
