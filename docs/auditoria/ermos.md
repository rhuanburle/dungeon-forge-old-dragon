# Auditoria: módulo Ermos (exploração de Hex) vs. OD2 Guia de Campanha: Ermos

Livro: `OD2 Guia de Campanha – Ermos DIGITAL.pdf`. Página impressa = página do PDF − 2 (ex.: PDF 51 = p. 49).
Código: `lib/services/exploration_service.dart` (abaixo, "svc"), `lib/enums/exploration_enums.dart`, `lib/services/exploration/*.dart`, `lib/services/exploration_basic/*.dart`, e a tela `lib/presentation/features/ermos/ermos_page.dart` (para ver qual caminho de código é usado de fato).

Severidade: **REGRA** = regra/valor errado que muda o resultado; **FALTA** = regra, entrada ou rolagem seguinte ausente; **TEXTO** = erro de digitação ou de redação que não muda a mecânica.

## Problemas estruturais (afetam várias tabelas)

| # | Onde | O que acontece no app | Livro | Sev. |
|---|---|---|---|---|
| S1 | `ermos_page.dart:103-105` | Perigo natural é sempre gerado com `TerrainType.forests`. As outras 7 colunas da 4.38 nunca aparecem na UI | 4.38: "Jogue 1d6 para descobrir o perigo natural encontrado de acordo com o terreno atual" (PDF 75 / p. 73) | REGRA |
| S2 | `svc:5495` | Tribo (via Covil) sempre usa `TerrainType.forests` | 4.23 tem uma coluna por terreno (PDF 63 / p. 61) | REGRA |
| S3 | `lib/enums/table_enums.dart:415` | `TerrainType` não tem Oceano; o código usa `subterranean` como "Oceano" em 4.23/4.38 | Oceano é coluna em 4.23, 4.32 e 4.38 | REGRA |
| S4 | vários | Tabelas de várias colunas resolvidas com **um só d6** para todas as colunas (resultado "na diagonal"): 4.16 (`dungeon_cave_basic.dart` entry+inhabitant), 4.21 (`burrow_nest_camp_basic.dart` owner+characteristic), 4.31 (`castle_fort_basic.dart:13-18`, `svc:511-516`), 4.33 (`svc:2714`), 4.34 (`svc:4898`), 4.35 (`svc:4919`), 4.41 (`civilization_detailed.dart:6-19`, `techRoll` em 7 colunas) | Regra geral explícita em 4.4 e 4.13: "Lance 1d6 … vezes … comparando cada resultado com uma coluna" (PDF 51 / p. 49; PDF 57 / p. 55). 4.31 e 4.35 trazem notas que só fazem sentido com uma rolagem por coluna: "Castelos Abandonados não possuem Lordes nem Guarnição" (PDF 70 / p. 68) e "Templos e Santuários Abandonados não possuem Seguidores nem Liderança" (PDF 73 / p. 71). Com um d6 só, a linha 1 da 4.31 sempre dá "Abandonado + Humano nobre + 1d6x10" | REGRA (4.31, 4.34, 4.35, 4.41); 4.16, 4.21, 4.33: ver INCERTOS |
| S5 | `svc:159,178,197` (`generateObject/Vestige/Ossuary`), `svc:114` (`generateRuin`) | O campo `details` é tirado de novo da coluna do subtipo usando o **dado do tipo**, e por isso mostra um item diferente (e contraditório) do campo `subtype/detail/size`, que vem do dado próprio | A 2ª rolagem vai na coluna do tipo: é um item só | REGRA |
| S6 | `svc:4031` `_getRuinDefenses`; `svc:3433` | Ruína ganha "Defesas", que são uma 3ª rolagem na mesma coluna da 4.5. A UI mostra isso como "Defesas da ruína" | A 4.5 tem só Tipo + uma coluna por tipo; não existe "defesas" (PDF 53 / p. 51) | REGRA (campo inventado) |

## Divergências por tabela

### Teste de Explorar / 4.3 Tipo de Descoberta (PDF 48 e 51 / p. 46 e 49)
- **`svc:65`** `final maxValue = isWilderness ? 6 : 8;`: em área civilizada, a chance de descoberta passa a ser 1 em 1d8. Livro: "Existe 1 chance em 1d6 de que algo seja descoberto no Hex" (sempre). O d8 serve **só** para a tabela 4.3: "Se a exploração está ocorrendo em locais onde há alguma presença de civilização … use 1d8 em vez de 1d6". **REGRA**. Os testes `exploration_service_test.dart:27,52` ("1 chance em 1d8 de descobrir algo…") reforçam o erro e precisam ser corrigidos junto.
- `_getDiscoveryType` (`svc:600`): 1 Ancestrais, 2 Covis, 3 Rios/Estradas/Ilhas, 4 Castelos, 5 Templos, 6 Perigos, 7-8 Civilização. **Correto.**
- O procedimento básico (4.1 Ações de Viagem, 4.2/4.2A Terreno e Periculosidade, navegação, teste de encontro por periculosidade 1 / 1-2 / 1-3 em 1dX) **não existe** no app. **FALTA** (fora das tabelas citadas no código, mas é o núcleo do capítulo, PDF 47-50 / p. 45-48).

### 4.4 Coisa Ancestral (PDF 52 / p. 50)
- `exploration_enums.dart:51` `stone('Pedra')`. Livro: "...Pedras". **TEXTO**.
- O material ("…Detalhe") só se aplica quando a Condição termina em "…" (linhas 1-3). O app sempre rola e mostra o material (ex.: "Dentro de uma caverna / Cinzas"). **REGRA (menor)**.
- O guardião fica só no tipo ("Gigantes"), sem a rolagem na coluna da A1.1 (`svc:3387`, caminho da UI). Livro: "Para Guardiões, ver tabela A1.1". **FALTA**.

### 4.5 Ruínas (PDF 53 / p. 51)
- Todas as 36 células estão iguais ao livro (Casa, Vila 2d4…8d6, Cidade 10d6…30d6 + muralha + forte, Forte, Castelo, Templo).
- Problemas: S5 (`details` usa o dado do tipo) e S6 ("Defesas" inventadas).

### 4.6 Relíquias + 4.7 Detalhando (PDF 53-54 / p. 51-52)
- **`relics_basic.dart:9` / `svc:132`**: o item usa `typeRoll` como linha, então cada tipo sempre dá o mesmo item (Ferramentas→Escada, Mecanismos→Balança, Tumbas→Pira, Armaduras→Cota de malha, Armas→Espada longa, Recipientes→Sacos de couro). **REGRA**.
- **Caminho da UI (`svc:3451`)**: nem rola o item da 4.6; mostra só o tipo + "condição". **FALTA**.
- `_getRelicCondition` (`svc:4149`) usa sempre a coluna "Armas e Armaduras" da 4.7, inclusive para Recipientes (que têm coluna própria: "totalmente vazio / comida estragada / … / tesouro do tipo B / item mágico") e para Ferramentas, Mecanismos e Tumbas (que não têm "…" e não vão para a 4.7). **REGRA**.
- `_getMagicalItemForRelic` (`svc:1025`): "mágica" vira um item da 4.12 escolhido com o dado do tipo; recipiente mágico vira item da coluna "Outros" da 4.12. Livro: "...mágica (LB2 para desdobramentos)" / "...com item mágico (LB2 para desdobramentos)". **REGRA (inventado)**.
- Texto da tabela: correto (incluindo "Cota de malha..." nas linhas 3 e 4, que é igual ao livro).

### 4.8 Objetos (PDF 54 / p. 52)
- Valores corretos. Problema: só S5.

### 4.9 Vestígios + 4.10 Fontes (PDF 55 / p. 53)
- **`svc:4362-4364`** coluna Antigos, linhas 5/6 trocadas: o app tem 5 = "Cerâmica", 6 = "Cestos de palha". Livro: 5 = "Cestos de palha", 6 = "Cerâmica". Esse é o caminho usado na UI (`_getVestigeDetail`). A cópia em `svc:1311-1313` está certa. **REGRA (troca de entrada)**.
- "Desenhos rupestres" vs. livro "Desenho rupestres". **TEXTO** (o erro está no livro).
- 4.10 (`svc:6021`, `6040`): fontes, e água 1-4 potável / 5 febre do esgoto / 6 envenenada. **Correto**. Porém: o código aplica a 4.10 a qualquer resultado da coluna Fonte, e só as entradas com "…" (Chafariz, Estátua de mulher, Estátua monstruosa, Nascente, Poço, Gêiser) levam à 4.10. Todas as 6 têm "…", então está OK.

### 4.11 Ossadas (PDF 56 / p. 54)
- Todas as colunas corretas (`svc:5889-6020`). Problema: só S5.

### 4.12 Itens Mágicos (PDF 56 / p. 54)
- Tabela correta em `_getMagical*Power` (`svc:4495-4619`).
- **`svc:4452` `_getMagicalItemPower`**: só trata Armas; os outros 5 tipos retornam `'Poder padrão'`. Essa é a função usada pela UI (`_generateMagicalItemSpecificDetails`, `svc:3515`). Resultado: Armaduras, Poções, Anéis, Hastes e Outros aparecem na tela como "Poder padrão". **REGRA (bug grave)**.

### 4.13 Covil de Monstros (PDF 57 / p. 55)
- Tipo e ocupação (1 Vazio e Abandonado; 2 Vazio 1 em 1d6; 3 Metade 1 em 1d6; 4 Metade 2 em 1d6; 5-6 Ocupado): **corretos**. O nome do enum `halfOccupiedNests` e o comentário "Ninhos têm chance diferente" (`svc:1614`) estão errados: a linha 4 não tem relação com ninhos. **TEXTO**.

### 4.14 Masmorras + 4.15 Salas (PDF 58-59 / p. 56-57)
- Entrada, andares, salas e guardião batem com o livro (1d4, 1d4+1, 1d6+1, 2d6+2, 3d6+3, 5d6+5; 1d4+1 e 1d6+1 andares).
- Livro: salas "**por andar**". O app rola o número de salas uma vez só para a masmorra inteira ("Masmorra com X andares e Y salas", `svc:268`). **REGRA**.
- "1 andar e 1 subnível" vira o inteiro 2, e "2 andares e 1 subnível" vira 3 (`svc:1643`); a ideia de subnível se perde. **TEXTO/menor**.
- `svc:1706`: cada sala rola Especial de forma independente. Livro: "detalhe cada uma das salas determinando **tipo, conteúdo e ocorrência**". A coluna Especial só entra por "Jogue na coluna Especial" (Conteúdo 6). Hoje o app põe Encontro/Armadilha em ~2/3 das salas. **REGRA**.
- Guardião sem rolagem na A1.1. **FALTA**.

### 4.16 Cavernas + 4.17 Detalhando Cavernas (PDF 59-60 / p. 57-58)
- Valores corretos (1d10 Fungo Pigmeu … 1 Dragão; câmaras/fosso 3d6+10 e 1d4+2; túnel 3d6+10 e 1d3; riacho 2d6+1; lago 1d6+1; encruzilhada 1d3).
- `svc:1887`: Câmara pequena "1d6+1 x 1d6+1 metros". O app rola uma vez e usa o mesmo valor nos dois lados (`$size x $size`). **REGRA (menor)**.
- O app gera **uma** câmara só. Livro: "vá abrindo novas câmaras até todas as direções estarem fechadas por um resultado 'Sem Saída'" (PDF 58 / p. 56). **FALTA**.

### 4.18 Tocas / 4.19 Ocupantes / 4.20 Tesouros (PDF 60-61 / p. 58-59)
- Todas as entradas, ocupantes e dados conferidos. **Corretos**. O mapeamento entrada→coluna (Colmeia 3 e 4 → Colmeias Gigantes) está certo.

### 4.21 Ninhos (PDF 62 / p. 60)
- Valores corretos. Dono e característica saem do mesmo dado (ver S4 / INCERTOS).

### 4.22 Acampamentos (PDF 62 / p. 60)
- Valores corretos (2d4x10, 3d10x10, 2d4, 7d6, 2d6; Elfos 2d10x10, Anões 4d10x10).
- `burrow_nest_camp_basic.dart` / `svc:5475`: a coluna "Especial" é sempre rolada e mostrada, mesmo quando o Tipo não é "Especial…" (linha 6). Livro: "Resultados com … são complementados na coluna seguinte". **REGRA**.
- "…Jogue na tabela 4.23" não é resolvido (aparece o texto literal). **FALTA**.

### 4.23 Tribos + 4.24 Detalhando Membros (PDF 63 / p. 61)
- 4.23: todas as 8 colunas batem (Oceano está em `subterranean`, ver S3).
- 4.24, membros: todos corretos.
- **`svc:2405` `_getTribeSoldiers`**: Gnoll, Goblin e Hobgoblin usam "2 a cada 5". Livro: "**1 a cada 5**" para os três. **REGRA**.
- **`svc:2438`**: sempre 1 líder. Livro: Drakold e Kobold têm Líder "-". **REGRA**.
- `svc:2463` Especial do Hobgoblin: só `members ~/ 20`. Livro: "Batedor (1 a cada 20) / Montado (1 a cada 25) / Campeão (1 a cada 25)". O app também não diz o nome do especial (Batedor/Campeão/Cultista). **FALTA**.

### 4.25 Rios, Estradas ou Ilhas (PDF 64 / p. 62)
- As três colunas estão corretas (`svc:2482`).
- **`svc:2567`** `DiceRoller.rollStatic(1, 4) <= 4`: é sempre trilha. Livro: "sempre que uma estrada for descoberta há 1-4 chances de ser apenas uma trilha", ou seja, 1-4 em 1d6. Deveria ser `rollStatic(1, 6) <= 4`. **REGRA**.
- **`svc:490`**: o campo `direction` usa o **mesmo d6 da 4.25**, então a direção fica amarrada ao tipo (oceano 3-6 → sempre "4 para 2"…"6 para 4"). Deveria ser um d6 próprio na 1ª coluna da 4.26/4.27. **REGRA**.

### 4.26 Rios / 4.27 Estradas (PDF 65-66 / p. 63-64)
- Valores corretos (inclusive "Cruza um rio… 1-4 sem ponte / 5-6 com ponte").
- `svc:2560,2589`: Especial é sempre rolado. Livro: "se um resultado Especial… for obtido na coluna Continuação, jogue na coluna Especial". **REGRA (menor)**.

### 4.28 Ilhas / 4.29 Detalhando Ilhas (PDF 67-68 / p. 65-66)
- Corretos (tamanhos 1d6+2 m, 2d10x20, 1d10x10, 5d10x10, 5d10x100, 2d6+5 km; detalhamentos 0/1/1d2/1d3/1d4/1d4+2; todas as colunas da 4.29). A coluna da 4.29 se chama "Guardião" no livro e "Habitantes" no app, mas os valores batem. A rolagem na A1.1 e a referência "Ruínas → tabela 4.5" não são resolvidas. **FALTA (menor)**.

### 4.30 Castelos e Fortes (PDF 69 / p. 67)
- Tipo (1 Paliçada, 2-3 Torre, 4-5 Forte, 6 Castelo) e rumores (3: 1d3; 4-5: 1d3+1; 6: 1d4+1) **corretos**.
- **`svc:2663` `_getCastleFortDetails`**: retorna sempre a linha 1 de cada coluna (Torre = "2 andares", Forte = "1 torre", Castelo = "4 torres, 1d4+1 balestra, 1 fosso", sem "1 muralha 1 barbicão 1 cidadela"). Livro: "Jogue na tabela 4.30 para determinar tipo, tamanhos e defesas de cada tipo": um segundo d6 na coluna do tipo (Paliçada: Pequena sem torres … Grande 4 torres 1 fosso; Torre: 2/3/4/5 andares, 1d6+3, 1d10+3; Forte: …; Castelo Grande: …). **REGRA**.
- **`svc:4654` `_getCastleFortSize`** ("Pequeno…Colossal") e **`svc:4673` `_getCastleFortDefenses`** ("Sem defesas…Fortificações completas") são **inventados**. **REGRA**.

### 4.31 Detalhando Castelos e Fortes (PDF 70 / p. 68)
- Valores corretos: Idade, Condições, Ocupantes, Lorde (Ladrão 1d4+10, Guerreiro 1d6+10, Guerreiro 1d10+10, Clérigo 1d4+10, Mago 1d4+10), Guarnição (1d6…10d6 x10), Especial.
- Uma rolagem só para as 6 colunas (S4), e a nota "Castelos Abandonados não possuem Lordes nem Guarnição" não é aplicada. **REGRA**.
- `generateDetailedCastleFortImpl` (`castle_fort_detailed.dart`) põe "Não especificado" em idade, condição, lorde, guarnição, especial e rumores. **FALTA** (a UI usa `generateCastleFort`).

### 4.32 Outros Ocupantes (PDF 70 / p. 68)
- **`svc:4711`**: não usa o terreno. Usa o d6 como linha e devolve a linha inteira com as 6 colunas ("Planície/Floresta: Gnoll | Colina/Montanha: Orc | …"). Livro: coluna do terreno do Hex (ou d6 na coluna "Terreno" se não houver terreno definido) e depois 1d6 nessa coluna. **REGRA**. O conteúdo das células está correto.

### 4.33 Templos / 4.34 Aspectos / 4.35 Ocupação (PDF 72-73 / p. 70-71)
- 4.33: o caminho da UI (`temple_sanctuary_detailed.dart`) **não mostra** Tamanho, Idade, Condição nem Material. O caminho básico (`svc:2714`) amarra tudo ao tipo. **FALTA**.
- 4.34 (`svc:4898`): um d6 para as 5 colunas. O app sempre mostra "Divindade de Caos" (mesmo com Lei) e as colunas de complemento (Itens/Local) mesmo sem "…". Resultado: "Caos…" sempre dá Demogorgon e nunca Orcus/Arak-Takna. **REGRA**.
- **4.35 (`svc:4919`), Seguidores deslocados uma linha**:

  | d6 | App | Livro |
  |---|---|---|
  | 1 | — | 1d6x10 |
  | 2 | 1d6x10 | 2d6x10 |
  | 3 | 2d6x10 | 3d6x10 |
  | 4 | 3d6x10 | 5d6x10 |
  | 5 | 5d6x10 | 7d6x10 |
  | 6 | 7d6x10 | 10d6x10 |

  Além disso, as linhas 2-3 dão seguidores e liderança a um templo "Abandonado com Guardião", o que contradiz a nota "Templos e Santuários Abandonados não possuem Seguidores nem Liderança". **REGRA**. A liderança (2+1d4, 4+1d6, 5+1d6, 10+2d6, Guardião) está correta.
- `svc:4875` `_getTempleSanctuaryOccupants` (caminho básico): 4-6 = 1d6/2d6/3d6 x10. Errado pelo mesmo motivo. **REGRA**.

### 4.36 Deuses Antigos / 4.37 Nomes (PDF 73-74 / p. 71-72)
- **`svc:4994` `_getAncientDeityAspects`: tabela lida na horizontal (transposta)**.

  | Coluna | App | Livro |
  |---|---|---|
  | Ordem | Fertilidade, Colheita, Magia, Música, Incêndio, Tempestade | Fertilidade, Colheita, Morte, Misericórdia, Conhecimento, "Jogue na coluna Neutra" |
  | Neutro | Morte, Misericórdia, Sexo, Magia, Música, Peste | Magia, Música, Morte, Sexo, Sorte, "Jogue na coluna Caos" |
  | Caos | Conhecimento, Sorte, Dor, Incêndio, Tempestade, Peste | Incêndio, Tempestade, Morte, Peste, Dor, "Jogue na coluna Ordem" |

  **REGRA**.
- "2 aspectos" sempre gera 1 aspecto. **FALTA**.
- Aparência, Animal, Descrição e 4.37 (formato e sílabas A/B/C): **corretos**.

### 4.38 Perigos Naturais (PDF 75 / p. 73)

| Coluna | Linha | App (`svc` bloco) | Livro |
|---|---|---|---|
| Oceano (`subterranean`, `svc:2743`) | 2-6 | Areia movediça, Maré, Miragem, Tsunami, Terremoto | 2 Areia fofa, 3 Areia movediça, 4 Maré repentina, 5 Miragem, 6 Tsunami. Coluna deslocada. **REGRA** |
| Geleira (`svc:2760`) | 5 | Alagados | Miragem. **REGRA** |
| Pântano (`svc:2777`) | 5 | Poço de piche | Atoleiro. **REGRA** |
| Floresta (`svc:2794`) | 4 | Fontes termais | Incêndio florestal. **REGRA** |
| Floresta | 5 | Poço de piche | Atoleiro. **REGRA** |
| Montanha (`svc:2862`) | 4 | Fumarolas | Fontes termais. **REGRA** |

- Planície, Deserto e Colina: **corretos**.
- O enum `NaturalDangerType` (`exploration_enums.dart:227`) não tem **Atoleiro(s)** nem **Incêndio Florestal**. **FALTA**.

### Apêndice B, detalhes dos perigos (PDF 79-87 / p. 77-85)
- **Poço de piche (`svc:5209`, `5523`)** recebe o texto de **Atoleiros** ("terra encharcada…", "movimento reduzido à metade"). Livro, Poço de Piche: identificação "1-5 chances em 1d6", JPD ou cai, afunda "20% do corpo a cada turno… após 5 turnos", variações Poço de Lama (1-2) e Poço de Betume (1) (PDF 85 / p. 83). **REGRA**.
- Regra geral "perigos naturais consomem 1 ponto de jornada extra" (PDF 79 / p. 77): só aparece em Alagados e Altitude. **FALTA**.
- Nenhum **desdobramento ou variação** é rolado:
  - Atoleiro: Buracos 1-2, Gases 1
  - Erupções: Chuva de pedras 1-2, Cinzas 1-3, Fluxo de lava 1-2, Fumaça 1-4, Jorro 1, Incêndios 1-3, Tremores 1
  - Espinheiro: Urticária 1-2
  - Fontes termais: Ferventes 1-3, Sulfurosas 1-2, Gêiseres 1, Negras 1
  - Fumarolas: Sulfataras 1-2, Mofetas 1
  - Poço de piche: Lama 1-2, Betume 1
  - Terremoto: Fendas 1-3, Demolições 1-5/1-2, Tsunami 1-2 em oceano
  - Vulcão de lama: Inflamável 1-2 com explosão 1-4

  **FALTA**.
- Avalanche em Colinas (JPD: 2d6, sem soterramento) não está implementada; o app sempre usa a regra de montanha (10d6 / morte). **FALTA**.
- Fontes termais, efeito no app: "Água quente, vapores tóxicos. Pode ser fatal se muito quente." Livro: "Na maioria das vezes, essas fontes de água não chegam a ser perigosas"; o perigo está nas variações. **REGRA (texto inventado)**.
- Alagados: o app diz "Permite apenas movimento de natação" sem condição. Livro: "O efeito varia de acordo com a altura da água. Submerso permite apenas movimento de natação." **TEXTO/menor**.
- Contramedidas do livro que faltam: Areia/Neve fofa (calçados especiais → 2/3), Tempestade (abrigo, cobrir olhos e boca, armadura de couro), Terremoto (abrigo sólido ou local aberto), Incêndio. **FALTA**.
- Conferidos e corretos: Altitude (JPC por hora, 2 PJ, aclimatação), Areia movediça (20%/turno, 5 turnos, 1d4 se debatendo), Fosso de areia (25%/turno), Tempestade (1d4/turno, 2+1d4 turnos), Gelo fino, Gelo liso, Vulcão de lama (1d4 regressivo), Tsunami/Avalanche (JPD → 10d6, falha = morte), Miragem (JPS fácil).

### 4.39 Civilização / 4.40 Assentamentos / 4.41-4.42 (PDF 75-77 / p. 73-75)
- Tipo (1-2 Assentamento, 3 Aldeia, 4 Vila, 5 Cidade, 6 Metrópole): **correto**.
- **`svc:5250` `_getCivilizationPopulationByType`: população deslocada uma coluna**.

  | Tipo | App | Livro |
  |---|---|---|
  | Assentamento | 200-450 hab. | deveria rolar o tipo de assentamento (Minas, Entreposto, Propriedade rural, Instituições, Taverna, Povoado 1d10x10) → 4.40 |
  | Aldeia | 500-1000 | 200/250/300/350/400/450 |
  | Vila | 2000-6000+ | 500…1.000 |
  | Cidade | 10.000-60.000+ | 2.000…6.000, (6+1d4)x1.000 |
  | Metrópole | 100.000-600.000+1d4x100.000 | 10.000…50.000, (6+1d4)x10.000 |

  **REGRA (grave)**.
- O caminho da UI (`civilization_detailed.dart`) nunca chega à 4.40 para "Assentamento". **FALTA**. A 4.40 em si (`svc:2976`) está correta (taverna 1-2 Rústica, 3-5 Padrão, 6 Luxuosa).
- 4.41: `techRoll` é usado em 7 colunas (S4), o que dá sempre, por exemplo, "Renascimento + Mago + Caótico". **REGRA**.
- `svc:3199` `_getRace` linha 6: o app dá "Multirracial (jogue 2 vezes em Especial)". Livro: Raça 6 = "Especial…" (vai para a coluna Especial). As linhas 5-6 da coluna Especial são as variantes Multirracial, e o livro manda "Ignore os resultados 5 ou 6 quando jogar para determinar as raças especiais de um resultado Multirracial". **REGRA**.
- O nível do governante sai como texto não resolvido ("1d4+10 níveis", `svc:3185`). **FALTA (menor)**.
- O campo extra "Governo" (`_getCivilizationGovernment`, d6 próprio) contradiz o alinhamento e o governante da 4.41. **REGRA (inventado)**.
- 4.42: atitude e temas corretos. Os dois temas (povoado e cidade) aparecem juntos, saídos do mesmo dado, em vez de escolher a coluna conforme o tipo. **REGRA (menor)**.

### A1.1 Guardião (PDF 78 / p. 76)
- Tipo e todas as colunas corretos (danos 1d6 dardos/1d4, 2d6, 1d10, 1d8, 1d4).
- Teto retrátil: o app diz "Morte em 1d8 turnos". Livro: "(morte)". Fosso: "1-2 chances em 1d6 de não haver estacas" não está nesta página. Ver INCERTOS.

## Testes que falham (15 nesta execução; as falhas de castelo dependem do acaso, por isso às vezes são 13)

| # | Teste | Veredito | Correção |
|---|---|---|---|
| 1 | castles `Occupants Logic - Table 4.30` (espera "Humanos ou Orcs", "Humanos ou Anões", "Humanos Nobres") | **Teste errado** | A 4.30 não tem coluna de ocupantes; ocupantes vêm da 4.31/4.32. Remover ou reescrever o teste |
| 2 | castles `Occupants Logic - Table 4.31` (espera a string literal "Outros ocupantes (tabela 4.32)") | **Código errado**, teste parcialmente | O código deve resolver a 4.32 pelo terreno e devolver um nome só. O teste deve aceitar `{'Abandonado','Humanos'} ∪ nomes da 4.32` (o `validOccupants` já existente) |
| 3 | castles `Terrain Occupants Logic - Table 4.32` | **Código errado** | `_getOtherOccupantsByTerrain` precisa receber o terreno e rolar 1d6 na coluna (hoje concatena as 6 colunas) |
| 4 | castles `Terrain-Based Occupant Distribution - 4.32` | **Código errado** | Mesmo do item 3 |
| 5 | castles `Abandoned Castle with No Lord or Garrison` | **Código errado** | Mesmo do item 3. Também aplicar a nota "abandonado → sem lorde/guarnição" e usar uma rolagem por coluna na 4.31 |
| 6 | lair `should resolve all dice rolls in lair descriptions` (casa "chance de 2 em 1d6") | **Teste errado** | "1 em 1d6 / 2 em 1d6" é texto de regra da 4.13, não um dado a resolver. Ajustar a regex para ignorar "N em 1dX" ou testar só os campos de quantidade |
| 7 | natural `Oceano - Distribuição` | **Os dois errados** | O teste chama `TerrainType.deserts`; deve usar Oceano. O código precisa de um terreno Oceano e a coluna Oceano corrigida (Areia fofa, Areia fofa, Areia movediça, Maré repentina, Miragem, Tsunami) |
| 8 | natural `Geleira - Distribuição` | **Código errado** | Geleira 5 = Miragem (não Alagados) |
| 9 | natural `Areia Movediça - Detalhes` ("Areia Movediça" vs "Areia movediça") | **Teste rígido demais** (só maiúscula/minúscula) | Usar comparação sem diferenciar maiúsculas ou usar o título do Apêndice B na descrição. Não é erro de regra |
| 10 | natural `Atoleiros - Detalhes` (espera que `tarPit` = "Poço de Piche" com texto de atoleiro) | **Os dois errados** | O teste mistura Atoleiro com Poço de piche. Criar o tipo Atoleiro com o texto de atoleiro, dar ao Poço de piche o texto correto e separar o teste em dois |
| 11 | natural `Fumarolas` (espera "gases" em minúscula) | **Código deve mudar o texto** (diferença trivial) | Usar a redação do livro: "Os gases de uma fumarola causam 1d4 pontos de dano devido ao vapor…" |
| 12 | natural `Perigos naturais consomem 1 ponto de jornada extra` | **Código errado** | A regra geral do Apêndice B (1 PJ extra; Altitude 2) deve constar em todo perigo |
| 13 | natural `Contramedidas são mencionadas` (qualquer perigo de deserto) | **Teste errado em parte** | Espinheiro, Fosso de areia e Miragem não têm contramedidas no livro. O código deve incluir as contramedidas que existem (Areia fofa, Tempestade, Terremoto), e o teste deve verificar só esses tipos |
| 14 | rivers `River Finding Logic` (espera "Mesma Direção/Curva…" na direção) | **Teste errado** | "Encontrando Rios" (X para Y) e "Continuação" são colunas usadas em momentos diferentes. O teste deve checar apenas os 6 valores "X para Y". No código, `direction` precisa de um d6 próprio (hoje reaproveita o d6 da 4.25) |
| 15 | rivers `Road Finding Logic` | **Teste errado** | Mesmo do item 14 |

Testes que passam mas reforçam regra errada: `exploration_service_test.dart` linhas 27, 52, 482 ("1 chance em 1d8 de descobrir algo em áreas civilizadas"). Devem ser corrigidos junto com `svc:65`.

## Conferido e correto
4.3; texto da 4.4; as 36 células da 4.5; células da 4.6/4.7; 4.8; 4.9 (exceto a troca em Antigos); 4.10; 4.11; células da 4.12; 4.13; células da 4.14; células da 4.15 (incluindo "Jogue na coluna Especial/Ocorrência"); células da 4.16/4.17; 4.18-4.20; células da 4.21; células da 4.22; 4.23 (8 colunas); membros da 4.24 e soldados de 10 das 13 raças; 4.25; 4.26/4.27 (incluindo ponte 1-4/5-6); 4.28/4.29; tipo e rumores da 4.30; células da 4.31; células da 4.32; Liderança da 4.35; aparência, animal e descrição da 4.36; 4.37; colunas Planície, Deserto e Colina da 4.38; tipo da 4.39; 4.40; textos da 4.42; células da A1.1; Altitude, Areia movediça, Fosso de areia, Tempestade, Gelo fino/liso, Vulcão de lama, Tsunami/Avalanche e Miragem do Apêndice B.

## INCERTOS
- **4.16 e 4.21** (Cavernas: entrada × morador; Ninhos: dono × característica) e **4.33** (tipo × tamanho/idade/condição/material): o livro não diz explicitamente se é um d6 por coluna nessas tabelas. Pela convenção das tabelas 4.4/4.13/4.31/4.35, o mais provável é um d6 por coluna. Hoje o app amarra tudo a um dado só (ex.: Dragão sempre "No fundo de um vau").
- **4.17** "1d6+2x10 cm": o app lê como (1d6+2)×10. A tipografia permite ler 1d6+(2×10). Provavelmente o app está certo.
- **A1.1**: "Morte em 1d8 turnos" (Teto retrátil) e "1-2 chances de não haver estacas" (Fosso) não estão na p. 76. Podem vir do LB2; não conferido.
- **4.31 Lorde, linha 6** "...Mago": o "..." não tem complemento visível. Tratado como "Mago 1d4+10".
- **"Jogue 2 vezes nesta tabela" (4.12, Anéis/Outros)**: o app joga de novo na mesma coluna. Também pode significar a 4.12 inteira. Ambíguo.
- A regra 4.24 "Soldados 1 a cada 5" foi lida na imagem (PDF 63) para Gnoll, Goblin e Hobgoblin, e o texto extraído confirma. Confiança alta.

---

## Correções aplicadas

Branch `repaginada`. Nada foi commitado. Cada regra corrigida tem pelo menos um teste que cita a página do Guia de Campanha: Ermos.

### Serviço (`lib/services/exploration_service.dart` e `lib/services/exploration/**`)

**Teste de Explorar (p. 46 e 49)**
- A chance de descoberta é sempre 1 em 1d6. O 1d8 só se usa para o tipo de descoberta (tabela 4.3) em área civilizada.
- Novo `exploreHexWithRolls` determinístico.

**Terreno (`HexTerrain`, em `exploration_enums.dart`)**
- Terrenos: Oceano, Geleira, Pântano, Floresta, Planície, Deserto, Colina e Montanha.
- "Subterrâneo" saiu, porque o livro não usa esse terreno nas tabelas 4.23, 4.32 e 4.38.
- O terreno agora é parâmetro de:
  - `generateLair`, `generateTribe`, `generateCastleFort` e `generateNaturalDanger`;
  - `generateDetailedLair`, `generateDetailedCastleFort` e `generateDetailedNaturalDanger`;
  - `generateRiversRoadsIslands`, onde é opcional.

**Perigos naturais: tabela 4.38 (p. 73) e Apêndice B (p. 77-85)**
- A tabela 4.38 tem uma coluna por terreno.
- Novos perigos: Atoleiro e Incêndio florestal.
- O Poço de piche agora tem texto próprio.
- As regras saem de uma tabela de dados (`exploration/natural_danger_rules.dart`).
- Desdobramentos são testados de forma independente; variações param na primeira que ocorre.
- Todo perigo custa 1 ponto de jornada extra; Altitude custa 2.
- Casos especiais: Tsunami só em Hex de oceano; Avalanche em Colinas segue a variante própria.
- O campo de contramedidas só é preenchido onde o livro as dá.
- Campos novos em `NaturalDanger`: `journeyPoints`, `unfoldings`, `countermeasures` e `occurs`.

**Descobertas ancestrais**
- 4.4: o guardião é resolvido pela tabela A1.1.
- 4.5: segunda rolagem na coluna do tipo.
- 4.6/4.7: item, mais a coluna Armas e Armaduras ou a coluna Recipientes.
- 4.9: na coluna Antigos, linha 5 é Cestos de palha e linha 6 é Cerâmica.
- 4.12: cada tipo usa a sua própria coluna, incluindo "Jogue 2 vezes".
- Novos métodos `*WithRolls` para vestígio e item mágico.

**Covis**
- 4.14: as salas são "por andar" (`roomsPerFloor`, `floorsDescription`). `rooms` passa a ser o total de salas.
- 4.15: cada sala tem tipo, conteúdo e ocorrência. A coluna Especial só entra pelo Conteúdo 6. A linha 6 é "Grande salão". Armadilhas são resolvidas pela A1.1.
- 4.16/4.21: uma rolagem por coluna.
- 4.17: câmaras são abertas até todas as direções terminarem em "Sem saída" (Encruzilhada abre novas direções; limite de 20 câmaras). A coluna Especial só entra pelo Conteúdo 1. A câmara pequena usa duas rolagens.
- 4.22: a coluna Especial só vale para o tipo 6. "Jogue na tabela 4.23" é resolvido com o terreno.
- 4.23/4.24: tabelas de dados.
  - Gnoll, Goblin e Hobgoblin têm soldados "1 a cada 5".
  - Drakold e Kobold não têm líder.
  - Especiais vêm por nome (`specialDescription`).

**Rios, estradas e ilhas (4.25-4.29)**
- A direção tem rolagem própria.
- A estrada é trilha em 1-4 de 1d6.
- Novo `continueRiverOrRoad`: a coluna Especial só entra quando a Continuação dá "Especial…".
- Guardiões e Ruínas das ilhas são resolvidos.

**Castelos (4.30-4.32)**
- 4.30: segunda rolagem na coluna do tipo dá tamanho e defesas.
- Rumores conforme o tipo.
- 4.31: uma rolagem por coluna; castelo abandonado não tem lorde nem guarnição.
- 4.32: um só ocupante, tirado da coluna do terreno.
- Novo `generateCastleFortWithRolls`.

**Templos (4.33-4.37)**
- Uma rolagem por coluna; "…" leva a outra coluna.
- 4.35: linhas corrigidas; templos abandonados não têm seguidores nem liderança.
- 4.36: colunas de aspecto corrigidas, com 1 ou 2 aspectos e "Jogue na coluna X".
- Novo `generateTempleSanctuaryWithRolls`.

**Civilização (4.39-4.42)**
- A população segue a coluna do tipo.
- Assentamento leva à tabela 4.40 (`settlementType`, `settlementDetail`).
- 4.41: uma rolagem por coluna. O nível do governante já vem rolado. Raça: 1-5 Humano, 6 Especial; o Multirracial ignora 5-6.
- 4.42: o tema segue o tipo do lugar.

**Guardião A1.1 (p. 76)**
- O Teto retrátil passa a causar "Morte".

**Limpeza**
- Removidos 15 arquivos `exploration_basic/*_basic.dart` sem uso e `exploration/natural_danger_detailed.dart`.
- Removidos `print`, `default` inalcançáveis e helpers duplicados.
- O serviço caiu de cerca de 6400 para cerca de 4700 linhas.

### Página (`ermos_page.dart`)
- Só mudei o necessário para compilar: um campo provisório `_terrain = HexTerrain.forest`, passado às chamadas, e a remoção do import de `table_enums`.
- Dois warnings antigos continuam na página (`_ruin` e `_buildDetailSection` sem uso), porque ela vai ser redesenhada.

### Testes
Arquivos reescritos com testes determinísticos:
- `castles_forts_deep_verification_test.dart`
- `natural_dangers_deep_verification_test.dart`
- `civilization_deep_verification_test.dart`
- os grupos 4.25-4.27 de `rivers_roads_islands_deep_verification_test.dart`

Arquivo novo: `ermos_book_rules_test.dart`.

Testes ajustados:
- cavernas, acampamentos e tribos (de `TerrainType` para `HexTerrain`);
- `exploration_service_test` (1d6);
- regex de covil;
- `dungeon_tables_test`;
- `civilization_ui_test`.

Resultado: 389 testes da área passando. `flutter analyze` não acusa nada nos arquivos do serviço, do modelo e do enum. Todos os testes em `test/services`, `test/presentation/features/ermos` e `test/solo_dragon` passam.

## Livro III (Monstros & Inimigos)

- Blocos com Guardião, Morador, Ocupante, Ocupantes, Dono, Quem está lá, Povo, Especiais, Especial, Lorde ou Guarnição ganham a linha "Ficha" com a página do LB3 de cada criatura citada (`GeradorDeAchados.comFichas`). Os guardiões das descobertas ancestrais e das masmorras, os moradores das cavernas (4.16), os ocupantes das tocas (4.19), os donos dos ninhos (4.21), os acampamentos (4.22) e os povos das tribos (4.23) estão no índice.
- Os nomes já batiam com o LB3: Gigante do Fogo, Gigante do Gelo, Golem de Ferro, Pudim Negro, Homem Lagarto. A Aranha Caçadora Gigante é a "Aranha Caçadora" da p. 114, e a ficha mostra o nome do livro.
- "Bárbaros" do acampamento são os Nômades (p. 189): o livro diz que eles "muitas vezes" são chamados de Bárbaros, e a tribo deles tem os mesmos 3d10x10.
- A Aranha Peluda Gigante da 4.19 não tem entrada. O LB3 descreve a Aranha Caçadora como peluda, mas a 4.19 traz as duas aranhas, então a peluda ficou sem página.

## Revisão de 17/12/2026 (branch `correcoes-review`)
- **Contagem, fichas e tribo** (a13783d):
  - o documento conta todos os Hex da sessão e avisa os que ficaram fora do diário;
  - "Habitantes" ganhou ficha do LB3;
  - os especiais zerados da tribo saem do texto;
  - o covil usa o tipo no singular no título.
- **Sessão guardada** (337f29c): diário, Hex aberto, achado e o dia de viagem voltam depois de recarregar.
- **Seguir viagem** (374dbab):
  - Próximo Hex pela Tabela 4.2 (p.47), conferida coluna a coluna. Com 1-3 repete o terreno, menos a Geleira tropical, que vira Pântano. Com 4 a periculosidade fica igual, com 5 cai e com 6 sobe.
  - Navegação livre: 2d6 com os redutores da Tabela 2.3 e o desvio do diagrama (p.24), usando o terreno do Hex adentrado, como no exemplo da p.23.
  - Custo da Tabela 2.2 (p.20), com trilha −1 e estrada −2 (mínimo 1) e marcha pela metade (p.21).
  - Pontos do dia, descanso de 1 ponto (2 depois de marchar) e exaustão a partir da metade (p.22).
  - Teste de encontro da Tabela 3.1 e Teste de Explorar gratuito em cada Hex (p.45-46).
  - Sem pontos, o Hex sorteado fica guardado para o dia seguinte.
- **Dados injetados** (37d6225): o `ExplorationService` recebe um `DiceRoller`. Com `DiceRoller.withSeed`, a mesma semente repete os achados de todos os tipos.
- **Fora do escopo**: as ações Explorar (dobro do custo), Forragear, Caçar, Pescar, Procurar Água e Reorientar da Tabela 4.1 (p.46) não têm botão. O clima do dia (Tabelas 1.1 a 1.3) também não é rolado.

### Verificação
- `flutter analyze`: nenhum aviso.
- `flutter test`: 1128 testes passando, sem `print` na saída.
- `flutter build web --release`: compila.

## Segunda revisão de 17/12/2026
- **Exaustão e descanso** (ca394d9):
  - O descanso que conta é o feito a partir da metade dos pontos do dia (p.22). Um descanso antes disso não livra da exaustão.
  - Gastar ao menos metade dos pontos em marcha cansa até um descanso dobrado (p.21).
  - O descanso custa 2 se o grupo marchou desde o último, não pela chave Marcha.
- **Desvio e Reorientar** (5767b70):
  - A direção errada do diagrama continua nos Hex seguintes até outra falha (p.24).
  - Reorientar custa 1 ponto, testa a navegação no Hex atual, conta como descanso e, com sucesso, tira o desvio.
  - O painel mostra ao Mestre para onde o grupo perdido segue.
- **Hex pendente e oceano** (bb7ecd0):
  - O Hex em que o grupo parou vai para a sessão e testa a navegação quando o grupo entra.
  - Trocar o terreno de partida descarta esse Hex.
  - Um Hex que custa mais que o dia inteiro não trava a viagem.
  - A pé o grupo para na costa; de barco, no oceano, segue sem pontos.
- **Fora do escopo**: Explorar (dobro do custo e encontro extra, p.22), Forragear, Caçar, Pescar e Procurar Água; o desconto opcional de ritmo de viagem (p.23); o clima do dia. O botão "Explorar o hexágono" continua sendo o gerador avulso, sem custo.

### Verificação
- `flutter analyze`: nenhum aviso.
- `flutter test`: 1139 testes passando, sem `print` na saída.
- `flutter build web --release`: compila.
