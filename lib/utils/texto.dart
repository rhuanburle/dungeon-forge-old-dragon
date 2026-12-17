/// Acertos finais em textos montados a partir das tabelas.
///
/// As tabelas trazem o plural fixo ("1d6 anos"), então quando o dado dá 1
/// a frase sai "1 anos". Aqui o número 1 puxa o substantivo para o singular,
/// e pontos duplicados de frases emendadas viram um só.
String ajustarTexto(String texto) {
  var t = texto.replaceAllMapped(
    // Fim de palavra escrito à mão: o \b do Dart só conhece letras ASCII
    // e cortava "missão" em "miss|ão".
    RegExp(r'(^|[\s(:])1 ([A-Za-zÀ-ÿ]+s)(?![A-Za-zÀ-ÿ])'),
    (m) => '${m[1]}1 ${_singular(m[2]!)}',
  );
  t = t.replaceAll(RegExp(r'(?<!\.)\.\.(?!\.)'), '.');
  return t;
}

String _singular(String palavra) {
  final p = palavra;
  final baixa = p.toLowerCase();
  if (p.length < 3 || _naoMudam.contains(baixa)) return p;
  if (baixa.endsWith('ões') || baixa.endsWith('ães')) {
    return '${p.substring(0, p.length - 3)}ão';
  }
  if (baixa.endsWith('ãos')) return p.substring(0, p.length - 1);
  if (RegExp(r'[aeiou]res$').hasMatch(baixa) ||
      baixa.endsWith('zes') ||
      baixa.endsWith('ses')) {
    return p.substring(0, p.length - 2);
  }
  if (baixa.endsWith('ns')) return '${p.substring(0, p.length - 2)}m';
  if (baixa.endsWith('is') || baixa.endsWith('us') || baixa.endsWith('ês')) {
    return p;
  }
  return p.substring(0, p.length - 1);
}

const _naoMudam = {
  'dos',
  'das',
  'os',
  'as',
  'deles',
  'delas',
  'destes',
  'destas',
  'desses',
  'dessas',
  'mais',
  'menos',
  'pés',
  'vs',
};
