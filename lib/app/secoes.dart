/// As seções do app, cada uma com seu caminho na barra de endereço.
enum Secao {
  masmorras('/masmorras', 'Masmorras', 'Salas, ocupantes e tesouros'),
  encontros('/encontros', 'Encontros', 'Quem cruza o caminho do grupo'),
  ermos('/ermos', 'Ermos', 'Hexágonos, descobertas e perigos'),
  urbano('/cidades', 'Cidades', 'Ruas, rumores e construções'),
  mesa('/mesa', 'Mesa', 'NPCs, críticos, fugas e XP'),
  solo('/solo', 'Solo Dragon', 'Masmorras para um jogador só'),
  salvos('/salvos', 'Salvos', 'O que você guardou');

  final String caminho;
  final String titulo;
  final String resumo;

  const Secao(this.caminho, this.titulo, this.resumo);

  static Secao porCaminho(String? caminho) {
    // Ignora query string (?fbclid=...) e barra no fim.
    var p = Uri.tryParse(caminho ?? '')?.path ?? '';
    if (p.length > 1 && p.endsWith('/')) p = p.substring(0, p.length - 1);
    if (p == '/urbano') return Secao.urbano;
    for (final s in Secao.values) {
      if (s.caminho == p) return s;
    }
    return Secao.masmorras;
  }
}
