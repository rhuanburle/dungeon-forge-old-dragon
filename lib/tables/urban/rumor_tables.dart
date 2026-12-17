// tables/urban/rumor_tables.dart
//
// Rumores, Sussurros e Quadro de Anúncios do OD2 Guia de Campanha Urbana.

import 'tabela_urbana.dart';

/// Exemplos de Rumor Tradicional, Guia Urbano p. 19.
///
/// O livro não traz uma tabela numerada de rumores: são quatro exemplos em
/// lista. Aqui eles são sorteados com 1d4 apenas como conveniência.
const exemplosRumorTradicional = TabelaUrbana<String>(
  nome: 'Rumor Tradicional (exemplos)',
  pagina: 19,
  dado: '1d4',
  faixas: [
    FaixaUrbana.unico(
      1,
      'Tem uma seita que se encontra debaixo do poço velho do mercado.',
    ),
    FaixaUrbana.unico(
      2,
      'O barão quer cobrar o dobro de imposto quando o inverno chegar.',
    ),
    FaixaUrbana.unico(3, 'Viram uma criatura andando pelos esgotos.'),
    FaixaUrbana.unico(
      4,
      'Os mercadores juram que o último navio trouxe ouro amaldiçoado.',
    ),
  ],
);

/// Verdadeiro ou Falso: o rumor é falso com 1–2 em 1d6, Guia Urbano p. 19.
const int chanceRumorFalsoEm1d6 = 2;

/// Ordem das 10 Pistas na frase do Sussurro, Guia Urbano p. 20. A frase
/// pronta sai de [fraseSussurro].
const String modeloSussurro =
    '“Dizem que [SUJEITO] [FACÇÃO] planeja [AÇÃO] [ALVO] [FACÇÃO], por '
    'conta de [MOTIVO], mas [REVIRAVOLTA], o que pode levar a '
    '[CONSEQUÊNCIA]. Segundo [FONTE], tudo começou com [ORIGEM].”';

TabelaUrbana<String> _pista(String coluna, List<String> valores) =>
    TabelaUrbana<String>.sequencial(
      nome: 'Tabela 2.1 Sussurros ($coluna)',
      pagina: 21,
      dado: '1d12',
      valores: valores,
    );

/// Tabela 2.1 Sussurros — Pista 1 – Sujeito (1d12), Guia Urbano p. 21.
final sussurroSujeito = _pista('Pista 1 – Sujeito', const [
  'O conselheiro mais antigo',
  'O mestre de uma guilda',
  'Um espião estrangeiro',
  'Uma cortesã misteriosa',
  'Um sacerdote influente',
  'Um jovem capitão da guarda',
  'O comandante dos portos',
  'Um Magistrado severo',
  'Um viajante recém-chegado',
  'Um artista prestigiado',
  'Um mercenário poderoso',
  'Um Nobre insuspeito',
]);

/// Tabela 2.1 Sussurros — Pista 2/Pista 5 – Facção (1d12),
/// Guia Urbano p. 21.
final sussurroFaccao = _pista('Pista 2/Pista 5 – Facção', const [
  'A Coroa Real/Governo da Cidade',
  'O Conselho Real/Ministros do Rei',
  'A Guilda dos Mercadores',
  'Um Culto Secreto de…',
  'A Igreja de…',
  'A Irmandade dos Assassinos',
  'A Ordem dos Cavaleiros',
  'A Guarda Local',
  'Uma Guilda de Aventureiros',
  'Uma Guilda de Ladrões',
  'Os Estivadores das Docas',
  'A Guilda dos…',
]);

/// Tabela 2.1 Sussurros — Pista 3 – Ação (1d12), Guia Urbano p. 21.
final sussurroAcao = _pista('Pista 3 – Ação', const [
  'Subornar',
  'Envenenar',
  'Roubar documentos',
  'Organizar um atentado',
  'Criar uma lei',
  'Sabotar planos',
  'Contratar assassinos',
  'Contratar mercenários',
  'Sequestrar herdeiros',
  'Infiltrar espiões',
  'Forjar provas',
  'Manipular',
]);

/// Tabela 2.1 Sussurros — Pista 4 – Alvo (1d12), Guia Urbano p. 21.
final sussurroAlvo = _pista('Pista 4 – Alvo', const [
  'Um Capitão Pirata',
  'Os cobradores de impostos',
  'O mestre dos ladrões',
  'Um diplomata estrangeiro',
  'O líder de facção rival',
  'Um grupo de camponeses',
  'O comandante da guarda',
  'O herdeiro legítimo',
  'Um comerciante rico',
  'O chefe da guilda rival',
  'Um militar famoso',
  'Um Líder Religioso',
]);

/// Tabela 2.1 Sussurros — Pista 6 – Motivo (1d12), Guia Urbano p. 21.
final sussurroMotivo = _pista('Pista 6 – Motivo', const [
  'Dívidas impagáveis',
  'Uma herança contestada',
  'Um oráculo sombrio',
  'Um assassinato encoberto',
  'Um segredo obscuro',
  'Corrupção revelada',
  'Contrabando de…',
  'Influência mágica',
  'Disputa religiosa',
  'Vingança pessoal',
  'Rivalidade familiar',
  'Um casamento arranjado',
]);

/// Tabela 2.1 Sussurros — Pista 7 – Reviravolta (1d12), Guia Urbano p. 21.
final sussurroReviravolta = _pista('Pista 7 – Reviravolta', const [
  'Um informante traiu',
  'O plano já foi descoberto',
  'O mago rival interferiu',
  'Um traidor interno atrapalha',
  'O alvo já está morto',
  'Um culto se envolveu',
  'Houve um incêndio inesperado',
  'Um espião revelou tudo',
  'Um assassino contratado sumiu',
  'O documento desapareceu',
  'O líder adoeceu',
  'Um aliado mudou de lado',
]);

/// Tabela 2.1 Sussurros — Pista 8 – Consequência (1d12), Guia Urbano p. 21.
final sussurroConsequencia = _pista('Pista 8 – Consequência', const [
  'A cidade cairá no caos',
  'O comércio será arruinado',
  'Uma guilda ganhará monopólio',
  'O templo principal será tomado',
  'Um bairro inteiro pode queimar',
  'Um tratado será rompido',
  'Um golpe de estado empreendido',
  'O povo vai se rebelar',
  'Os cofres ficarão vazios',
  'O exército/guarda pode se dividir',
  'O trono ficará vazio',
  'Uma guerra civil pode irromper',
]);

/// Tabela 2.1 Sussurros — Pista 9 – Fonte (1d12), Guia Urbano p. 21.
final sussurroFonte = _pista('Pista 9 – Fonte', const [
  'Um taverneiro que ouviu demais',
  'Um cocheiro que tudo vê',
  'Um capanga arrependido',
  'Um escriba do tribunal',
  'Um sábio de reputação duvidosa',
  'Um mendigo “invisível”',
  'Uma velha fofoqueira do beco',
  'Um nobre bêbado de língua solta',
  'Um sargento durante a folga',
  'Um bardo estrangeiro',
  'Um mercador bem relacionado',
  'Uma cortesã muito bem paga',
]);

/// Tabela 2.1 Sussurros — Pista 10 – Origem (1d12), Guia Urbano p. 21.
final sussurroOrigem = _pista('Pista 10 – Origem', const [
  'Um tesouro perdido',
  'A descoberta de magia poderosa',
  'Um navio afundado',
  'Um incêndio criminoso',
  'A traição de um general',
  'Um duelo fatal',
  'Uma profecia esquecida',
  'Um casamento arruinado',
  'Um assassinato não resolvido',
  'Um julgamento injusto',
  'A perda de uma batalha',
  'Um banquete envenenado',
]);

// ---------------------------------------------------------------------------
// Frase do Sussurro em texto corrido
// ---------------------------------------------------------------------------
//
// Encaixar as pistas na frase da p. 20 do jeito que estão na tabela gera
// "da A Guilda", "planeja subornar contra" e um "pode" repetido. Abaixo,
// cada entrada da Tabela 2.1 ganha a forma que cabe na frase, em caixa
// normal, e os conectivos mudam o mínimo para a frase ler bem com qualquer
// combinação. O sentido de cada pista é o do livro.

/// Pista 1 – Sujeito, como sujeito da frase.
const List<String> sussurroSujeitoNaFrase = [
  'o conselheiro mais antigo',
  'o mestre de uma guilda',
  'um espião estrangeiro',
  'uma cortesã misteriosa',
  'um sacerdote influente',
  'um jovem capitão da guarda',
  'o comandante dos portos',
  'um magistrado severo',
  'um viajante recém-chegado',
  'um artista prestigiado',
  'um mercenário poderoso',
  'um nobre insuspeito',
];

/// Pistas 2 e 5 – Facção, já com a preposição "de" contraída
/// ("da Guilda dos Mercadores", "de uma guilda de ladrões").
const List<String> sussurroFaccaoComDe = [
  'da Coroa Real (ou do governo da cidade)',
  'do Conselho Real (ou dos ministros do rei)',
  'da Guilda dos Mercadores',
  'de um culto secreto de…',
  'da Igreja de…',
  'da Irmandade dos Assassinos',
  'da Ordem dos Cavaleiros',
  'da Guarda Local',
  'de uma guilda de aventureiros',
  'de uma guilda de ladrões',
  'dos estivadores das docas',
  'da Guilda dos…',
];

/// Pista 3 – Ação: o verbo e a preposição que liga ao alvo
/// ('' = objeto direto, 'de', 'a' ou 'contra').
const List<(String, String)> sussurroAcaoNaFrase = [
  ('subornar', ''),
  ('envenenar', ''),
  ('roubar documentos', 'de'),
  ('organizar um atentado', 'contra'),
  ('criar uma lei', 'contra'),
  ('sabotar os planos', 'de'),
  ('contratar assassinos', 'contra'),
  ('contratar mercenários', 'contra'),
  ('sequestrar os herdeiros', 'de'),
  ('infiltrar espiões junto', 'a'),
  ('forjar provas', 'contra'),
  ('manipular', ''),
];

/// Pista 4 – Alvo, com artigo.
const List<String> sussurroAlvoNaFrase = [
  'um capitão pirata',
  'os cobradores de impostos',
  'o mestre dos ladrões',
  'um diplomata estrangeiro',
  'o líder de uma facção rival',
  'um grupo de camponeses',
  'o comandante da guarda',
  'o herdeiro legítimo',
  'um comerciante rico',
  'o chefe da guilda rival',
  'um militar famoso',
  'um líder religioso',
];

/// Pista 6 – Motivo, com artigo quando a frase pede ("por conta de ...").
const List<String> sussurroMotivoNaFrase = [
  'dívidas impagáveis',
  'uma herança contestada',
  'um oráculo sombrio',
  'um assassinato encoberto',
  'um segredo obscuro',
  'uma corrupção revelada',
  'contrabando de…',
  'influência mágica',
  'uma disputa religiosa',
  'vingança pessoal',
  'uma rivalidade familiar',
  'um casamento arranjado',
];

/// Pista 7 – Reviravolta, como oração ("mas o líder adoeceu").
const List<String> sussurroReviravoltaNaFrase = [
  'um informante traiu',
  'o plano já foi descoberto',
  'o mago rival interferiu',
  'um traidor interno atrapalha',
  'o alvo já está morto',
  'um culto se envolveu',
  'houve um incêndio inesperado',
  'um espião revelou tudo',
  'um assassino contratado sumiu',
  'o documento desapareceu',
  'o líder adoeceu',
  'um aliado mudou de lado',
];

/// Pista 8 – Consequência como substantivo, para seguir "o que pode levar
/// a": no livro a reviravolta é o que pode causar a consequência (p. 20).
const List<String> sussurroConsequenciaNaFrase = [
  'o caos na cidade',
  'a ruína do comércio',
  'o monopólio de uma guilda',
  'a tomada do templo principal',
  'o incêndio de um bairro inteiro',
  'o rompimento de um tratado',
  'um golpe de Estado',
  'uma revolta do povo',
  'o fim do dinheiro nos cofres',
  'uma divisão no exército (ou na guarda)',
  'um trono sem ninguém',
  'uma guerra civil',
];

/// Pista 9 – Fonte ("Segundo ...").
const List<String> sussurroFonteNaFrase = [
  'um taverneiro que ouviu demais',
  'um cocheiro que tudo vê',
  'um capanga arrependido',
  'um escriba do tribunal',
  'um sábio de reputação duvidosa',
  'um mendigo “invisível”',
  'uma velha fofoqueira do beco',
  'um nobre bêbado de língua solta',
  'um sargento de folga',
  'um bardo estrangeiro',
  'um mercador bem relacionado',
  'uma cortesã muito bem paga',
];

/// Pista 10 – Origem, com artigo ("por causa de ...").
const List<String> sussurroOrigemNaFrase = [
  'um tesouro perdido',
  'a descoberta de uma magia poderosa',
  'um navio afundado',
  'um incêndio criminoso',
  'a traição de um general',
  'um duelo fatal',
  'uma profecia esquecida',
  'um casamento arruinado',
  'um assassinato não resolvido',
  'um julgamento injusto',
  'a perda de uma batalha',
  'um banquete envenenado',
];

/// Pergunta ao Mestre para cada entrada da Tabela 2.1 que termina em "…".
const Map<String, String> sussurroLacunas = {
  'Um Culto Secreto de…': 'culto secreto de quem?',
  'A Igreja de…': 'igreja de qual divindade?',
  'A Guilda dos…': 'guilda de qual ofício?',
  'Contrabando de…': 'contrabando de quê?',
};

/// Junta a preposição [prep] ao [sintagma], contraindo com o artigo inicial
/// ("de" + "o mestre" = "do mestre"; "a" + "os cobradores" = "aos
/// cobradores").
String contrairPreposicao(String prep, String sintagma) {
  if (prep.isEmpty) return sintagma;
  final espaco = sintagma.indexOf(' ');
  final artigo = espaco < 0 ? '' : sintagma.substring(0, espaco);
  final resto = espaco < 0 ? sintagma : sintagma.substring(espaco + 1);
  const de = {'o': 'do', 'a': 'da', 'os': 'dos', 'as': 'das'};
  const a = {'o': 'ao', 'a': 'à', 'os': 'aos', 'as': 'às'};
  final tabela = switch (prep) {
    'de' => de,
    'a' => a,
    _ => const <String, String>{},
  };
  final contraido = tabela[artigo];
  return contraido == null ? '$prep $sintagma' : '$contraido $resto';
}

/// Frase completa do Sussurro (Mestre) a partir dos dez resultados de 1d12
/// (Pistas 1 a 10, na ordem).
String fraseSussurro(List<int> r) {
  assert(r.length == 10, 'O Sussurro tem 10 pistas');
  String pick(List<String> lista, int resultado) => lista[resultado - 1];
  final (verbo, prep) = sussurroAcaoNaFrase[r[2] - 1];
  final alvo = contrairPreposicao(prep, pick(sussurroAlvoNaFrase, r[3]));
  return '“Dizem que ${pick(sussurroSujeitoNaFrase, r[0])} '
      '${pick(sussurroFaccaoComDe, r[1])} planeja $verbo $alvo '
      '${pick(sussurroFaccaoComDe, r[4])}, por conta '
      '${contrairPreposicao('de', pick(sussurroMotivoNaFrase, r[5]))}, mas '
      '${pick(sussurroReviravoltaNaFrase, r[6])}, o que pode levar '
      '${contrairPreposicao('a', pick(sussurroConsequenciaNaFrase, r[7]))}. '
      'Segundo '
      '${pick(sussurroFonteNaFrase, r[8])}, tudo começou por causa '
      '${contrairPreposicao('de', pick(sussurroOrigemNaFrase, r[9]))}.”';
}

/// Frase entregue aos jogadores (pp. 20 e 31): só as Pistas 2 e 5 (as
/// facções) aparecem; o resto fica vago até ser descoberto em missões.
String fraseSussurroInicial(int faccao1, int faccao2) {
  final f2 = sussurroFaccaoComDe[faccao2 - 1];
  // "da Igreja de…" já termina a frase; evita "…."
  final fim = f2.endsWith('…') ? '' : '.';
  return '“Dizem que alguém ${sussurroFaccaoComDe[faccao1 - 1]} planeja algo '
      'contra alguém $f2$fim Ninguém sabe dizer '
      'por quê, nem o que pode dar errado, mas, se ninguém agir, coisa pior '
      'virá. Quem espalhou a história e como tudo começou também é '
      'mistério.”';
}

TabelaUrbana<String> _quadro(int coluna, List<String> valores) =>
    TabelaUrbana<String>.sequencial(
      nome:
          'Tabela 2.7 Quadro de Anúncios & Serviços '
          '($coluna - ${colunaQuadroAnuncios.consultar(coluna)})',
      pagina: 32,
      dado: '1d20',
      valores: valores,
    );

/// Tabela 2.7 Quadro de Anúncios & Serviços (1d4 coluna, 1d20 conteúdo),
/// Guia Urbano pp. 32–33. Toda taverna tem pelo menos 1d4+1 anúncios
/// (p. 31).
final Map<int, TabelaUrbana<String>> tabelaQuadroAnuncios = {
  1: _quadro(1, const [
    'Parteira e curandeira atende em casa',
    'Vendem-se mapas da região',
    'Aulas de élfico e de anão',
    'Leio a sorte nas mãos',
    'Unguentos e pomadas à venda',
    'Ferreiro conserta armas e armaduras na hora',
    'Aulas de esgrima para iniciantes',
    'Clérigo de passagem cura com magia',
    'Pesquiso a árvore genealógica da sua família',
    'Alquimista paga bem por ingredientes raros',
    'Levo passageiros por rio ou mar',
    'Escrevo e traduzo cartas e papéis',
    'Curandeiro aceita favores em troca de ervas',
    'Adestro animais',
    'Troco armas usadas por mantimentos',
    'Guarda-costas à disposição',
    'Frete de carroça; também cuido de animais',
    'Avaliação de joias e obras de arte, de graça',
    'Compro ouro!',
    'Guia da cidade: conheço cada beco e cada pessoa',
  ]),
  2: _quadro(2, const [
    'Estivadores para descarga de navios',
    'Caravana procura guardas',
    'Aldeia paga caçadores para dar fim aos lobos',
    'Batedores para explorar o pântano',
    'Músicos para o festival da cidade',
    'Braços para erguer a muralha',
    'Mercador busca escolta',
    'Exploradores para uma mina nova',
    'Mensageiro ligeiro e de boca fechada',
    'Expedição precisa de pescadores e marujos',
    'Seguranças para um baile da nobreza',
    'Gente para limpar os esgotos',
    'Escolta para um clérigo',
    'Vigias da noite para as docas',
    'Trabalhadores para a mina de sal',
    'Escolta para levar um prisioneiro',
    'Aventureiros para explorar uma caverna',
    'Paga-se pela caça a trolls',
    'Soldados para trazer carcaças de monstros',
    'Aventureiros para vasculhar as catacumbas',
  ]),
  3: _quadro(3, const [
    'Aventureiros agora têm de se registrar',
    'Impostos sobem no mês que vem',
    'A partir de amanhã, paga-se para entrar na cidade',
    'Armas vetadas no mercado',
    'Bebida mais cara: imposto novo',
    'Viajar só com salvo-conduto',
    'Toque de recolher no distrito ao anoitecer',
    'Estrangeiros devem se registrar',
    'Mercador de fora paga taxa extra',
    'Briga de taverna agora dá pena maior',
    'Execução em praça pública amanhã',
    'Cultos não reconhecidos estão proibidos',
    'Bardos censurados; canções subversivas proibidas',
    'Uso de magia em público sob restrição',
    'Proibido beber na rua, só dentro das tavernas',
    'Um criminoso vai a julgamento em dois dias',
    'Traidores terão os bens confiscados',
    'Salteador pego será executado na hora',
    'Estrangeiro paga taxa para entrar',
    'Enforcamento anunciado',
  ]),
  4: _quadro(4, const [
    'Alfredo, gato malhado, gordo e caolho. 5 PP',
    'Ladrão de templo em fuga. 100 PO',
    'Fugitiva com o rosto marcado a ferro. 150 PO',
    'Assassino procurado. 500 PO',
    'Criança sumida; a família paga. 50 PO',
    'Desertor da guarda. 200 PO',
    'Falsário de moedas reincidente. 1.500 PO',
    'Chefe de um bando de saqueadores. 1.000 PO',
    'Anão fugido da prisão, armado e perigoso. 700 PO',
    'Pirata de renome. 5.000 PO',
    'Bruxa acusada de feitiçaria. 1.000 PO',
    'Traidor do reino. 3.000 PO e um título de nobreza',
    'Ladrão de joias acrobata. 300 PO',
    'Desertor que matou o próprio capitão. 1.500 PO, vivo ou morto',
    'Cultista fugido, com marcas estranhas no corpo. 800 PO',
    'Contrabandista de especiarias raras. 700 PO',
    'Alquimista sumido depois de uma explosão suspeita. 1.500 PO',
    'Forasteiro suspeito de espionagem. 1.000 PO',
    'Incendiário foragido. 500 PO',
    'Chefe de bando lendária. 5.000 PO, viva ou morta',
  ]),
};

/// Tabela 2.7: coluna sorteada com 1d4, Guia Urbano p. 31.
const colunaQuadroAnuncios = TabelaUrbana<String>(
  nome: 'Tabela 2.7 Quadro de Anúncios & Serviços (coluna)',
  pagina: 31,
  dado: '1d4',
  faixas: [
    FaixaUrbana.unico(1, 'Serviços Oferecidos'),
    FaixaUrbana.unico(2, 'Propostas de Emprego'),
    FaixaUrbana.unico(3, 'Decretos Locais'),
    FaixaUrbana.unico(4, 'Procura-se'),
  ],
);
