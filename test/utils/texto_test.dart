import 'package:dungeon_forge/utils/texto.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('1 puxa o substantivo para o singular', () {
    expect(ajustarTexto('Obra terminará em 1 anos'), 'Obra terminará em 1 ano');
    expect(
      ajustarTexto('4 andares + 1 subterrâneos'),
      '4 andares + 1 subterrâneo',
    );
    expect(ajustarTexto('Masmorra de 1 andares'), 'Masmorra de 1 andar');
    expect(ajustarTexto('1 Relíquias (tabela 4.6)'), '1 Relíquia (tabela 4.6)');
    expect(ajustarTexto('Tem 1 rumores'), 'Tem 1 rumor');
    expect(ajustarTexto('1 homens'), '1 homem');
    expect(ajustarTexto('1 dragões'), '1 dragão');
  });

  test('o resto fica como está', () {
    for (final t in [
      '1d6 anos',
      '21 anos',
      '2 andares',
      '1 em 1d6',
      '1 dos ocupantes',
      '1-2 chances em 1d6',
      'Reticências...',
    ]) {
      expect(ajustarTexto(t), t);
    }
  });

  test('palavra com acento depois do s não é cortada', () {
    // O \b do Dart só conhece letras ASCII: "missão" era lido como
    // "miss" + "ão" e saía "misão".
    for (final t in ['1 missão', '1 utensílio', '1 cortesã', '1 passagem']) {
      expect(ajustarTexto(t), t);
    }
    expect(ajustarTexto('1 missões'), '1 missão');
  });

  test('ponto duplo vira um só', () {
    expect(ajustarTexto('Abandonado.. Encontro'), 'Abandonado. Encontro');
  });
}
