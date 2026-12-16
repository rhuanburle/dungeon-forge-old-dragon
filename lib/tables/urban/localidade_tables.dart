// tables/urban/localidade_tables.dart
//
// Tabelas de criação de grupos urbanos do OD2 Guia de Campanha Urbana:
// Status dos distritos, Atividade Econômica, Gotejamento de Dados
// (cidades e metrópoles) e Dados & Tabelas (grupos urbanos pequenos).

import 'tabela_urbana.dart';

/// Descrições dos cinco valores de Status de um distrito,
/// Guia Urbano pp. 11–12 (seção "Status", subseção "Descrições").
const Map<int, String> statusDistrito = {
  1: 'Imundície e Perigo',
  2: 'Distrito Sombrio',
  3: 'Distrito Comum',
  4: 'Área Respeitável',
  5: 'Distrito Nobre',
};

/// Texto descritivo de cada Status, Guia Urbano pp. 11–12.
const Map<int, String> descricaoStatusDistrito = {
  1:
      'As ruas fedem a urina e lixo acumulado, despejado diretamente das '
      'janelas das casas. As construções estão podres, cheias de rachaduras '
      'e janelas tapadas por tábuas quebradas. O calçamento é inexistente ou '
      'tomado por lama e detritos. Passam figuras esfarrapadas, rostos '
      'marcados pela fome e violência, sempre atentos às presas fáceis. É '
      'uma zona em que a cidade já desistiu, onde gangues de marginais fazem '
      'a lei.',
  2:
      'As ruas são estreitas e mal iluminadas, com becos cheios de lixo e '
      'prédios velhos e inclinados uns contra os outros. O calçamento existe, '
      'mas é irregular, com pedras soltas e buracos cheios de água. Quem '
      'circula por aqui veste roupas puídas, com marcas de trabalho duro ou '
      'de uma vida de pequenos crimes. O perigo está sempre à espreita, com '
      'ladrões, batedores de carteira e vigaristas misturados à multidão.',
  3:
      'As construções são simples, feitas de pedra ou madeira, desgastadas '
      'pelo tempo, mas ainda firmes. A pavimentação é irregular, com alguns '
      'trechos cobertos de pedras e outros apenas de terra batida. A sujeira '
      'é visível em cantos e becos, mas não domina a paisagem. As pessoas que '
      'transitam aqui são trabalhadores, mercadores e viajantes, usando '
      'roupas modestas, mas limpas quando possível. O ambiente é movimentado, '
      'com uma sensação de normalidade, ainda que pequenos problemas urbanos '
      'surjam a todo instante.',
  4:
      'As ruas são largas, pavimentadas com pedras bem encaixadas e '
      'relativamente limpas. Casas e prédios mostram sinais de manutenção '
      'constante: janelas envidraçadas, fachadas pintadas e telhados bem '
      'cuidados. A presença de guardas é ocasional, mas suficiente para '
      'manter ordem. Os habitantes e transeuntes vestem roupas bem-feitas, de '
      'tecidos simples, mas em bom estado, emanando prosperidade. A atmosfera '
      'é organizada, transmitindo segurança e confiança a quem passa por aqui.',
  5:
      'Este é o coração da riqueza e do prestígio urbano. As ruas são '
      'impecavelmente pavimentadas com pedras polidas, limpas por '
      'trabalhadores que mantêm a ordem diariamente. Os prédios são '
      'magníficos: palacetes de pedra clara, mansões de madeira entalhada e '
      'construções com vitrais coloridos que brilham à luz. Pessoas '
      'bem-vestidas circulam com confiança — nobres em mantos caros, '
      'mercadores com roupas refinadas e servos carregando mercadorias para '
      'seus senhores. Guardas vigiam cada esquina, garantindo que nenhum '
      'traço de desordem perturbe a aparência perfeita deste distrito.',
};

/// Faixas de habitantes de cada tipo de grupo urbano, Guia Urbano pp. 8–10.
const Map<String, String> habitantesPorGrupo = {
  'Assentamento': '10 a 60 habitantes',
  'Povoado': '10 a 200 habitantes',
  'Aldeia': '200 a 500 habitantes',
  'Vila': '500 a 1.000 habitantes',
  'Cidade': '1.000 a 30.000 habitantes',
  'Metrópole': 'mais de 10.000 habitantes',
};

/// Uma coluna da Tabela 1.1: atividade, descrição, grupos urbanos em que
/// está disponível e as seis especialidades (1d6).
class AtividadeEconomicaInfo {
  final String nome;
  final String descricao;
  final List<String> disponivelEm;
  final TabelaUrbana<String> especialidades;

  const AtividadeEconomicaInfo({
    required this.nome,
    required this.descricao,
    required this.disponivelEm,
    required this.especialidades,
  });
}

/// Tabela 1.1 Atividade Econômica — Atividade Extrativista (1d6),
/// Guia Urbano p. 13.
const atividadeExtrativista = AtividadeEconomicaInfo(
  nome: 'Extrativista',
  descricao: 'Ligada à retirada e obtenção direta de recursos da natureza.',
  disponivelEm: ['Assentamentos', 'Povoados', 'Aldeias', 'Vilas'],
  especialidades: TabelaUrbana(
    nome: 'Tabela 1.1 Atividade Econômica (Extrativista)',
    pagina: 13,
    dado: '1d6',
    faixas: [
      FaixaUrbana.unico(
        1,
        'Mineração (ferro, cobre, ouro, prata, pedras preciosas)',
      ),
      FaixaUrbana.unico(2, 'Pedreiras (rochas para construções)'),
      FaixaUrbana.unico(3, 'Madeireiras e carpintaria de base'),
      FaixaUrbana.unico(4, 'Pesca (fluvial e marítima)'),
      FaixaUrbana.unico(5, 'Mel, cera, ervas medicinais e plantas raras'),
      FaixaUrbana.unico(6, 'Caça/Pesca para produção de peles e couro'),
    ],
  ),
);

/// Tabela 1.1 Atividade Econômica — Atividade Agrícola (1d6),
/// Guia Urbano p. 13.
const atividadeAgricola = AtividadeEconomicaInfo(
  nome: 'Agrícola',
  descricao:
      'Ligada ao cultivo, criação de animais e transformação básica de '
      'alimentos',
  disponivelEm: ['Assentamentos', 'Povoados', 'Aldeias', 'Vilas', 'Cidades'],
  especialidades: TabelaUrbana(
    nome: 'Tabela 1.1 Atividade Econômica (Agrícola)',
    pagina: 13,
    dado: '1d6',
    faixas: [
      FaixaUrbana.unico(1, 'Agricultura (grãos, legumes, frutas)'),
      FaixaUrbana.unico(2, 'Pecuária (gado, cavalos, cabras, ovelhas)'),
      FaixaUrbana.unico(
        3,
        'Pesca (peixes, frutos do mar e culturas aquáticas)',
      ),
      FaixaUrbana.unico(4, 'Culturas exóticas (fumo, cânhamo, café)'),
      FaixaUrbana.unico(5, 'Viticultura (uvas e vinho)'),
      FaixaUrbana.unico(6, 'Moagem de grãos (moinhos)'),
    ],
  ),
);

/// Tabela 1.1 Atividade Econômica — Atividade Manufatura (1d6),
/// Guia Urbano p. 13. Também é a coluna "Manufatura" da
/// Tabela 5.1 Especialidade, p. 91.
const atividadeManufatura = AtividadeEconomicaInfo(
  nome: 'Manufatura',
  descricao: 'Transformação de matérias-primas em bens de maior valor.',
  disponivelEm: ['Aldeias', 'Vilas', 'Cidades'],
  especialidades: TabelaUrbana(
    nome: 'Tabela 1.1 Atividade Econômica (Manufatura)',
    pagina: 13,
    dado: '1d6',
    faixas: [
      FaixaUrbana.unico(1, 'Metalurgia (armas, ferramentas, armaduras)'),
      FaixaUrbana.unico(2, 'Curtumes (couro)'),
      FaixaUrbana.unico(3, 'Tecelagem (tecidos de lã, linho e seda)'),
      FaixaUrbana.unico(4, 'Cerâmica e olaria'),
      FaixaUrbana.unico(5, 'Vidrarias'),
      FaixaUrbana.unico(6, 'Joalheria e ourivesaria'),
    ],
  ),
);

/// Tabela 1.1 Atividade Econômica — Atividade Serviços (1d6),
/// Guia Urbano p. 13. Também é a coluna "Serviços" da
/// Tabela 5.1 Especialidade, p. 91.
const atividadeServicos = AtividadeEconomicaInfo(
  nome: 'Serviços',
  descricao: 'Circulação de bens, hospitalidade e administrações.',
  disponivelEm: ['Cidades', 'Metrópoles'],
  especialidades: TabelaUrbana(
    nome: 'Tabela 1.1 Atividade Econômica (Serviços)',
    pagina: 13,
    dado: '1d6',
    faixas: [
      FaixaUrbana.unico(1, 'Centro Universitário'),
      FaixaUrbana.unico(2, 'Centro Peregrino e Religioso'),
      FaixaUrbana.unico(
        3,
        'Atividades Militares (sede de esquadra, exército, etc.)',
      ),
      FaixaUrbana.unico(4, 'Atividades Administrativas (governo)'),
      FaixaUrbana.unico(
        5,
        'Atividades Comerciais (entreposto, porto, estocagem)',
      ),
      FaixaUrbana.unico(
        6,
        'Atividades Financeiras (bancos, pregões e cunhagem)',
      ),
    ],
  ),
);

/// As quatro colunas da Tabela 1.1 Atividade Econômica, Guia Urbano p. 13.
const List<AtividadeEconomicaInfo> tabelaAtividadeEconomica = [
  atividadeExtrativista,
  atividadeAgricola,
  atividadeManufatura,
  atividadeServicos,
];

// ---------------------------------------------------------------------------
// Gotejamento de Dados (Cidades e Metrópoles), Guia Urbano pp. 88–93
// ---------------------------------------------------------------------------

/// Passo 4 — Habitantes: multiplicador da soma dos dados 1, 2 e 3 (+1) de
/// acordo com a quantidade de dados com resultado 6, Guia Urbano pp. 89–90.
/// Com 7 resultados 6 o livro não define um multiplicador ("vá jogar na
/// loteria"), por isso a chave 7 não existe.
const Map<int, int> multiplicadorHabitantesPorSeis = {
  0: 2000,
  1: 5000,
  2: 10000,
  3: 20000,
  4: 30000,
  5: 50000,
  6: 100,
};

/// Passo 7 — Tema do Distrito, Guia Urbano pp. 90–91. Os demais distritos
/// são mistos, com residências e comércios intercalados.
const Map<int, String> temaDistritoPorStatus = {
  5: 'Distrito do Castelo ou Distrito da Sede do Governo Local',
  3: 'Distrito do Mercado',
  1: 'Distrito Residencial Pobre',
};

/// Tema dos distritos sem tema definido no Passo 7, Guia Urbano p. 91.
const String temaDistritoMisto =
    'Misto, com residências e comércios intercalados';

/// Passo 8 — Economia: o dado diferente determina a Atividade Econômica,
/// Guia Urbano p. 91.
const economiaGotejamento = TabelaUrbana<String>(
  nome: 'Gotejamento de Dados, Passo 8 — Economia',
  pagina: 91,
  dado: '1d6',
  faixas: [
    FaixaUrbana.unico(1, 'Agrícola'),
    FaixaUrbana(2, 3, 'Manufatura'),
    FaixaUrbana(4, 6, 'Serviços'),
  ],
);

/// Tabela 5.1 Especialidade (Agrícola, Manufatura, Serviços),
/// Guia Urbano p. 91. Indexada pelo nome da atividade.
const Map<String, TabelaUrbana<String>> tabelaEspecialidadeCidade = {
  'Agrícola': TabelaUrbana(
    nome: 'Tabela 5.1 Especialidade (Agrícola)',
    pagina: 91,
    dado: '1d6',
    faixas: [
      FaixaUrbana.unico(1, 'Agricultura (grãos, legumes, frutas)'),
      FaixaUrbana.unico(2, 'Pecuária (gado, cavalos, cabras, ovelhas)'),
      FaixaUrbana.unico(
        3,
        'Pesca (peixes, frutos do mar e culturas aquáticas)',
      ),
      FaixaUrbana.unico(4, 'Culturas exóticas (fumo, cânhamo, café)'),
      FaixaUrbana.unico(5, 'Viticultura (uvas e vinho)'),
      FaixaUrbana.unico(6, 'Moagem de grãos (moinhos)'),
    ],
  ),
  'Manufatura': TabelaUrbana(
    nome: 'Tabela 5.1 Especialidade (Manufatura)',
    pagina: 91,
    dado: '1d6',
    faixas: [
      FaixaUrbana.unico(1, 'Metalurgia (armas, ferramentas, armaduras)'),
      FaixaUrbana.unico(2, 'Curtumes (couro)'),
      FaixaUrbana.unico(3, 'Tecelagem (tecidos de lã, linho e seda)'),
      FaixaUrbana.unico(4, 'Cerâmica e olaria'),
      FaixaUrbana.unico(5, 'Vidrarias'),
      FaixaUrbana.unico(6, 'Joalheria e ourivesaria'),
    ],
  ),
  'Serviços': TabelaUrbana(
    nome: 'Tabela 5.1 Especialidade (Serviços)',
    pagina: 91,
    dado: '1d6',
    faixas: [
      FaixaUrbana.unico(1, 'Centro Universitário'),
      FaixaUrbana.unico(2, 'Centro Peregrino e Religioso'),
      FaixaUrbana.unico(
        3,
        'Atividades Militares (sede de esquadra, exército, etc.)',
      ),
      FaixaUrbana.unico(4, 'Atividades Administrativas (governo)'),
      FaixaUrbana.unico(
        5,
        'Atividades Comerciais (entreposto, porto, estocagem)',
      ),
      FaixaUrbana.unico(
        6,
        'Atividades Financeiras (bancos, pregões e cunhagem)',
      ),
    ],
  ),
};

/// Passo 9 — Alinhamento do Governo: valor que mais se repete nos dados,
/// Guia Urbano p. 92.
const alinhamentoGotejamento = TabelaUrbana<String>(
  nome: 'Gotejamento de Dados, Passo 9 — Alinhamento do Governo',
  pagina: 92,
  dado: '1d6',
  faixas: [
    FaixaUrbana(1, 2, 'Caótico'),
    FaixaUrbana(3, 4, 'Neutro'),
    FaixaUrbana(5, 6, 'Ordeiro'),
  ],
);

/// Governo típico de cada Estatuto Político, Guia Urbano pp. 13–14.
const Map<String, String> governoPorEstatuto = {
  'Comuna': 'Conselho ou Líder eleito',
  'Domínio':
      'Cidades por Duque/Duquesa; Metrópoles são alçadas à categoria de '
      'Capital, sendo governada por um Rei ou Imperador',
  'Burgo': 'Burgomestre, Prefeito ou Conselho',
  'Cidade Livre': 'Líder Eleito ou Nobre Local',
  'Cidade-Estado': 'Nobreza Local',
};

/// Governo típico de uma cidade do Gotejamento (pp. 13–14): no Domínio, a
/// Cidade é governada por um Duque ou Duquesa e a Metrópole vira capital,
/// com Rei ou Imperador (p. 14).
String governoTipicoDaCidade(String estatuto, String tipo) {
  if (estatuto != 'Domínio') return governoPorEstatuto[estatuto]!;
  return switch (tipo) {
    'Cidade' => 'Duque ou Duquesa',
    'Metrópole' => 'Rei ou Imperador; a metrópole é a capital',
    _ =>
      'Duque ou Duquesa; se for metrópole, é a capital, com Rei ou '
          'Imperador',
  };
}

// ---------------------------------------------------------------------------
// Dados & Tabelas (Grupos Urbanos Pequenos), Guia Urbano pp. 93–95
// ---------------------------------------------------------------------------

/// Grupo Urbano Pequeno aleatório (1d10), Guia Urbano p. 93.
const grupoUrbanoPequeno = TabelaUrbana<String>(
  nome: 'Grupo Urbano Pequeno',
  pagina: 93,
  dado: '1d10',
  faixas: [
    FaixaUrbana(1, 4, 'Assentamento'),
    FaixaUrbana(5, 7, 'Povoado'),
    FaixaUrbana(8, 9, 'Aldeia'),
    FaixaUrbana.unico(10, 'Vila'),
  ],
);

/// Uma linha (1d6) das Tabelas 5.2 a 5.5. Cada coluna é jogada
/// separadamente; [populacao] é a fórmula impressa (ex.: "10+1d10").
class LinhaGrupoPequeno {
  final String populacao;
  final String atividade;
  final String especialidadeExtrativista;
  final String especialidadeAgricola;

  /// Nulo nas tabelas sem a coluna Manufatura (Assentamentos e Povoado).
  final String? especialidadeManufatura;
  final String governo;
  final String alinhamento;

  const LinhaGrupoPequeno({
    required this.populacao,
    required this.atividade,
    required this.especialidadeExtrativista,
    required this.especialidadeAgricola,
    this.especialidadeManufatura,
    required this.governo,
    required this.alinhamento,
  });

  /// Especialidade da coluna correspondente à [atividade] sorteada.
  String? especialidadePara(String atividade) => switch (atividade) {
    'Extrativista' => especialidadeExtrativista,
    'Agrícola' => especialidadeAgricola,
    'Manufatura' => especialidadeManufatura,
    _ => null,
  };
}

/// Tabela 5.2 Assentamentos, Guia Urbano p. 94.
const tabelaAssentamentos = TabelaUrbana<LinhaGrupoPequeno>(
  nome: 'Tabela 5.2 Assentamentos',
  pagina: 94,
  dado: '1d6',
  faixas: [
    FaixaUrbana.unico(
      1,
      LinhaGrupoPequeno(
        populacao: '10+1d10',
        atividade: 'Extrativista',
        especialidadeExtrativista:
            'Mineração (ferro, cobre, ouro, prata, pedras preciosas)',
        especialidadeAgricola: 'Agricultura (grãos, legumes, frutas)',
        governo: 'Comuna/Conselho',
        alinhamento: 'Ordeiro',
      ),
    ),
    FaixaUrbana.unico(
      2,
      LinhaGrupoPequeno(
        populacao: '20+1d10',
        atividade: 'Extrativista',
        especialidadeExtrativista: 'Pedreiras (rochas para construções)',
        especialidadeAgricola: 'Pecuária (gado, cavalo, cabra, ovelha)',
        governo: 'Comuna/Conselho',
        alinhamento: 'Ordeiro',
      ),
    ),
    FaixaUrbana.unico(
      3,
      LinhaGrupoPequeno(
        populacao: '30+1d10',
        atividade: 'Extrativista',
        especialidadeExtrativista: 'Madeireiras e carpintaria de base',
        especialidadeAgricola:
            'Pesca (peixes, frutos do mar e culturas aquáticas)',
        governo: 'Comuna/Conselho',
        alinhamento: 'Neutro',
      ),
    ),
    FaixaUrbana.unico(
      4,
      LinhaGrupoPequeno(
        populacao: '40+1d10',
        atividade: 'Extrativista',
        especialidadeExtrativista: 'Salinas Pesca (fluvial e marítima)',
        especialidadeAgricola: 'Cultura exótica (fumo, cânhamo, café)',
        governo: 'Comuna/Líder Escolhido',
        alinhamento: 'Neutro',
      ),
    ),
    FaixaUrbana.unico(
      5,
      LinhaGrupoPequeno(
        populacao: '50+1d10',
        atividade: 'Agrícola',
        especialidadeExtrativista:
            'Mel, cera, ervas medicinais e plantas raras',
        especialidadeAgricola: 'Viticultura (uvas e vinho)',
        governo: 'Comuna/Líder Escolhido',
        alinhamento: 'Caótico',
      ),
    ),
    FaixaUrbana.unico(
      6,
      LinhaGrupoPequeno(
        populacao: '60+1d10',
        atividade: 'Agrícola',
        especialidadeExtrativista: 'Caça/Pesca para produção de peles e couro',
        especialidadeAgricola: 'Moagem de grãos (moinhos)',
        governo: 'Comuna/Líder Escolhido',
        alinhamento: 'Caótico',
      ),
    ),
  ],
);

/// Tabela 5.3 Povoado, Guia Urbano p. 94.
const tabelaPovoado = TabelaUrbana<LinhaGrupoPequeno>(
  nome: 'Tabela 5.3 Povoado',
  pagina: 94,
  dado: '1d6',
  faixas: [
    FaixaUrbana.unico(
      1,
      LinhaGrupoPequeno(
        populacao: '10+1d100',
        atividade: 'Extrativista',
        especialidadeExtrativista:
            'Mineração (ferro, cobre, ouro, prata, pedras preciosas)',
        especialidadeAgricola: 'Agricultura (grãos, legumes, frutas)',
        governo: 'Comuna/Conselho',
        alinhamento: 'Ordeiro',
      ),
    ),
    FaixaUrbana.unico(
      2,
      LinhaGrupoPequeno(
        populacao: '50+1d100',
        atividade: 'Extrativista',
        especialidadeExtrativista: 'Pedreiras (rochas para construções)',
        especialidadeAgricola: 'Pecuária (gado, cavalo, cabra, ovelha)',
        governo: 'Comuna/Conselho',
        alinhamento: 'Ordeiro',
      ),
    ),
    FaixaUrbana.unico(
      3,
      LinhaGrupoPequeno(
        populacao: '100+1d20',
        atividade: 'Agrícola',
        especialidadeExtrativista: 'Madeireiras e carpintaria de base',
        especialidadeAgricola:
            'Pesca (peixes, frutos do mar e culturas aquáticas)',
        governo: 'Comuna/Conselho',
        alinhamento: 'Neutro',
      ),
    ),
    FaixaUrbana.unico(
      4,
      LinhaGrupoPequeno(
        populacao: '100+1d100',
        atividade: 'Agrícola',
        especialidadeExtrativista: 'Salinas Pesca (fluvial e marítima)',
        especialidadeAgricola: 'Cultura exótica (fumo, cânhamo, café)',
        governo: 'Comuna/Líder Escolhido',
        alinhamento: 'Neutro',
      ),
    ),
    FaixaUrbana.unico(
      5,
      LinhaGrupoPequeno(
        populacao: '150+1d20',
        atividade: 'Agrícola',
        especialidadeExtrativista:
            'Mel, cera, ervas medicinais e plantas raras',
        especialidadeAgricola: 'Viticultura (uvas e vinho)',
        governo: 'Comuna/Líder Escolhido',
        alinhamento: 'Caótico',
      ),
    ),
    FaixaUrbana.unico(
      6,
      LinhaGrupoPequeno(
        populacao: '180+1d20',
        atividade: 'Agrícola',
        especialidadeExtrativista: 'Caça/Pesca para produção de peles e couro',
        especialidadeAgricola: 'Moagem de grãos (moinhos)',
        governo: 'Comuna/Líder Escolhido',
        alinhamento: 'Caótico',
      ),
    ),
  ],
);

/// Tabela 5.4 Aldeia, Guia Urbano p. 95.
const tabelaAldeia = TabelaUrbana<LinhaGrupoPequeno>(
  nome: 'Tabela 5.4 Aldeia',
  pagina: 95,
  dado: '1d6',
  faixas: [
    FaixaUrbana.unico(
      1,
      LinhaGrupoPequeno(
        populacao: '200+1d100',
        atividade: 'Extrativista',
        especialidadeExtrativista: 'Mineração (ferro, cobre, pedras)',
        especialidadeAgricola: 'Agricultura (grãos, legumes, frutas)',
        especialidadeManufatura: 'Metalurgia (armas, ferramentas)',
        governo: 'Comuna/Conselho',
        alinhamento: 'Ordeiro',
      ),
    ),
    FaixaUrbana.unico(
      2,
      LinhaGrupoPequeno(
        populacao: '250+1d100',
        atividade: 'Extrativista',
        especialidadeExtrativista: 'Pedreiras (rochas para construções)',
        especialidadeAgricola: 'Pecuária (gado, cavalo, cabra, ovelha)',
        especialidadeManufatura: 'Curtumes (couro)',
        governo: 'Comuna/Líder Escolhido',
        alinhamento: 'Ordeiro',
      ),
    ),
    FaixaUrbana.unico(
      3,
      LinhaGrupoPequeno(
        populacao: '300+1d100',
        atividade: 'Agrícola',
        especialidadeExtrativista: 'Madeireiras e carpintaria de base',
        especialidadeAgricola: 'Pesca (peixes e frutos do mar)',
        especialidadeManufatura: 'Tecelagem (tecidos de lã, linho e seda)',
        governo: 'Comuna/Líder Escolhido',
        alinhamento: 'Neutro',
      ),
    ),
    FaixaUrbana.unico(
      4,
      LinhaGrupoPequeno(
        populacao: '350+1d100',
        atividade: 'Agrícola',
        especialidadeExtrativista: 'Salinas Pesca (fluvial e marítima)',
        especialidadeAgricola: 'Cultura exótica (fumo, cânhamo, café)',
        especialidadeManufatura: 'Cerâmica e olaria',
        governo: 'Domínio/Senhor Local (Sir/Lady)',
        alinhamento: 'Neutro',
      ),
    ),
    FaixaUrbana.unico(
      5,
      LinhaGrupoPequeno(
        populacao: '400+1d100',
        atividade: 'Agrícola',
        especialidadeExtrativista: 'Mel, cera e ervas medicinais',
        especialidadeAgricola: 'Viticultura (uvas e vinho)',
        especialidadeManufatura: 'Vidrarias',
        governo: 'Domínio/Senhor Local (Sir/Lady)',
        alinhamento: 'Caótico',
      ),
    ),
    FaixaUrbana.unico(
      6,
      LinhaGrupoPequeno(
        populacao: '450+1d20',
        atividade: 'Manufatura',
        especialidadeExtrativista: 'Caça/Pesca para produção de peles/couro',
        especialidadeAgricola: 'Moagem de grãos (moinhos)',
        especialidadeManufatura: 'Joalheria e ourivesaria',
        governo: 'Domínio/Senhor Local (Sir/Lady)',
        alinhamento: 'Caótico',
      ),
    ),
  ],
);

/// Tabela 5.5 Vila, Guia Urbano p. 95.
const tabelaVila = TabelaUrbana<LinhaGrupoPequeno>(
  nome: 'Tabela 5.5 Vila',
  pagina: 95,
  dado: '1d6',
  faixas: [
    FaixaUrbana.unico(
      1,
      LinhaGrupoPequeno(
        populacao: '500+1d100',
        atividade: 'Extrativista',
        especialidadeExtrativista:
            'Mineração (ferro, cobre, ouro, prata, pedras preciosas)',
        especialidadeAgricola: 'Agricultura (grãos, legumes, frutas)',
        especialidadeManufatura: 'Metalurgia (armas, ferramentas, armaduras)',
        governo: 'Burgo / Líder Escolhido: Prefeito',
        alinhamento: 'Ordeiro',
      ),
    ),
    FaixaUrbana.unico(
      2,
      LinhaGrupoPequeno(
        populacao: '600+1d100',
        atividade: 'Agrícola',
        especialidadeExtrativista: 'Pedreiras (rochas para construções)',
        especialidadeAgricola: 'Pecuária (gado, cavalo, cabra, ovelha)',
        especialidadeManufatura: 'Curtumes (couro)',
        governo: 'Burgo/Líder Escolhido: Burgomestre',
        alinhamento: 'Ordeiro',
      ),
    ),
    FaixaUrbana.unico(
      3,
      LinhaGrupoPequeno(
        populacao: '700+1d100',
        atividade: 'Agrícola',
        especialidadeExtrativista: 'Madeireiras e carpintaria de base',
        especialidadeAgricola:
            'Pesca (peixes, frutos do mar e culturas aquáticas)',
        especialidadeManufatura: 'Tecelagem (tecidos de lã, linho e seda)',
        governo: 'Domínio/Senhor Local (Sir/Lady)',
        alinhamento: 'Neutro',
      ),
    ),
    FaixaUrbana.unico(
      4,
      LinhaGrupoPequeno(
        populacao: '800+1d100',
        atividade: 'Agrícola',
        especialidadeExtrativista: 'Salinas Pesca (fluvial e marítima)',
        especialidadeAgricola: 'Cultura exótica (fumo, cânhamo, café)',
        especialidadeManufatura: 'Cerâmica e olaria',
        governo: 'Domínio/Senhor Local (Barão/Baronesa)',
        alinhamento: 'Neutro',
      ),
    ),
    FaixaUrbana.unico(
      5,
      LinhaGrupoPequeno(
        populacao: '900+1d100',
        atividade: 'Manufatura',
        especialidadeExtrativista:
            'Mel, cera, ervas medicinais e plantas raras',
        especialidadeAgricola: 'Viticultura (uvas e vinho)',
        especialidadeManufatura: 'Vidrarias',
        governo: 'Domínio/Senhor Local (Barão/Baronesa)',
        alinhamento: 'Caótico',
      ),
    ),
    FaixaUrbana.unico(
      6,
      LinhaGrupoPequeno(
        populacao: '950+1d20',
        atividade: 'Manufatura',
        especialidadeExtrativista: 'Caça/Pesca para produção de peles e couro',
        especialidadeAgricola: 'Moagem de grãos (moinhos)',
        especialidadeManufatura: 'Joalheria e ourivesaria',
        governo: 'Domínio/Senhor Local (Barão/Baronesa)',
        alinhamento: 'Caótico',
      ),
    ),
  ],
);
