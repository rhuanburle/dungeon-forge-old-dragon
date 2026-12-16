/// As seções do app, cada uma com seu caminho na barra de endereço.
enum Secao {
  masmorras('/masmorras', 'Masmorras', 'Salas, ocupantes e tesouros'),
  encontros('/encontros', 'Encontros', 'Quem cruza o caminho do grupo'),
  ermos('/ermos', 'Ermos', 'Hexágonos, descobertas e perigos'),
  urbano('/cidades', 'Cidades', 'Ruas, rumores e construções'),
  solo('/solo', 'Solo Dragon', 'Masmorras para um jogador só'),
  salvos('/salvos', 'Salvos', 'O que você guardou');

  final String caminho;
  final String titulo;
  final String resumo;

  const Secao(this.caminho, this.titulo, this.resumo);

  static Secao porCaminho(String? caminho) {
    for (final s in Secao.values) {
      if (s.caminho == caminho) return s;
    }
    return Secao.masmorras;
  }
}
