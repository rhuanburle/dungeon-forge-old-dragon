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
    'Devastado: só restam as paredes de fora; piso e teto ruíram.',
    'Destruído: só o térreo ainda serve de abrigo.',
    'Péssimo: as escadas caíram e os andares de cima ficaram isolados.',
    'Regular: térreo cheio de entulho e lixo, mas dá para ficar.',
    'Ruim: de pé, mas escada, piso e telhado podem ceder a qualquer hora.',
    'Decadente: firme e habitável, só que imundo e fedendo.',
  ],
);

/// Resultado da coluna Coisas Encontradas que manda jogar na coluna
/// Coisas Especiais Encontradas.
const String jogueCoisasEspeciais = 'Role 1d6 em Coisas Especiais';

/// Tabela 2.16 Gerando Construções Abandonadas — Coisas Encontradas (1d6),
/// Guia Urbano p. 57.
final construcaoCoisasEncontradas = TabelaUrbana<String>.sequencial(
  nome: 'Tabela 2.16 Gerando Construções Abandonadas (Coisas Encontradas)',
  pagina: 57,
  dado: '1d6',
  valores: const [
    'Ninho com 2d10 Ratos',
    'Corpo humano amarrado, já bem podre',
    'Parede rabiscada a carvão: contagens e desenhos obscenos por cima',
    'Papéis velhos, esfarelando, quase impossíveis de ler',
    'Bancos em roda diante de um altar escondido a um deus proibido',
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
    'Passagem oculta para um Acesso aos esgotos (p. 50)',
    'Sob o entulho, um caixote com 1d4 poções',
    'Algibeira escondida num buraco da parede: 2d8 PC, 1d6 PP e 1d4 PO',
    'Livro de contas com dívidas recentes; dá para cobrar 2d10 x 10 PO',
    'Baú de roupas nobres bem conservadas, valendo 300 PO',
    'Esconderijo de contrabandistas: caixotes e barris valendo 500 PO',
  ],
);
