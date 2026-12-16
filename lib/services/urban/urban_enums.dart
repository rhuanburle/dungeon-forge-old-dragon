// services/urban/urban_enums.dart
//
// Parâmetros dos geradores urbanos, com rótulos para listas na interface.

import '../../tables/urban/localidade_tables.dart';

/// Tipo de grupo urbano a gerar (Guia Urbano pp. 88–95).
enum TipoLocalidade {
  /// Sorteia o grupo pequeno com 1d10 (p. 93).
  pequenaAleatoria('Grupo urbano pequeno (aleatório)'),
  assentamento('Assentamento'),
  povoado('Povoado'),
  aldeia('Aldeia'),
  vila('Vila'),

  /// Gotejamento de Dados (pp. 88–93).
  cidade('Cidade ou Metrópole');

  const TipoLocalidade(this.rotulo);
  final String rotulo;
}

/// Status de um distrito, de 1 a 5 (Guia Urbano pp. 11–12).
enum StatusDistrito {
  status1(1),
  status2(2),
  status3(3),
  status4(4),
  status5(5);

  const StatusDistrito(this.valor);
  final int valor;

  /// Ex.: "Status 3 – Distrito Comum".
  String get rotulo => 'Status $valor – ${statusDistrito[valor]}';

  static StatusDistrito deValor(int valor) =>
      StatusDistrito.values.firstWhere((s) => s.valor == valor);
}

/// Período do trajeto para os Eventos Urbanos (pp. 58–67).
enum PeriodoDoDia {
  dia('Dia'),
  noite('Noite');

  const PeriodoDoDia(this.rotulo);
  final String rotulo;
}

/// Nível da água nas galerias de esgoto (pp. 49–50).
enum NivelDaAgua {
  seco('Seco'),
  tibia('Tíbia'),
  cintura('Cintura'),
  pescoco('Pescoço'),
  enxurrada('Enxurrada');

  const NivelDaAgua(this.rotulo);
  final String rotulo;

  /// Um nível acima (no máximo Enxurrada).
  NivelDaAgua get acima =>
      this == enxurrada ? enxurrada : NivelDaAgua.values[index + 1];

  /// Um nível abaixo (no mínimo Seco).
  NivelDaAgua get abaixo => this == seco ? seco : NivelDaAgua.values[index - 1];
}

/// Nível médio do grupo para a Tabela 2.15 Encontros no Esgoto (p. 53).
enum NivelDoGrupo {
  iniciante('Iniciantes (1º e 2º nível)'),
  heroico('Heroicos (3º a 5º nível)'),
  avancado('Avançado (6º nível ou maior)');

  const NivelDoGrupo(this.rotulo);
  final String rotulo;
}

/// Dificuldade dos encontros no esgoto: define o dado jogado na
/// Tabela 2.15 (p. 53).
enum DificuldadeEncontro {
  facil('Fácil (1d6)', 6),
  mediano('Mediano (1d10)', 10),
  desafiador('Desafiador (1d12)', 12);

  const DificuldadeEncontro(this.rotulo, this.lados);
  final String rotulo;
  final int lados;
}

/// Coluna da Tabela 2.7 Quadro de Anúncios & Serviços (pp. 31–33).
enum ColunaQuadroAnuncios {
  servicosOferecidos(1, 'Serviços oferecidos'),
  propostasDeEmprego(2, 'Propostas de emprego'),
  decretosLocais(3, 'Decretos locais'),
  procuraSe(4, 'Procura-se');

  const ColunaQuadroAnuncios(this.numero, this.rotulo);
  final int numero;
  final String rotulo;
}
