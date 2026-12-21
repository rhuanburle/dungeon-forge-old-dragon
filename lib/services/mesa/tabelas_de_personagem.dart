// services/mesa/tabelas_de_personagem.dart
//
// Tabelas de nome, aparência, personalidade e histórico do OD2: Livro I,
// Tabelas 4.1 a 4.3 (p. 52 a 54), e Livro II, Tabelas 4.1 a 4.3 (p. 38 a
// 41). Só os nomes das entradas; as regras de uso ficam em npc.dart.

/// Raças da Tabela 4.1 do Livro II (p. 38).
enum RacaNpc {
  humano('Humano'),
  elfo('Elfo'),
  anao('Anão'),
  halfling('Halfling'),
  meioElfo('Meio-elfo'),
  gnomo('Gnomo');

  final String rotulo;
  const RacaNpc(this.rotulo);

  /// Tabela A3.1 do Livro II (p. 149): 1 halfling, 2 anão, 3 elfo, 4 a 6
  /// humano; no 1d8, 7 meio-elfo e 8 gnomo.
  static RacaNpc daTabelaA31(int dado) => switch (dado) {
    1 => halfling,
    2 => anao,
    3 => elfo,
    <= 6 => humano,
    7 => meioElfo,
    _ => gnomo,
  };
}

enum SexoNpc {
  masculino('Masculino'),
  feminino('Feminino');

  final String rotulo;
  const SexoNpc(this.rotulo);
}

/// Livro II, Tabela 4.1 Nome do Personagem (p. 38): prefixo e sufixo, cada
/// um no seu 1d6.
const Map<RacaNpc, Map<SexoNpc, List<(String, String)>>> nomesDoLivroII = {
  RacaNpc.humano: {
    SexoNpc.masculino: [
      ('Adan', 'mut'),
      ('Drus', 'kic'),
      ('Ger', 'old'),
      ('Hag', 'ton'),
      ('Bar', 'bert'),
      ('Wol', 'van'),
    ],
    SexoNpc.feminino: [
      ('Ag', 'lian'),
      ('Ora', 'frig'),
      ('Val', 'allia'),
      ('Ja', 'gahr'),
      ('Bertha', 'line'),
      ('Ma', 'cia'),
    ],
  },
  RacaNpc.elfo: {
    SexoNpc.masculino: [
      ('Ade', 'ildir'),
      ('Fhi', 'lad'),
      ('Dago', 'ras'),
      ('Edra', 'gor'),
      ('Ithi', 'llas'),
      ('Orga', 'nos'),
    ],
    SexoNpc.feminino: [
      ('Ano', 'niel'),
      ('Cala', 'dal'),
      ('Era', 'nrill'),
      ('Glora', 'wend'),
      ('More', 'dis'),
      ('Tana', 'thil'),
    ],
  },
  RacaNpc.anao: {
    SexoNpc.masculino: [
      ('Bar', 'mir'),
      ('Dro', 'dúk'),
      ('Gil', 'than'),
      ('Kra', 'mut'),
      ('Ruk', 'goum'),
      ('Thur', 'dain'),
    ],
    SexoNpc.feminino: [
      ('Atk', 'ilika'),
      ('Drav', 'ugna'),
      ('Mith', 'ielak'),
      ('Ruth', 'anak'),
      ('Thov', 'alia'),
      ('Vir', 'ina'),
    ],
  },
  RacaNpc.halfling: {
    SexoNpc.masculino: [
      ('Ad', 'abo'),
      ('Dr', 'odo'),
      ('Id', 'ildo'),
      ('Gr', 'igi'),
      ('Pl', 'epin'),
      ('Tr', 'uzo'),
    ],
    SexoNpc.feminino: [
      ('Ce', 'lida'),
      ('Fi', 'bille'),
      ('La', 'rla'),
      ('Mi', 'tine'),
      ('Sa', 'lne'),
      ('Ve', 'zy'),
    ],
  },
  RacaNpc.meioElfo: {
    SexoNpc.masculino: [
      ('Adan', 'ildir'),
      ('Drus', 'lad'),
      ('Ger', 'ras'),
      ('Hag', 'gor'),
      ('Bar', 'llas'),
      ('Wol', 'nos'),
    ],
    SexoNpc.feminino: [
      ('Ano', 'lian'),
      ('Cala', 'frig'),
      ('Era', 'allia'),
      ('Glora', 'gahr'),
      ('Mora', 'line'),
      ('Tana', 'cia'),
    ],
  },
  RacaNpc.gnomo: {
    SexoNpc.masculino: [
      ('Bur', 'blop'),
      ('Her', 'don'),
      ('Lak', 'gell'),
      ('Nir', 'kas'),
      ('See', 'min'),
      ('Val', 'puk'),
    ],
    SexoNpc.feminino: [
      ('Ari', 'ani'),
      ('Kia', 'in'),
      ('Min', 'ila'),
      ('Pad', 'lia'),
      ('Taw', 'ana'),
      ('Zan', 'ara'),
    ],
  },
};

/// Livro II, Tabela 4.2 Personalidade de Personagem (p. 39): quatro
/// colunas de 19 traços; o 20 manda jogar mais duas vezes.
const List<List<String>> personalidadeDoLivroII = [
  [
    'Ajuizado',
    'Alerta',
    'Amigável',
    'Amoroso',
    'Ansioso',
    'Apressado',
    'Arrogante',
    'Asseado',
    'Assertivo',
    'Astuto',
    'Atento',
    'Bagunceiro',
    'Calculista',
    'Calmo',
    'Cáustico',
    'Charmoso',
    'Complacente',
    'Compulsivo',
    'Crítico',
  ],
  [
    'Delicado',
    'Desastrado',
    'Desconfiado',
    'Descuidado',
    'Desinibido',
    'Disciplinado',
    'Distraído',
    'Dramático',
    'Egoísta',
    'Elegante',
    'Empático',
    'Enganoso',
    'Espirituoso',
    'Excêntrico',
    'Falso',
    'Franco',
    'Frio',
    'Galanteador',
    'Ganancioso',
  ],
  [
    'Gentil',
    'Gracioso',
    'Grosso',
    'Humilde',
    'Idealista',
    'Imprevisível',
    'Indeciso',
    'Indiferente',
    'Intenso',
    'Irritante',
    'Livre',
    'Lunático',
    'Mentiroso',
    'Medroso',
    'Metódico',
    'Modesto',
    'Mórbido',
    'Nervoso',
    'Niilista',
  ],
  [
    'Obediente',
    'Objetivo',
    'Orgulhoso',
    'Otimista',
    'Ousado',
    'Paciente',
    'Pessimista',
    'Preguiçoso',
    'Racional',
    'Relaxado',
    'Romântico',
    'Rude',
    'Saudável',
    'Sério',
    'Sujo',
    'Teimoso',
    'Tenso',
    'Tímido',
    'Vaidoso',
  ],
];

/// Livro II, Tabela 4.3 Característica Física de Personagem (p. 41).
const List<List<String>> aparenciaDoLivroII = [
  [
    'Alto',
    'Baixo',
    'Banguela',
    'Barba',
    'Beiços grandes',
    'Bigodes',
    'Brincos',
    'Cabelo branco',
    'Cabelo castanho',
    'Cabelo curto',
    'Cabelo loiro',
    'Cabelo preto',
    'Cabelos cacheados',
    'Cabelos crespos',
    'Cabelos grisalhos',
    'Cabelos lisos',
    'Cabelos longos',
    'Cabelos ruivos',
    'Calvo',
  ],
  [
    'Careca',
    'Careca com trança',
    'Cicatriz',
    'Corcunda',
    'Cova no queixo',
    'Dentes podres',
    'Dentuço',
    'Escarificação',
    'Fanho',
    'Franzino',
    'Gago',
    'Gordo',
    'Heterocromia',
    'Jovem',
    'Lábio leporino',
    'Lábios finos',
    'Magro',
    'Manco',
    'Mandíbula quadrada',
  ],
  [
    'Maneta',
    'Marca de nascença',
    'Mecha no cabelo',
    'Monocelha',
    'Musculoso',
    'Nariz aquilino',
    'Nariz torto',
    'Obeso',
    'Olho vazado',
    'Olhos amendoados',
    'Olhos puxados',
    'Olhos saltados',
    'Ombros largos',
    'Orelhas de abano',
    'Pálido',
    'Parrudo',
    'Pé torto',
    'Pele amarela',
    'Pele branca',
  ],
  [
    'Pele morena',
    'Pele preta',
    'Peludo',
    'Perfumado',
    'Pés grandes',
    'Pescoço longo',
    'Piercings',
    'Pintas',
    'Prognata',
    'Rouco',
    'Sardas',
    'Seis dedos',
    'Sem pescoço',
    'Tatuagem',
    'Unhas compridas',
    'Velho',
    'Verrugas',
    'Vesgo',
    'Vitiligo',
  ],
];

/// Uma tabela do Livro I com três colunas de 1d6, em que o 6 manda à
/// coluna especial, e a coluna especial com seis entradas.
class TabelaDeTracosLivroI {
  final String nome;
  final int pagina;

  /// Nome de cada uma das três primeiras colunas.
  final List<String> colunas;

  /// Cinco entradas de cada uma das três primeiras colunas (1 a 5).
  final List<List<String>> entradas;

  /// As seis entradas da coluna especial.
  final List<String> especial;

  const TabelaDeTracosLivroI({
    required this.nome,
    required this.pagina,
    required this.colunas,
    required this.entradas,
    required this.especial,
  });
}

/// Livro I, Tabela 4.1 Aparência (p. 52).
const aparenciaDoLivroI = TabelaDeTracosLivroI(
  nome: 'Livro I, Tabela 4.1',
  pagina: 52,
  colunas: ['Corpo', 'Cabelos', 'Geral'],
  entradas: [
    ['Alto', 'Baixo', 'Musculoso', 'Franzino', 'Gordo'],
    ['Careca', 'Calvo', 'Cabelos raspados', 'Cabelos curtos', 'Cabelos longos'],
    ['Barba ou bigode', 'Moreno', 'Pálido', 'Jovem', 'Velho'],
  ],
  especial: [
    'Horrível',
    'Feio',
    'Mais um na multidão',
    'Bem afeiçoado',
    'Bonito',
    'Lindo',
  ],
);

/// Livro I, Tabela 4.2 Personalidade (p. 53).
const personalidadeDoLivroI = TabelaDeTracosLivroI(
  nome: 'Livro I, Tabela 4.2',
  pagina: 53,
  colunas: ['Sobre si mesmo', 'Sobre outras pessoas', 'Sobre todo o resto'],
  entradas: [
    ['Alerta', 'Distraído', 'Calmo', 'Agitado', 'Indeciso'],
    ['Gentil', 'Grosso', 'Desconfiado', 'Tímido', 'Extrovertido'],
    ['Otimista', 'Pessimista', 'Perfeccionista', 'Teimoso', 'Vaidoso'],
  ],
  especial: [
    'Modesto',
    'Egoísta',
    'Humilde',
    'Galanteador',
    'Idealista',
    'Excêntrico',
  ],
);

/// Livro I, Tabela 4.3 Histórico (p. 54): quatro colunas de 1d6, que
/// preenchem as lacunas dos seis modelos de frase das p. 53 e 54.
const Map<String, List<String>> historicoDoLivroI = {
  'Lugar': [
    'numa fazenda nos campos',
    'numa pequena e distante vila',
    'numa grande e importante cidade',
    'numa vila à beira do mar',
    'numa aldeia nas montanhas',
    'numa pequena cidade no meio da floresta',
  ],
  'Motivo': [
    'ficar rico e poderoso',
    'vingar seu passado',
    'trazer glória e fama',
    'matar a curiosidade sobre o mundo',
    'tentar dar uma vida melhor aos seus descendentes',
    'realizar seu sonho de ser um herói',
  ],
  'Família': [
    'família muito pobre de camponeses',
    'família de comerciantes',
    'família de fazendeiros',
    'família disfuncional',
    'família adotiva',
    'família de nobres falidos',
  ],
  'Tragédia': [
    'um ataque de orcs e goblins',
    'uma guerra sanguinária',
    'um erro judiciário',
    'um terremoto misterioso',
    'uma experiência mágica',
    'uma epidemia de peste',
  ],
};
