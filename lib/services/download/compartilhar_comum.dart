/// Como o arquivo saiu do app.
enum Entrega {
  /// Desceu como download.
  baixado,

  /// Foi pela folha de compartilhar do sistema (Arquivos, AirDrop, e-mail).
  compartilhado,

  /// O jogador fechou a folha de compartilhar sem escolher nada.
  cancelado,

  /// O navegador só abre a folha logo depois de um toque, e gerar o arquivo
  /// demorou demais: é preciso tocar de novo.
  pedeOutroToque,
}
