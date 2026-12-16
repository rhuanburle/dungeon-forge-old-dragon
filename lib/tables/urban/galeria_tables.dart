// tables/urban/galeria_tables.dart
//
// Telhados & Terraços e Galerias & Esgotos do OD2 Guia de Campanha Urbana
// (pp. 47–55).

import 'tabela_urbana.dart';

/// Tipos de Telhados: "jogue 1d6 para cada Status do distrito onde a
/// construção está localizada", Guia Urbano p. 48.
const Map<int, TabelaUrbana<String>> tabelaTelhadosPorStatus = {
  1: TabelaUrbana(
    nome: 'Tipos de Telhados (Status 1)',
    pagina: 48,
    dado: '1d6',
    faixas: [
      FaixaUrbana(1, 4, 'Telhado de Junco/Palha'),
      FaixaUrbana.unico(5, 'Telhado de Madeira'),
      FaixaUrbana.unico(6, 'Terraço de Madeira'),
    ],
  ),
  2: TabelaUrbana(
    nome: 'Tipos de Telhados (Status 2)',
    pagina: 48,
    dado: '1d6',
    faixas: [
      FaixaUrbana.unico(1, 'Telhado de Junco/Palha'),
      FaixaUrbana(2, 4, 'Telhado de Madeira'),
      FaixaUrbana.unico(5, 'Terraço de Madeira'),
      FaixaUrbana.unico(6, 'Terraço de Pedra'),
    ],
  ),
  3: TabelaUrbana(
    nome: 'Tipos de Telhados (Status 3)',
    pagina: 48,
    dado: '1d6',
    faixas: [
      FaixaUrbana.unico(1, 'Telhado de Madeira'),
      FaixaUrbana.unico(2, 'Terraço de Madeira'),
      FaixaUrbana.unico(3, 'Terraço de Pedra'),
      FaixaUrbana(4, 6, 'Telhado de Ardósia/Pedra'),
    ],
  ),
  4: TabelaUrbana(
    nome: 'Tipos de Telhados (Status 4)',
    pagina: 48,
    dado: '1d6',
    faixas: [
      FaixaUrbana(1, 2, 'Terraço de Pedra'),
      FaixaUrbana(3, 4, 'Telhado de Ardósia/Pedra'),
      FaixaUrbana(5, 6, 'Telhado de Cerâmica'),
    ],
  ),
  5: TabelaUrbana(
    nome: 'Tipos de Telhados (Status 5)',
    pagina: 48,
    dado: '1d6',
    faixas: [
      FaixaUrbana(1, 2, 'Telhado de Ardósia/Pedra'),
      FaixaUrbana(3, 6, 'Telhado de Cerâmica'),
    ],
  ),
};

/// Descrição de cada tipo de telhado, Guia Urbano p. 48.
const Map<String, String> descricaoTelhado = {
  'Telhado de Junco/Palha':
      'Barato e comum em casas de camponeses ou distritos pobres. Fácil de '
      'incendiar, mas relativamente fácil para subir e ser usado passagem. '
      'São considerados um telhado inclinado.',
  'Telhado de Madeira':
      'Comuns em pequenas oficinas ou casas pobres. Podem ranger ao pisar e '
      'deslizar quando molhados.',
  'Terraço de Madeira':
      'Tábua ao lado de tábua, usados como o último andar da construção '
      'para reuniões, secagem de roupas ou armazenamento geral.',
  'Terraço de Pedra':
      'Idêntico ao terraço de madeira, mas construído sobre laje de pedra.',
  'Telhado de Ardósia/Pedra':
      'Pesados e resistentes, vistos em casas mais abastadas ou em prédios '
      'oficiais e igrejas. Não pegam fogo e não quebram ao pisar. Por serem '
      'pregados uns sobre os outros, não deslizam. São considerados um '
      'telhado inclinado.',
  'Telhado de Cerâmica':
      'Muito usado em distritos mais ricos. As telhas quebram com o peso '
      'errado, podendo denunciar intrusos ou pior, podem deslizar rumo ao '
      'beiral derrubando dos telhados quem pisa. São considerados um '
      'telhado inclinado.',
};

/// Uma entrada da Tabela 2.13: resultado e descrição.
class EntradaReconhecimento {
  final String resultado;
  final String descricao;

  const EntradaReconhecimento(this.resultado, this.descricao);
}

const _perdido = EntradaReconhecimento(
  'Perdido!',
  'Impede que o reconhecimento seja encerrado com o retorno ao acesso de '
      'onde começou. Faça uma nova jogada de reconhecimento.',
);
const _evento = EntradaReconhecimento(
  'Evento',
  'Veja a seção Eventos, abaixo.',
);
const _acesso = EntradaReconhecimento(
  'Acesso',
  'Escolha aleatoriamente um novo acesso às galerias de esgoto e marque na '
      'Folha de Esgotos da sua campanha. O Reconhecimento foi Encerrado, e '
      'agora os aventureiros possuem um novo Atalho',
);
const _achado = EntradaReconhecimento(
  'Achado',
  'Veja a seção Achados, abaixo.',
);
const _encontro = EntradaReconhecimento(
  'Encontro',
  'Jogue um encontro na tabela de Encontros. Veja a seção Encontros, '
      'abaixo.',
);
const _marco = EntradaReconhecimento('Marco', 'Veja a seção Marcos, abaixo.');

/// Tabela 2.13 Reconhecimento de Galerias (2d6), Guia Urbano p. 51.
///
/// O texto da p. 51 diz "jogue 1d6 na tabela Reconhecimento de Galerias",
/// mas a tabela impressa usa 2d6 (resultados 2 a 12); seguimos a tabela.
const tabelaReconhecimentoGalerias = TabelaUrbana<EntradaReconhecimento>(
  nome: 'Tabela 2.13 Reconhecimento de Galerias',
  pagina: 51,
  dado: '2d6',
  faixas: [
    FaixaUrbana.unico(2, _perdido),
    FaixaUrbana.unico(3, _evento),
    FaixaUrbana.unico(4, _acesso),
    FaixaUrbana.unico(5, _achado),
    FaixaUrbana.unico(6, _encontro),
    FaixaUrbana.unico(7, _perdido),
    FaixaUrbana.unico(8, _marco),
    FaixaUrbana.unico(9, _achado),
    FaixaUrbana.unico(10, _acesso),
    FaixaUrbana.unico(11, _evento),
    FaixaUrbana.unico(12, _perdido),
  ],
);

/// Texto da Tabela 2.14 que manda jogar em Marcos Especiais.
const String jogueMarcosEspeciais = 'Jogue 1d10 em Marcos Especiais';

/// Tabela 2.14 Desdobramento de Galerias — Marcos (1d10),
/// Guia Urbano p. 54. Resultados terminados em "…" são completados na
/// coluna Característica.
final galeriaMarcos = TabelaUrbana<String>.sequencial(
  nome: 'Tabela 2.14 Desdobramento de Galerias (Marcos)',
  pagina: 54,
  dado: '1d10',
  valores: const [
    'Entroncamento de Túneis',
    'Entroncamento de Túneis',
    'Poço…',
    'Covil de uma Criatura…',
    'Canteiro de Obra…',
    'Acampamento…',
    'Fosso clandestino de luta…',
    'Prisão Improvisada…',
    jogueMarcosEspeciais,
    jogueMarcosEspeciais,
  ],
);

/// Tabela 2.14 Desdobramento de Galerias — Marcos Especiais (1d10),
/// Guia Urbano p. 54.
final galeriaMarcosEspeciais = TabelaUrbana<String>.sequencial(
  nome: 'Tabela 2.14 Desdobramento de Galerias (Marcos Especiais)',
  pagina: 54,
  dado: '1d10',
  valores: const [
    'Entrada de Masmorra…',
    'Covil de Homens Ratos…',
    'Câmara de Tortura…',
    'Ruínas Ancestrais…',
    'Porão de Construção abandonada',
    'Depósito de Contrabando…',
    'Esconderijo de bandidos…',
    'Depósito de Lixo',
    'Laboratório Mágico…',
    'Altar Profano…',
  ],
);

/// Tabela 2.14 Desdobramento de Galerias — Característica (1d10),
/// Guia Urbano p. 54.
final galeriaCaracteristica = TabelaUrbana<String>.sequencial(
  nome: 'Tabela 2.14 Desdobramento de Galerias (Característica)',
  pagina: 54,
  dado: '1d10',
  valores: const [
    '… abandonado há muito tempo',
    '… recém-construído',
    '… finamente decorado',
    '… com armadilhas ocultas',
    '… repleto de lixo e lodo seco',
    '…recém-abandonado',
    '…trancado com cadeado',
    '… estranhamente limpo',
    '… oculto por trepadeiras',
    '…magicamente protegido',
  ],
);

/// Característica (Tabela 2.14) concordando com o marco: o livro escreve
/// tudo no masculino; aqui a forma feminina e a feminina plural servem para
/// "Câmara de Tortura", "Prisão Improvisada", "Entrada de Masmorra" e
/// "Ruínas Ancestrais".
const Map<String, (String, String, String)> caracteristicaPorGenero = {
  '… abandonado há muito tempo': (
    'abandonado há muito tempo',
    'abandonada há muito tempo',
    'abandonadas há muito tempo',
  ),
  '… recém-construído': (
    'recém-construído',
    'recém-construída',
    'recém-construídas',
  ),
  '… finamente decorado': (
    'finamente decorado',
    'finamente decorada',
    'finamente decoradas',
  ),
  '… com armadilhas ocultas': (
    'com armadilhas ocultas',
    'com armadilhas ocultas',
    'com armadilhas ocultas',
  ),
  '… repleto de lixo e lodo seco': (
    'repleto de lixo e lodo seco',
    'repleta de lixo e lodo seco',
    'repletas de lixo e lodo seco',
  ),
  '…recém-abandonado': (
    'recém-abandonado',
    'recém-abandonada',
    'recém-abandonadas',
  ),
  '…trancado com cadeado': (
    'trancado com cadeado',
    'trancada com cadeado',
    'trancadas com cadeado',
  ),
  '… estranhamente limpo': (
    'estranhamente limpo',
    'estranhamente limpa',
    'estranhamente limpas',
  ),
  '… oculto por trepadeiras': (
    'oculto por trepadeiras',
    'oculta por trepadeiras',
    'ocultas por trepadeiras',
  ),
  '…magicamente protegido': (
    'magicamente protegido',
    'magicamente protegida',
    'magicamente protegidas',
  ),
};

/// Marcos femininos (singular) da Tabela 2.14.
const Set<String> marcosFemininos = {
  'Câmara de Tortura…',
  'Prisão Improvisada…',
  'Entrada de Masmorra…',
};

/// Marcos femininos no plural da Tabela 2.14.
const Set<String> marcosFemininosPlural = {'Ruínas Ancestrais…'};

/// Marco com a característica concordando em gênero e número
/// (ex.: "Câmara de Tortura finamente decorada").
String marcoComCaracteristica(String marco, String caracteristica) {
  final formas = caracteristicaPorGenero[caracteristica];
  final base = marco.replaceAll('…', '').trim();
  if (formas == null) {
    return '$base ${caracteristica.replaceAll('…', '').trim()}';
  }
  final (masc, fem, femPl) = formas;
  final adj = marcosFemininosPlural.contains(marco)
      ? femPl
      : marcosFemininos.contains(marco)
      ? fem
      : masc;
  return '$base $adj';
}

/// Um Evento de galeria (Tabela 2.14) e suas Regras Especiais.
class EventoGaleria {
  final String evento;
  final String regrasEspeciais;

  const EventoGaleria(this.evento, this.regrasEspeciais);
}

const String _sequenciaNivelAgua =
    'Seco > Tíbia > Cintura > Pescoço > Enxurrada';

/// Tabela 2.14 Desdobramento de Galerias — Eventos (1d10),
/// Guia Urbano p. 54.
final galeriaEventos = TabelaUrbana<EventoGaleria>.sequencial(
  nome: 'Tabela 2.14 Desdobramento de Galerias (Eventos)',
  pagina: 54,
  dado: '1d10',
  valores: const [
    EventoGaleria('Nível da Água sobe 1 nível', _sequenciaNivelAgua),
    EventoGaleria('Nível da Água sobe 1 nível', _sequenciaNivelAgua),
    EventoGaleria(
      'Fim do Túnel',
      'Esta exploração não resulta na descoberta de um Atalho. Retorne ao '
          'Acesso de Entrada.',
    ),
    EventoGaleria(
      'Acesso Bloqueado com Barras',
      'Enquanto não for desbloqueado, esse acesso não gera a descoberta de '
          'um Atalho.',
    ),
    EventoGaleria(
      'Porta de Drenagem Fecha',
      'Caminho bloqueado. Atalhos não podem ser usados neste momento. Volte '
          'para o acesso de entrada ou jogue um novo turno de '
          'Reconhecimento.',
    ),
    EventoGaleria(
      'Corrente de Ar Repentina',
      'Uma lufada de ar vinda de um respiro apaga todas as chamas '
          'desprotegidas. Jogue um novo turno de Reconhecimento.',
    ),
    EventoGaleria('Enxurrada!', 'Personagem é levado por enxurrada surpresa.'),
    EventoGaleria(
      'Fim do Túnel',
      'Esta exploração não resulta na descoberta de um Atalho. Retorne ao '
          'Acesso de Entrada.',
    ),
    EventoGaleria('Nível da Água desce 1 nível', _sequenciaNivelAgua),
    EventoGaleria('Nível da Água desce 1 nível', _sequenciaNivelAgua),
  ],
);

/// Textos da Tabela 2.14 que encadeiam colunas de Achados.
const String jogueAchadosUteis = 'Jogue 1d10 em Achados Úteis';
const String jogueAchadosValiosos = 'Jogue 1d10 em Achados Valiosos';

/// Tabela 2.14 Desdobramento de Galerias — Achados sem Valor (1d10),
/// Guia Urbano p. 54.
final galeriaAchadosSemValor = TabelaUrbana<String>.sequencial(
  nome: 'Tabela 2.14 Desdobramento de Galerias (Achados sem Valor)',
  pagina: 54,
  dado: '1d10',
  valores: const [
    'Cadáver em Decomposição',
    'Cabeça humana boiando',
    'Ossos',
    'Restos de Roupas',
    'Um Chaveiro com 1d6 chaves',
    'Adaga muito enferrujada',
    'Restos de Comida podres',
    'Barris recém-esvaziados',
    jogueAchadosUteis,
    jogueAchadosUteis,
  ],
);

/// Tabela 2.14 Desdobramento de Galerias — Achados Úteis (1d10),
/// Guia Urbano p. 54.
final galeriaAchadosUteis = TabelaUrbana<String>.sequencial(
  nome: 'Tabela 2.14 Desdobramento de Galerias (Achados Úteis)',
  pagina: 54,
  dado: '1d10',
  valores: const [
    'Livros Empilhados',
    'Barril com água pura',
    '2d4 Tochas secas e utilizáveis',
    'Estojo com Ferramentas de Ladrão',
    'Escudo em ótimo estado',
    'Adaga em ótimo estado',
    'Espada Curta em ótimo estado',
    '10 metros de corda nova e resistente, porém molhada.',
    jogueAchadosValiosos,
    jogueAchadosValiosos,
  ],
);

/// Tabela 2.14 Desdobramento de Galerias — Achados Valiosos (1d10),
/// Guia Urbano p. 54.
final galeriaAchadosValiosos = TabelaUrbana<String>.sequencial(
  nome: 'Tabela 2.14 Desdobramento de Galerias (Achados Valiosos)',
  pagina: 54,
  dado: '1d10',
  valores: const [
    '3d8 PC',
    '3d6 PP',
    '2d4 PO',
    'Adaga de Prata',
    'Gema Ornamental (50 PO)',
    'Algibeira com Tesouro do Tipo J',
    'Mochila com Tesouro do tipo C',
    'Item Mágico Qualquer. LB2 Tabela 8.2',
    'Objeto de Valor. LB1 Tabela 9.7',
    'Baú com Tesouro do Tipo B',
  ],
);

/// Tabela 2.15 Encontros no Esgoto — 1º e 2º nível (1d12),
/// Guia Urbano p. 55. O número entre parênteses é a quantidade; sem número
/// o encontro é solitário (p. 53).
final encontrosEsgotoIniciante = TabelaUrbana<String>.sequencial(
  nome: 'Tabela 2.15 Encontros no Esgoto (1º e 2º nível)',
  pagina: 55,
  dado: '1d12',
  valores: const [
    'Ratos (1d4)',
    'Ratos Gigantes (1d6)',
    'Enxame de Insetos - Mosquitos',
    'Mosca Gigante',
    'Bandidos (2d4)',
    'Fanáticos (1d6)',
    'Homem Rato',
    'Esqueleto (1d6)',
    'Limo Cinzento',
    'Stirge (2d3)',
    'Sapo Gigante (2)',
    'Cubo Gelatinoso',
  ],
);

/// Tabela 2.15 Encontros no Esgoto — 3º a 5º nível (1d12),
/// Guia Urbano p. 55.
final encontrosEsgotoHeroico = TabelaUrbana<String>.sequencial(
  nome: 'Tabela 2.15 Encontros no Esgoto (3º a 5º nível)',
  pagina: 55,
  dado: '1d12',
  valores: const [
    'Ratos (2d4)',
    'Ratos Gigantes (2d6)',
    'Enxame de Insetos - Besouros (2)',
    'Centopeia Gigante (1d4)',
    'Bandidos (2d6)',
    'Cultistas (1d4)',
    'Homem Rato (1d4)',
    'Zumbi Afogado (2d4)',
    'Gosma Ocre',
    'Verme da Carcaça (1d3)',
    'Otyugh (1d2)',
    'Elemental da Água Menor',
  ],
);

/// Tabela 2.15 Encontros no Esgoto — 6º nível ou maior (1d12),
/// Guia Urbano p. 55.
final encontrosEsgotoAvancado = TabelaUrbana<String>.sequencial(
  nome: 'Tabela 2.15 Encontros no Esgoto (6º nível ou maior)',
  pagina: 55,
  dado: '1d12',
  valores: const [
    'Crocodilo (1d8)',
    'Ratos Gigantes (3d6)',
    'Enxame de Insetos - Vespas (4)',
    'Aranha Negra Gigante (2d4)',
    'Bandidos (2d20+10)',
    'Cultistas (2d4)',
    'Homem-Rato (1d8)',
    'Ghoul (1d6)',
    'Pudim Negro',
    'Flagelo da Podridão (5d4)',
    'Naga Negra (1d2)',
    'Elemental da Água',
  ],
);

/// Dificuldade dos encontros no esgoto: dado usado na Tabela 2.15,
/// Guia Urbano p. 53 (Fácil 1d6, Mediano 1d10, Desafiador 1d12).
const Map<String, int> ladosPorDificuldadeEsgoto = {
  'Fácil': 6,
  'Mediano': 10,
  'Desafiador': 12,
};

/// Níveis de água das galerias, em ordem, Guia Urbano pp. 49–50. A água
/// sobe e desce nesta sequência: Seco <> Tíbia <> Cintura <> Pescoço <>
/// Enxurrada (p. 50).
const List<String> niveisDeAgua = [
  'Seco',
  'Tíbia',
  'Cintura',
  'Pescoço',
  'Enxurrada',
];

/// Efeito de cada nível de água, Guia Urbano pp. 49–50.
const Map<String, String> efeitoNivelDeAgua = {
  'Seco':
      'O chão está úmido, com poças aqui ou ali, mas sem causar nenhum '
      'contratempo.',
  'Tíbia':
      'Atrapalha um pouco a movimentação dentro das galerias, mas sem grande '
      'impacto. É o nível padrão das galerias de esgoto.',
  'Cintura':
      'Diminui o ritmo de deslocamento à metade: cada reconhecimento gasta o '
      'dobro de turnos. Afeta os combates realizados dentro da água.',
  'Pescoço':
      'Diminui o ritmo de deslocamento a um quarto do normal: cada '
      'reconhecimento gasta quatro vezes mais turnos. Afeta os combates '
      'realizados dentro da água.',
  'Enxurrada':
      'Os personagens não conseguem fazer nada a não ser tentar nadar. '
      'Sofrem 1d4 de dano pelas pancadas no trajeto, tochas são perdidas e '
      'equipamentos suscetíveis se danificam. Quem não nadar em águas '
      'turbulentas se afoga (LB1 p. 69).',
};

/// Turnos gastos por reconhecimento em cada nível (p. 51: 1 turno;
/// pp. 49–50: dobra na Cintura, quadruplica no Pescoço).
const Map<String, int> turnosPorReconhecimento = {
  'Seco': 1,
  'Tíbia': 1,
  'Cintura': 2,
  'Pescoço': 4,
  'Enxurrada': 1,
};
