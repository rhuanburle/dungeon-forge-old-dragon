/// Ilustrações em nanquim usadas no app.
class Ilustracoes {
  Ilustracoes._();

  static const _base = 'assets/images/ilustracoes';

  static const capaMasmorras = '$_base/capa-masmorras.webp';
  static const capaEncontros = '$_base/capa-encontros.webp';
  static const capaErmos = '$_base/capa-ermos.webp';
  static const capaSolo = '$_base/capa-solo.webp';
  static const capaUrbano = '$_base/capa-urbano.webp';
  static const capaSalvos = '$_base/capa-salvos.webp';

  static const salaArmadilha = '$_base/sala-armadilha.webp';
  static const salaTesouro = '$_base/sala-tesouro.webp';
  static const salaCovil = '$_base/sala-covil.webp';
  static const salaVazia = '$_base/sala-vazia.webp';

  static const dados = '$_base/dados.webp';
  static const icone = '$_base/icone.webp';

  /// Vinheta de terreno pelo nome do arquivo: geleiras, pantanos, florestas,
  /// planicies, desertos, colinas, montanhas, oceanos, subterraneo.
  static String terreno(String nome) => '$_base/terreno-$nome.webp';
}
