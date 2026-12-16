// tables/urban/construcao_tables.dart
//
// Construções Abandonadas do OD2 Guia de Campanha Urbana (pp. 55–57).

import 'tabela_urbana.dart';

/// Procurando: chance em 1d6 de encontrar uma construção abandonada,
/// por Status do distrito, Guia Urbano p. 55.
const Map<int, int> chanceProcurarConstrucaoEm1d6 = {
  5: 1,
  4: 2,
  3: 3,
  2: 4,
  1: 5,
};

/// Ocupação: chance em 1d6 de a construção abandonada estar ocupada,
/// por Status do distrito, Guia Urbano p. 56.
const Map<int, int> chanceOcupacaoConstrucaoEm1d6 = {
  5: 1,
  4: 2,
  3: 3,
  2: 4,
  1: 5,
};

/// Tabela 2.16 Gerando Construções Abandonadas — Ocupantes (1d6),
/// Guia Urbano p. 57. Ignorada se a construção não estiver ocupada.
final construcaoOcupantes = TabelaUrbana<String>.sequencial(
  nome: 'Tabela 2.16 Gerando Construções Abandonadas (Ocupantes)',
  pagina: 57,
  dado: '1d6',
  valores: const [
    '1d6 crianças brincando no local',
    '1d4 famílias de sem-teto com 3d8 pessoas',
    '1d2+1 mendigos bêbados dormindo',
    '1d4 caçadores de sucata',
    '2d4 bandidos escondidos no prédio',
    '1d4 seguranças protegendo a construção',
  ],
);

/// Tabela 2.16 Gerando Construções Abandonadas — Andares (1d6),
/// Guia Urbano p. 57.
final construcaoAndares = TabelaUrbana<String>.sequencial(
  nome: 'Tabela 2.16 Gerando Construções Abandonadas (Andares)',
  pagina: 57,
  dado: '1d6',
  valores: const [
    'Um andar térreo',
    'Andar térreo mais um subsolo',
    'Dois andares',
    'Dois andares mais um subsolo',
    'Três andares',
    'Três andares mais um subsolo',
  ],
);

/// Tabela 2.16 Gerando Construções Abandonadas — Antes do Abandono (1d6),
/// Guia Urbano p. 57.
final construcaoAntesDoAbandono = TabelaUrbana<String>.sequencial(
  nome: 'Tabela 2.16 Gerando Construções Abandonadas (Antes do Abandono)',
  pagina: 57,
  dado: '1d6',
  valores: const [
    'Cortiço de residências',
    'Residência',
    'Residência',
    'Residência',
    'Comercial/Oficina',
    'Prédio Público',
  ],
);

/// Tabela 2.16 Gerando Construções Abandonadas — Estado Geral (1d6),
/// Guia Urbano p. 57.
final construcaoEstadoGeral = TabelaUrbana<String>.sequencial(
  nome: 'Tabela 2.16 Gerando Construções Abandonadas (Estado Geral)',
  pagina: 57,
  dado: '1d6',
  valores: const [
    'Devastado: pisos e teto já desabados. Apenas paredes externas estão '
        'de pé.',
    'Destruído: apenas o andar mais inferior está de pé para ser habitado.',
    'Péssimo: muito destruído, com andares isolados do térreo pela queda '
        'de escadas.',
    'Regular: andar mais baixo tomado por escombros e lixo, mas ainda '
        'habitável.',
    'Ruim: ainda inteiro, mas escadas, pisos e telhado podem desabar a '
        'qualquer momento.',
    'Decadente: ainda habitável e com estrutura firme, porém muito sujo e '
        'fétido.',
  ],
);

/// Resultado da coluna Coisas Encontradas que manda jogar na coluna
/// Coisas Especiais Encontradas.
const String jogueCoisasEspeciais =
    'Jogue 1d6 na Coluna Coisas Especiais Encontradas';

/// Tabela 2.16 Gerando Construções Abandonadas — Coisas Encontradas (1d6),
/// Guia Urbano p. 57.
final construcaoCoisasEncontradas = TabelaUrbana<String>.sequencial(
  nome: 'Tabela 2.16 Gerando Construções Abandonadas (Coisas Encontradas)',
  pagina: 57,
  dado: '1d6',
  valores: const [
    'Ninho com 2d10 Ratos',
    'Cadáver amarrado de um corpo humano em estado avançado de '
        'decomposição.',
    'Parede com riscos em carvão com várias contagens e caralhinhos '
        'pichados por cima',
    'Documentos antigos em péssimo estado de conservação e praticamente '
        'ilegíveis.',
    'Bancos arrumados em círculo em torno de um altar secreto de alguma '
        'divindade proibida.',
    jogueCoisasEspeciais,
  ],
);

/// Tabela 2.16 Gerando Construções Abandonadas — Coisas Especiais
/// Encontradas (1d6), Guia Urbano p. 57.
final construcaoCoisasEspeciais = TabelaUrbana<String>.sequencial(
  nome:
      'Tabela 2.16 Gerando Construções Abandonadas '
      '(Coisas Especiais Encontradas)',
  pagina: 57,
  dado: '1d6',
  valores: const [
    'Passagem secreta que leva a um Acesso aos esgotos (ver página 50)',
    'Caixote com 1d4 frascos de poções escondidos sob escombros.',
    'Buraco na parede que esconde uma algibeira com 2d8 PC, 1d6 PP e '
        '1d4 PO',
    'Livro de Contas com registros recentes com 2d10 x 10 PO ainda '
        'cobráveis.',
    'Baú com trajes nobres em ótimo estado de conservação no valor de '
        '300 PO',
    'O estoque secreto de contrabandistas no valor de 500 PO, armazenado '
        'em caixotes e barris.',
  ],
);
