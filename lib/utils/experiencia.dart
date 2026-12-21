// utils/experiencia.dart

/// Tabela 9.4 – Experiência por Dado de Vida (OD2 Livro I, p. 150): XP
/// base e bônus por habilidade especial, de menos de 1 DV (índice 0) a
/// 10 DV.
const List<int> _base = [5, 15, 35, 75, 125, 175, 270, 420, 650, 925, 1250];
const List<int> _bonus = [5, 10, 15, 20, 25, 30, 35, 40, 45, 50, 75];

/// XP de um monstro de [dv] dados de vida (0 = menos de 1 DV) com
/// [habilidades] especiais. Acima de 10 DV, cada DV a mais soma 350 e o
/// bônus por habilidade fica em 75 (LB1 p. 150).
int xpDoMonstro(int dv, {int habilidades = 0}) {
  if (dv < 0) throw ArgumentError.value(dv, 'dv', 'não pode ser negativo');
  if (habilidades < 0) {
    throw ArgumentError.value(habilidades, 'habilidades', 'negativo');
  }
  final linha = dv > 10 ? 10 : dv;
  final acima = dv > 10 ? (dv - 10) * 350 : 0;
  return _base[linha] + acima + habilidades * _bonus[linha];
}

/// XP de um personagem do Mestre: o nível vale como DV, e lançar magias,
/// divinas ou arcanas, conta como uma habilidade especial (LB1 p. 150).
int xpDoPersonagem(
  int nivel, {
  bool conjuraMagias = false,
  int habilidades = 0,
}) {
  if (nivel < 1) throw ArgumentError.value(nivel, 'nivel', 'a partir de 1');
  return xpDoMonstro(nivel, habilidades: habilidades + (conjuraMagias ? 1 : 0));
}
