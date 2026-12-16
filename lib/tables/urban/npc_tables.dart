// tables/urban/npc_tables.dart
//
// Tabela 1.2 Classe Social do OD2 Guia de Campanha Urbana.
// "Jogue 1d100 na primeira coluna e realize o desdobramento de resultados
// nas colunas seguintes correspondentes" (p. 15).

import 'tabela_urbana.dart';

/// Tabela 1.2 Classe Social — coluna Classe Social (1d100),
/// Guia Urbano p. 16.
const tabelaClasseSocial = TabelaUrbana<String>(
  nome: 'Tabela 1.2 Classe Social',
  pagina: 16,
  dado: '1d100',
  faixas: [
    FaixaUrbana.unico(1, 'Condenado'),
    FaixaUrbana(2, 98, 'Homem Livre'),
    FaixaUrbana.unico(99, 'Membro do Clero'),
    FaixaUrbana.unico(100, 'Nobreza'),
  ],
);

/// Tabela 1.2 Classe Social — coluna Homens Livres (1d100),
/// Guia Urbano p. 16.
const tabelaHomensLivres = TabelaUrbana<String>(
  nome: 'Tabela 1.2 Classe Social (Homens Livres)',
  pagina: 16,
  dado: '1d100',
  faixas: [
    FaixaUrbana(1, 25, 'Agricultor'),
    FaixaUrbana(26, 79, 'Trabalhador Livre'),
    FaixaUrbana(80, 89, 'Soldado'),
    FaixaUrbana(90, 94, 'Artesão'),
    FaixaUrbana(95, 98, 'Comerciante'),
    FaixaUrbana.unico(99, 'Funcionários da Coroa'),
    FaixaUrbana.unico(100, 'Aventureiros de Carreira'),
  ],
);

/// Tabela 1.2 Classe Social — coluna Clero (1d100), Guia Urbano p. 16.
const tabelaClero = TabelaUrbana<String>(
  nome: 'Tabela 1.2 Classe Social (Clero)',
  pagina: 16,
  dado: '1d100',
  faixas: [
    FaixaUrbana(1, 10, 'Sacerdotes não Ordenados'),
    FaixaUrbana(11, 99, 'Sacerdotes Ordenados'),
    FaixaUrbana.unico(100, 'Alto Clero'),
  ],
);

/// Tabela 1.2 Classe Social — coluna Nobreza (1d100), Guia Urbano p. 16.
const tabelaNobreza = TabelaUrbana<String>(
  nome: 'Tabela 1.2 Classe Social (Nobreza)',
  pagina: 16,
  dado: '1d100',
  faixas: [
    FaixaUrbana(1, 90, 'Nobres sem Terra (Sir/Lady)'),
    FaixaUrbana(91, 97, 'Baixa Nobreza (Barão/Baroneza)'),
    FaixaUrbana(98, 99, 'Alta Nobreza (Duque/Duquesa)'),
    FaixaUrbana.unico(100, 'Membro da Família Real'),
  ],
);

/// Coluna de desdobramento de cada classe social da Tabela 1.2, p. 16.
/// O Condenado não possui coluna de desdobramento.
const Map<String, TabelaUrbana<String>> desdobramentoClasseSocial = {
  'Homem Livre': tabelaHomensLivres,
  'Membro do Clero': tabelaClero,
  'Nobreza': tabelaNobreza,
};
