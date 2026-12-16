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
      'Um culto secreto se reúne sob o antigo poço da praça do mercado.',
    ),
    FaixaUrbana.unico(
      2,
      'O barão planeja dobrar os impostos no próximo inverno.',
    ),
    FaixaUrbana.unico(3, 'Um monstro foi visto rondando os esgotos da cidade.'),
    FaixaUrbana.unico(
      4,
      'Mercadores dizem que ouro maldito chegou no último navio.',
    ),
  ],
);

/// Verdadeiro ou Falso: "assuma que existem 1–2 chances em 1d6 de um rumor
/// ser falso", Guia Urbano p. 19.
const int chanceRumorFalsoEm1d6 = 2;

/// Estrutura da frase do Sussurro com as 10 Pistas, Guia Urbano p. 20.
const String modeloSussurro =
    '“Dizem que [SUJEITO] da [FACÇÃO] planeja [AÇÃO] contra [ALVO] da '
    '[FACÇÃO], porque [MOTIVO], mas [REVIRAVOLTA] pode fazer com que '
    '[CONSEQUÊNCIA]. Segundo [FONTE], isso tudo começou por causa de '
    '[ORIGEM].”';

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
/// Guia Urbano pp. 32–33. "Sempre existirá em qualquer taverna ao menos
/// 1d4+1 anúncios com utilidades diversas" (p. 31).
final Map<int, TabelaUrbana<String>> tabelaQuadroAnuncios = {
  1: _quadro(1, const [
    'Curandeira e Parteira oferece seus serviços.',
    'Venda de mapas da região',
    'Aulas de idiomas. Ensina-se élfico e anão.',
    'Serviços de adivinhação e leitura de mãos',
    'Venda de unguentos e pomadas',
    'Ferreiro faz reparos rápidos em armas e armaduras',
    'Ensino de esgrima básica',
    'Cura mágica por clérigo viajante',
    'Tradição local de descobrir genealogias familiares',
    'Alquimista compra ingredientes raros',
    'Ofereço transporte marítimo ou fluvial nesta cidade.',
    'Escriba e tradutor redige cartas e documentos',
    'Curandeiro troca ervas por favores',
    'Treinador de animais oferece adestramento',
    'Comerciante troca armas usadas por mantimentos',
    'Oferece serviço de guarda-costas e segurança',
    'Serviço de transporte de carroças e cuidados com animais',
    'Avalia-se obras de arte e joias sem compromisso.',
    'Compro ouro!',
    'Serviço de Guia na cidade. Conheço tudo e todos.',
  ]),
  2: _quadro(2, const [
    'Precisa-se de carregadores para descarregar navios',
    'Contratam-se guardas para caravana em viagem.',
    'Contrata-se Caçadores para eliminar lobos em aldeia',
    'Precisa-se de batedores para explorar pântano',
    'Contratam-se músicos para festival local',
    'Precisa-se de trabalhadores para construção de muralha',
    'Contratam-se aventureiros para escoltar mercador',
    'Busca-se exploradores para mina recém-descoberta',
    'Precisa-se de mensageiro rápido e discreto',
    'Contratam-se pescadores e marinheiros para expedição',
    'Precisa-se de guardas para proteger um baile nobre',
    'Busca-se trabalhadores para limpar esgoto da cidade',
    'Contratam-se aventureiros para escoltar um clérigo',
    'Precisa-se de vigias noturnos para docas',
    'Busca-se mão de obra para minas de sal',
    'Precisa-se de escolta para transporte de prisioneiro',
    'Contratam-se aventureiros para exploração de caverna',
    'Precisa-se de aventureiros para caçar trolls',
    'Contrata-se soldados para obter carcaças de monstros',
    'Contratam-se aventureiros para investigar catacumbas',
  ]),
  3: _quadro(3, const [
    'Nova lei obriga registro de aventureiros na cidade.',
    'Aumento dos impostos para o próximo mês',
    'Nova taxa de entrada na cidade entra em vigor amanhã.',
    'Proibido portar armas no mercado',
    'Fica decretado o aumento no imposto sobre bebidas',
    'Restrição de viagens sem salvo-conduto',
    'Decreto sobre toque de recolher após o pôr do sol no distrito',
    'Decreto sobre registro obrigatório de estrangeiros',
    'Imposto extra sobre mercadores de fora',
    'Aumento de pena para o crime de brigas em tavernas',
    'Execução pública anunciada para amanhã',
    'Lei de proibição de cultos não oficiais',
    'Decreto de censura a bardos e músicas subversivas',
    'Restrição sobre o porte de magia em público',
    'Fica proibido beber em público e fora dos estabelecimentos próprios',
    'Julgamento de criminoso marcado para daqui a dois dias',
    'Decreto de confisco de bens de traidores',
    'Lei de execução sumária para ladrões de estrada',
    'Estabelece taxa para entrada de estrangeiros na cidade',
    'Decreto de execução por enforcamento anunciado',
  ]),
  4: _quadro(4, const [
    'Gatinho gordo, malhado e cego de um olho chamado Alfredo. 5 PP',
    'Criminoso fugitivo acusado de roubo a templo. 100 PO',
    'Mulher fugitiva com marcas de ferro no rosto. 150 PO',
    'Assassino procurado. 500 PO',
    'Criança desaparecida, família oferece recompensa. 50 PO',
    'Desertor da guarda. 200 PO',
    'Criminoso reincidente de falsificação de moedas. 1.500 PO',
    'Bandido líder de grupo de saqueadores. 1.000 PO',
    'Prisioneiro anão. Fugitivo, perigoso e armado. 700 PO',
    'Pirata famoso com grande recompensa. 5.000 PO',
    'Bruxa procurada por feitiçaria. 1.000 PO',
    'Foragido acusado de trair o reino. Oferece-se título de nobreza. '
        '3.000 PO',
    'Ladrão de joias com habilidades acrobáticas. 300 PO',
    'Desertor acusado de matar seu capitão. 1.500 PO, vivo ou morto',
    'Cultista fugitivo com sinais estranhos no corpo. 800 PO',
    'Contrabandista de especiarias raras. 700 PO',
    'Alquimista fugitivo após explosão suspeita. 1.500 PO',
    'Estrangeiro misterioso acusado de espionagem. 1.000 PO',
    'Criminoso incendiário em fuga. 500 PO',
    'Criminosa lendária e chefe de Bando. 5.000 PO, viva ou morta',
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
