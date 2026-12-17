# Auditoria: módulo Masmorras + resolução de Tesouros vs. livros OD2

Repo: `(caminho local)` (nenhum arquivo do repositório foi alterado).

## Onde estão as tabelas (atenção: NÃO estão no Livro II)

As tabelas 9.1, 9.2 e 9.3 citadas no código são do **Livro I – Regras Básicas** (cap. IX "Mestrando"), e não do Livro II (o capítulo 9 do Livro II trata de Domínios e Ermos; lá a numeração 9.x é outra).

| Tabela | Livro I, página do PDF | página impressa |
|---|---|---|
| 9.1 Gerando Masmorras (col. 1-6) | 144 | 142 |
| 9.1 (col. 7-15) | 145 | 143 |
| Exemplo da 9.1 + "Povoando/Criando mapas" | 146 | 144 |
| 9.2 Salas e Câmaras (col. 1-9) | 147 | 145 |
| 9.2 (col. 10-15 + OBS + modificador de tesouro) | 148 | 146 |
| Exemplo de sala aleatória | 149 | 147 |
| Texto das colunas 10-15 | 150 | 148 |
| 9.3 Tesouros Aleatórios de Masmorras | 151 | 149 |
| 9.6 Equipamentos / texto de Objetos de Valor | 158 | 156 |
| 9.7 Objetos de Valor, 9.8 Gemas | 159 | 157 |
| A1.1 Itens Mágicos (como usar as colunas) | 161 | 159 |
| A1.1 Itens Mágicos (tabela) | 162-163 | 160-161 |
| Livro II, Tabela 8.2 Itens Mágicos (tipo) | Livro II PDF 106 | 104 |

Verifiquei as tabelas 9.1 (p.144), 9.2 (p.148), 9.3 (p.151) e A1.1 (p.162) também pela imagem da página, não só pelo texto.

---

## Divergências

### A. Lógica de geração (as mais graves)

**A1. Ocupante II e Líder saem da coluna 10 (Ocupante I)** — regra errada
- `lib/services/dungeon_data_service.dart:159` e `:189` — `_getOccupant` sempre faz `dungeonTable.getColumn10(roll)`, inclusive para `occupantII` (l.59) e `leader` (l.66).
- App: Ocupante II e Líder são sempre Trolls/Orcs/Esqueletos/Goblins/Bugbears/Ogros. Confirmado em simulação (2000 masmorras: o Líder nunca saiu Hobgoblin/Cubo/Cultista/Sombra/Necromante/Dragão).
- Livro: "COLUNA 11 OCUPANTE 2: Kobolds / Limo Cinzento / Zumbis / Ratos Gigantes / Fungos Pigmeu / Homens Lagartos"; "COLUNA 12 LIDERADOS POR UM/UMA: Hobgoblin / Cubo Gelatinoso / Cultista / Sombra / Necromante / Dragão" (Livro I, PDF 145, p.143). As colunas 11 e 12 existem em `dungeon_table.dart:220-249`, mas não são usadas.
- Efeito colateral: o rumor "[coluna 12]" e "Um/uma [coluna 11] decapitada/o" também saem errados.

**A2. Os detalhes da sala não seguem o tipo da sala (colunas 7-12)** — regra errada
- `lib/services/room_generation_service.dart:101-197`. Cada helper rola o tipo da sala de novo com a rolagem da própria coluna (`roomTable.getColumn1(col7Roll)`, `getColumn1(col8Roll)`, `getColumn1(col10Roll)`, `getColumn1(col11Roll)`) em vez de usar o `type` rolado na coluna 1. Por isso só alguns valores da coluna conseguem aparecer:
  - Sala Comum (l.101-114): só passa quando col7Roll ∈ {6,7,10,11}, e então col7 dá "especial…" ou "despensa de comida". **Dormitório, depósito geral e cela de prisão nunca aparecem.** Simulação com 20.000 salas: commonRoom = {completelyEmpty: 6133, foodPantry: 2750}.
  - `_resolveSpecialCommonRoom` (l.117-127) sempre devolve `CommonRoom.completelyEmpty` (fallback fixo), em vez de rolar a coluna 8 (e a 9, se der "especial 2…").
  - Sala Especial (l.130-144): só passa quando col8Roll ∈ {2,3}, e então col8 sempre dá "sala de treinamento". Refeitório, altar, covil abandonado e "especial 2…" nunca aparecem. **A coluna 9 (tortura, rituais, laboratório, biblioteca, cripta, arsenal) nunca aparece** (simulação: special2 = {}).
  - Monstro (l.161-169): só passa quando col10Roll ∈ {8,9}, e então o resultado é sempre "Ocupante II". Novo Monstro, Ocupante I e as combinações nunca aparecem. Além disso, o monstro surge em cerca de 25% de **todas** as salas, de qualquer tipo, e falta em cerca de 75% das salas do tipo Monstro (simulação: 3793 monstros em salas que não são de monstro; 3774 salas de monstro sem monstro).
  - Armadilha (l.172-186): só passa quando col11Roll ∈ {4,5}, e então o resultado é sempre "Fosso". "Armadilha Especial…" (col. 11, 8-9) nunca leva à coluna 12.
  - Sala Armadilha Especial (l.189-197): usa `getColumn1(col11Roll)==specialTrap` (col11Roll=12, 1/36) e não o tipo real da sala.
- Livro (PDF 148, p.146): "OBS: jogue 2d6 na Coluna 1 para determinar o tipo da sala e depois jogue nas colunas 2 a 6 para sua descrição. Jogue nas colunas 7 a 12 de acordo com o tipo de sala e, por fim, nas colunas 13 a 15 para determinar seus tesouros. … …resultados terminados em… devem ser completados com o resultado de outra coluna." A coluna 1 diz qual coluna usar: "Sala Especial (coluna 8)", "Armadilha (coluna 11)", "Sala Comum (coluna 7)", "Monstro (coluna 10)", "Sala Armadilha Especial (coluna 12)" (PDF 147, p.145). O exemplo da p.147 confirma: "Não é preciso rolar nas colunas 7 a 10…".
- Os testes de regressão "Magic Item frequency" classificam as salas por `room.trap` e `room.monster1`, que estão desacoplados do tipo. Ver a seção de testes.

**A3. Coluna 13 (Tesouro) deslocada uma faixa** — regra errada
- `lib/tables/room_table.dart:232-245`

| 2d6 | App | Livro |
|---|---|---|
| 2-3 | Nenhum Tesouro | Nenhum Tesouro |
| 4-5 | 1d6×100 PP + 1d6×10 PO | **Nenhum Tesouro** |
| 6-7 | 1d6×10 PO + 1d4 Gemas | **1d6 x 100 PP + 1d6 x 10 PO** |
| 8-9 | Tesouro Especial | **1d6 x 10 PO + 1d4 Gemas** |
| 10-11 | Item Mágico | **Tesouro Especial…** |
| 12(-14) | Item Mágico | Item Mágico |

- Livro I, PDF 148, p.146 (conferido pela imagem). O exemplo da p.147 confirma: "13ª Coluna: [5+1=6] 1d6 x 100 PP + 1d6 x 10 PO".

**A4. O modificador de tesouro (+1 armadilha, +2 monstro) não é aplicado** — regra errada / faltando
- `lib/services/room_generation_service.dart:236-249`: `_getTreasureWithModifiers` retorna o tesouro base (comentário "TEMPORARIAMENTE: Retorna o tesouro base sem modificadores"). As rolagens das colunas 14 e 15 também não recebem modificador. As tabelas são indexadas de 2 a 12 (`base_table.dart:33`, que lança erro com roll > 12), então as faixas 13-14 nem são suportadas.
- Livro (PDF 148, p.146): "* Para determinar seus tesouros, some +1 para salas de armadilhas e +2 para salas de monstros." As três colunas 13, 14 e 15 têm o asterisco e a última linha é "12-14".
- Interpretação incerta: se "salas de armadilhas" inclui a "Sala Armadilha Especial" e se o modificador vale também para as colunas 14 e 15. O asterisco aparece nas três colunas, o que sugere que sim.

**A5. "Jogue Novamente" é ignorado e o "Item Mágico" da coluna 14 vira texto cru** — faltando
- `lib/utils/treasure_resolver.dart:21-25` só apaga "Jogue Novamente + " e resolve o resto. "Item Mágico" não bate com nenhum padrão e é devolvido como o texto literal "Item Mágico" (simulação: `Jogue Novamente + Item Mágico => Item Mágico`). Não há nova rolagem.
- `room_generation_service.dart:211-233`: em qualquer resultado da coluna 14 que tenha item mágico, rola a coluna 15 uma única vez. Não há nova rolagem da coluna 14 nem segundo item.
- Livro: col. 14 "2-3 Jogue Novamente + Item Mágico" e "12-14 Jogue Novamente + Item Mágico" (PDF 148, p.146). Qual coluna se rola de novo é UNCERTAIN (o mais natural é a própria coluna 14).

**A6. Tesouro Especial resolvido duas vezes com valores diferentes** — bug de exibição
- `lib/mappers/dungeon_mapper.dart:279-297`: quando `treasure == specialTreasure`, `_buildTreasure` resolve a string do tesouro especial e `_buildSpecialTreasure` resolve a mesma string de novo, com outra rolagem. A UI mostra os dois (`room_info_card.dart:163`, `dungeon_page.dart:542`), então a sala parece ter dois tesouros diferentes.

### B. Resolução de valores

**B1. "1d6 x 1.000 PP" vira 1d6 × 1** — regra errada (bug de parser)
- `lib/utils/treasure_resolver.dart:57-60`: o grupo do multiplicador é `([\d,]+)` e não aceita ".". Em "1.000" ele captura só "1", e o `.replaceAll('.', '')` da l.71 nunca tem efeito. Simulação: `1d6 x 1.000 PP + … => 2 PP + 400 PO + …`.
- Afeta a coluna 14, linhas 8-9 e 10-11 (PP mil vezes menor).
- Livro: "1d6 x 1.000 PP + 1d6 x 200 PO + 1d6 Gemas + …" (PDF 148, p.146).
- A mesma regex está em `lib/utils/treasure_parser.dart:8-11` (código morto).

**B2. Tabela 9.3, PO no 2º-3º nível** — regra errada
- `lib/enums/table_enums.dart:675` (`'1-3 em 1d6\n1d6 x 100'`) e `lib/utils/treasure_resolver.dart:602-609` (`rollStatic(1,6) * 100`).
- Livro: 2º-3º, "Peças de Ouro (PO): 1-3 em 1d6 / 1d6 x 10" (PDF 151, p.149, conferido pela imagem; igual ao 1º nível).

**B3. Objetos de Valor: os itens específicos usados pelo app são inventados** — regra errada
- `lib/utils/treasure_resolver.dart:183-359` (`_resolveObjetosDeValor`, o código realmente usado). A tabela de tipo (2-3 Obras de Arte, 4-5 Utensílios, 6-9 Mercadoria, 10-11 Louças, 12 Joias) está correta, mas os itens não:
  - Obras de Arte: app "Pinturas, Esculturas, Tapetes, Vasos, Tapeçarias"; livro "Móveis com Marchetaria*, Tapeçaria Fina*, Livro Raro, Escultura*, Tela Pintada*, Estatueta em Bronze*".
  - Utensílios: app "Cutelaria Fina, Utensílios de Cozinha, Ferramentas, Instrumentos Musicais, Relógios, Lâmpadas"; livro "Religiosos de Cobre, Talheres de Prata, Candelabros de Prata, Cutelaria Fina, Cálices de Ouro, Religiosos de Ouro".
  - Mercadoria: app "Tecidos Nobres, Sacas de Especiaria, Peles…, Vinhos Finos, Óleos Aromáticos, Incensos"; livro "Peles de Animais Raros*, Objetos de Marfim, Sacas de Especiaria*, Sacas de Incenso*, Tecidos Nobres*, Metros de Fina Seda*".
  - Louças: app "Porcelana/Cristal/Prata/Bronze/Cobre/Estanho"; livro "Objetos de Vidro Soprado, Copos de Vidro e com Prata, Baixelas de Louça, Baixelas de Porcelana com ouro, Vaso de Porcelana, Cálices de Vidro com pedraria".
  - Joias: app "Anéis, Braceletes, Colares, Pingentes, Tiara, Coroa"; livro "Cordão de Prata, Brincos de Pérola, Bracelete de Prata, Pingente de Pedraria, Camafeu de Ouro, Tiara com Pedraria".
- Livro I, Tabela 9.7, PDF 159, p.157. **A classe `lib/utils/valuable_object_resolver.dart` tem a tabela correta**, mas não é usada em lugar nenhum.
- Faltando: o valor "cada objeto de valor está cotado em 2d6 x 100 PO" e a marca de carga "*" (PDF 158, p.156).

**B4. Gemas: faltam os estados lapidada e danificada** — faltando (opcional)
- A tabela 9.8 está correta. Falta a regra "Há uma chance de 1-2 em 1d6 de uma gema não estar lapidada" (−25% do valor) e "1 em 1d6 de uma gema estar danificada" (50% do valor) (PDF 159, p.157).

**B5. "1 Qualquer" usa uma distribuição inventada** — regra errada
- `lib/utils/treasure_resolver.dart:370-381` (igual em `magic_item_resolver.dart:21-32`): rola d100 para escolher a coluna (≤30 Não Arma, ≤60 Armas, ≤85 Tipo, senão Caóticos). Isso dá 15% de itens caóticos garantidos, além de cair na coluna "Tipo" quebrada (B7).
- Livro: "O Tesouro A concede acesso a 3 itens mágicos quaisquer, basta lançar o 1d100 três vezes e comparar o resultado com a coluna 'Todos'" (PDF 161, p.159). A coluna "Todos" está implementada corretamente em `_resolveMagicItemTodos` (l.413), mas só é usada como fallback inalcançável.
- Alternativa do Livro II: Tabela 8.2 "QUALQUER ITEM MÁGICO" (01-20 Espada, 21-30 Outra Arma, 31-40 Armadura, 41-65 Poção, 66-85 Pergaminho, 86-90 Anel, 91-95 Haste, 96-00 Gerais) mais as subtabelas 8.3-8.11 (Livro II PDF 106, p.104). O Livro I diz "Em caso de conflito, toda a informação publicada lá [LB2] se sobrepõe" (PDF 160, p.158).

**B6. "2 Qualquer" gera só um item** — regra errada
- `lib/utils/treasure_resolver.dart:47-53`: a quantidade é ignorada. Simulação: `2 Qualquer => Armadura -1 Amaldiçoada (Caótica)`.
- Livro: col. 15 "12-14: 2 Qualquer" (PDF 148, p.146).

**B7. Coluna "Tipo" quebrada: "1 Poção" e "1 Pergaminho" viram espadas** — regra errada
- `lib/utils/treasure_resolver.dart:511-550` (cópia em `magic_item_resolver.dart:162-201`). É uma cadeia de `if (roll <= N)` com faixas que se repetem a cada categoria, então só as 5 primeiras linhas são alcançáveis. Os rolls 96-100 caem em "Manoplas da Força do Ogro".
- `l.382-385` manda "1 Poção" e "1 Pergaminho" para essa função. Simulação com 5000 "1 Poção": só Espadas Longas e Manoplas; nenhuma poção.
- A faixa da primeira linha também está errada: app "≤19 Espada Longa -1"; livro Tipo "1 - 15".
- Livro (PDF 161, p.159): "Se o tesouro concede apenas poções e/ou pergaminhos … você pode usar a coluna 'Tipo' para sortear apenas as categorias específicas de cada tipo de item." Para "1 Poção" o certo é d100 na seção de poções: 01-16 Poção Amaldiçoada, 17-85 Cura, 86-88 Diminuição, 89-91 Forma Gasosa, 92-94 Força Gigante, 95-00 Venenos. Para "1 Pergaminho": 01-10 Amaldiçoado, 11-65 Arcano, 66-85 Divino, 86-95 Proteção, 96-00 Mapa de Tesouro (PDF 162-163, p.160-161).

**B8. Coluna "Não Arma" deslocada entre 7 e 20 e sem Poção Amaldiçoada** — regra errada
- `lib/utils/treasure_resolver.dart:461-468` (cópia em `magic_item_resolver.dart:110-117`).

| d100 | App | Livro |
|---|---|---|
| 7-8 | Armadura de Couro +1 | Armadura de Couro Batido +1 |
| 9-10 | Couro Batido +1 | Cota de Malha +1 |
| 11-14 | Cota de Malha +1 | Escudo +1 |
| 15-20 | Escudo +1 | **Poção Amaldiçoada (Caótica)** |

- Livro I A1.1, PDF 162, p.160 (conferido pela imagem). O próprio livro tem uma sobreposição (Acolchoada "4-6" e Couro "5-6"), ver UNCERTAIN.

**B9. Coluna "Caóticos": 95-100 nunca dá a Sacola Devoradora** — regra errada
- `lib/utils/treasure_resolver.dart:560` (`if (roll <= 00)`) e `magic_item_resolver.dart:212`. 95-100 retorna "Item Caótico Desconhecido" (apareceu na simulação).
- Livro: "Sacola Devoradora (Caótico)", Caóticos "95 - 00" (PDF 163, p.161).

**B10. Typos nos nomes de itens** — typo
- `treasure_resolver.dart:421,504` e `magic_item_resolver.dart:69,154`: "Flehcas +1" → livro "Flechas +1 (10 unidades)".
- "Sacola Devoradora(Caótico)" sem espaço → livro "Sacola Devoradora (Caótico)".

### C. Texto e rótulos (menores)

| Item | Arquivo:linha | App | Livro | Severidade |
|---|---|---|---|---|
| 9.1 col. 2, 6-7 | `table_enums.dart:23` | "Civilização Ancestral" | "Civilização" (PDF 144, p.142, conferido pela imagem) | typo / texto |
| 9.1 col. 3, 12 | `table_enums.dart:39` | "em outro local" | "Em outro local" | typo (caixa) |
| 9.1 col. 6, frase do objetivo | `lib/models/dto/dungeon_generation_dto.dart:42-55` | "que está sendo destruído", "que desapareceu", "que foi roubado"; sem "um/uma" | col. 5 "UM/UMA", col. 6 "QUE ESTÁ" + destruído/desaparecido/roubado (exemplo do livro: "esconder um livro que… está desaparecido") | texto parafraseado |
| 9.2 col. 1, 8-9 | `table_enums.dart:191` | "Encontro" | "Monstro (coluna 10)" | texto |
| 9.1 col. 9, rótulo de tamanho | `room_size_calculator.dart:109-117` (`getSizeDescription`, não usado) | tamanho derivado da contagem (≤6 Pequena, ≤12 Média) | o rótulo vem da linha da tabela ("Pequena – 1d6+6" pode ter 7-12 salas); o app descarta o rótulo | menor |

### D. Outras observações (não são tabela do livro)
- `dungeon_generator_refactored.dart:117-126`: PartyLevel.heroic (3º-5º) → TreasureLevel 2º-3º; advanced (6º+) → 6º-7º. É escolha do app, mas os níveis 4-5 e 8+ nunca são escolhidos automaticamente.
- `dungeon_mapper.dart:43-53`: o modo "tesouro por nível" substitui as colunas 13-15 em todas as salas. O livro sugere a 9.3 só como alternativa ("Equilibrando Tesouros…", PDF 150, p.148), então está ok como opção.
- "Novo Monstro" fica como texto literal (`dungeon_mapper.dart:190`). O livro diz "escolha um de acordo com o nível e poder de sua aventura" (PDF 150, p.148), então é aceitável.
- Código morto e duplicado: `magic_item_resolver.dart`, `gem_resolver.dart`, `valuable_object_resolver.dart` e `treasure_parser.dart` não são importados por nada em `lib/` nem em `test/`. Os dois primeiros repetem os bugs B5-B10; `valuable_object_resolver.dart` é o único com a 9.7 correta.
- `dungeon_table.dart`, `occupant_table.dart`, `rumor_table.dart` e `room_table.dart`: as colunas com 12 elementos têm o 12º elemento morto, porque o índice é `roll-2` e vai de 0 a 10. O mapeamento resultante está certo, mas engana quem lê. `occupant_table.dart` e `rumor_table.dart` duplicam colunas da 9.1 e não são usados pelo gerador.

---

## Testes "Magic Item frequency validation": o código está errado (e o teste é frágil)

Rodei `flutter test test/services/dungeon_generator_regression_test.dart` 7 vezes: 4 passaram e 3 falharam no teste 2 ("should apply treasure modifiers correctly…", p.ex. `Expected > 0.198, Actual 0.139`). O teste 1 passou em todas, com 18-26%. Os testes são estocásticos, por isso o resultado oscila.

Probabilidade de a sala ter item mágico, calculada analiticamente:

| | Comum/Especial | Armadilha (+1) | Monstro (+2) | Geral* |
|---|---|---|---|---|
| **Livro** (modificador nas col. 13-15) | 6,3% | 14,3% | 27,1% | **13,2%** |
| Livro (modificador só na col. 13) | 6,3% | 13,2% | 22,9% | 12,0% |
| **App atual** | 22,9% | 22,9% | 22,9% | **22,9%** (simulação: 22,8%) |

*Geral pondera os tipos de sala pela coluna 1 (armadilha = 4-5 + 12; monstro = 8-9).

Veredito:
- **O código está errado.** Não aplica os modificadores +1/+2 (A4), a coluna 13 está deslocada (A3) e `room.trap`/`room.monster1` são preenchidos sem relação com o tipo da sala (A2). Hoje armadilha, monstro e sala comum têm exatamente a mesma chance, então o teste 2 é um cara-ou-coroa com amostra pequena. A intenção do teste 2 (salas de armadilha e monstro com mais itens mágicos) está de acordo com o livro.
- **As faixas numéricas do teste não vêm do livro.** O comentário diz "Conforme análise da IA: comum ~10-15%, armadilha ~20-25%, monstro ~30-35%"; o livro dá cerca de 6% / 14% / 27%. Com o código corrigido, a média de 13,2% fica dentro de 10-30%, mas com cerca de 100 salas o desvio padrão é de ~3,3 p.p. e o teste 1 falharia ~17% das vezes (abaixo de 10%). Ao corrigir, convém aumentar a amostra (p.ex. 200+ masmorras ou chamar `RoomGenerationService` direto), usar o tipo da sala (`room.type`) para classificar, e trocar as faixas por algo como 9-18% no geral e "monstro > comum".

---

## Conferido e correto
- 9.1: dado 2d6 por coluna e faixas 2-3/4-5/6-7/8-9/10-11/12 (`base_table.dart` mapeia `roll-2`).
- 9.1: col. 1 (tipos), col. 2 (exceto "Civilização"), col. 3, col. 4, col. 5, col. 6 (termos), col. 7, col. 8, col. 9 (fórmulas 3d6+4, 2d6+4, 1d6+4, 1d6+6, 2d6+6, 3d6+6, e o calculador rola corretamente), col. 10, 11 e 12 (os dados estão certos, ver A1), col. 13, 14 e 15 dos rumores, incluindo a resolução de [coluna 10/11/12] no DTO.
- 9.2: col. 1 (tipos e faixas), col. 2 (correntes de ar), col. 3 (odores), col. 4 (barulhos), col. 5, col. 6, col. 7, col. 8, col. 9, col. 10, col. 11, col. 12 e col. 15 (1 Qualquer / 1 Qualquer não Arma / 1 Poção / 1 Pergaminho / 1 Arma / 2 Qualquer): todos os textos e faixas batem.
- 9.2: col. 14, as seis linhas (textos e expressões de dados), conferida pela imagem.
- 9.2: lógica das colunas 5→6 (col. 6 só quando a col. 5 dá 8-9) está correta (`room_generation_service.dart:87-98`).
- 9.3: todas as células, exceto PO no 2º-3º (B2): PP, Gemas (chance e quantidade), Objetos de Valor (chance e quantidade), Itens Mágicos ("–" no 1º e 2º-3º; "1 em 1d6" do 4º em diante).
- 9.7: dado e coluna TIPO (2-3 Obras de Arte, 4-5 Utensílios, 6-7 e 8-9 Mercadoria, 10-11 Louças, 12 Joias).
- 9.8 Gemas: 2-3 Preciosa 500, 4-5 Ornamental 50, 6-9 Decorativa 10, 10-11 Semipreciosa 100, 12 Joia 1.000 PO (em `treasure_resolver.dart` e em `gem_resolver.dart`).
- A1.1 coluna "Todos" (`_resolveMagicItemTodos`): todas as faixas batem (só o typo "Flehcas").
- A1.1 coluna "Armas": todas as faixas batem.
- A1.1 coluna "Não Arma" de 1-6 e de 21-100: batem.
- A1.1 coluna "Caóticos" de 1-94: bate.
- `DiceRoller`: suporta d2/d3/d4/d6/d8/d10/d12/d20/d100; rolagens corretas.

## UNCERTAIN
- **Modificador +1/+2 nas colunas 14 e 15:** o asterisco está em "2D6*", "TESOURO*", "TESOURO ESPECIAL*" e "ITEM MÁGICO*" e a linha é "12-14" nas três colunas, o que sugere aplicar nas três. O texto diz só "Para determinar seus tesouros, some…".
- **"Sala Armadilha Especial" (col. 1 = 12) conta como "sala de armadilha" para o +1?** O livro não diz explicitamente.
- **"Jogue Novamente":** o livro não diz se é para rolar de novo a coluna 14 ou a 13. A leitura mais provável é a coluna 14.
- **Livro I A1.1, "Não Arma", 4-6 Acolchoada / 5-6 Couro:** sobreposição no próprio livro (errata). Não dá para saber a divisão correta de 4-6 entre Acolchoada e Couro.
- **Livro I vs Livro II para itens mágicos:** o Livro I diz que o LB2 prevalece. O LB2 usa a Tabela 8.2 (categoria) mais as subtabelas 8.3-8.11. Não comparei as subtabelas do LB2 com o app, porque o app só implementa a A1.1 do LB1. Decidir qual fonte usar.

---

## Correções aplicadas (branch `repaginada`, sem commit)

Decisões aplicadas: fonte = Livro I (9.1/9.2/9.3/A1.1); bônus +1 armadilha / +2 monstro só na Coluna 13 (jogadas acima de 12 caem na linha "12-14"; revisto na 3ª rodada: vale nas colunas 13 a 15); "Sala Armadilha Especial" conta como armadilha; "Jogue Novamente" = nova jogada na própria Coluna 14 (cadeia com limite de segurança de 50); sobreposição Não Arma 4-6/5-6 segue a tabela impressa (primeira linha vence: Acolchoada), com comentário; nota sobre LB2 Tabela 8.2 só em comentário.

### Geração (A1-A6)
- `lib/services/dungeon_data_service.dart`: Ocupante II = coluna 11, Líder = coluna 12 (`_getOccupant(column, roll, …)`); dado injetável `DungeonDataService({DiceRoller? dice})`. Não toquei no trecho de encontros (A13) do outro agente.
- `lib/services/room_generation_service.dart` reescrito pela OBS da LB1 p. 146: coluna 1 define o tipo; 2-6 descrição (6 só se a 5 der "especial…"); 7/8/9, 10, 11/12 conforme o tipo; "especial…", "especial 2…" e "Armadilha Especial…" completados pela coluna seguinte; tesouro com bônus (`treasureModifier`), Coluna 14 com "Jogue Novamente", uma jogada na Coluna 15 por "Item Mágico". Dado injetável `RoomGenerationService({DiceRoller? dice})`.
- `lib/tables/room_table.dart`: Coluna 13 corrigida (2-5 nada, 6-7 PP+PO, 8-9 PO+Gemas, 10-11 Tesouro Especial, 12-14 Item Mágico) + `RoomTable.treasureColumnRoll`.
- `lib/mappers/dungeon_mapper.dart`: monstros montados por `Monster.slots` (corrige também o bug "Ocupante II" → "<Ocupante I>I" do `replaceAll`); rótulos de sala resolvem as cadeias; tesouro especial resolvido uma vez só (campo `treasure` = "Tesouro Especial", valor em `specialTreasure`); vários itens mágicos juntados por ", ". Removidos helpers mortos (`_extractTreasureComponents`, `_extractQuantityOnly`). Parâmetro opcional `dice`.
- `lib/services/dungeon_generator_refactored.dart` e `room_size_calculator.dart`: parâmetro `dice` (ex.: `DiceRoller.withSeed`) repassado. `RoomSizeCalculator` agora só usa a regex NdM+X (lança erro em fórmula inválida em vez de `print` + 8); removidos `getSizeDescription`/`isValidRoomCount` (mortos e inconsistentes com o livro).

### Tesouro (B1-B10)
- `lib/utils/treasure_resolver.dart` reescrito: regex aceita "1.000"; partes Gemas/Objetos/itens mágicos delegadas; `resolveMagicItem(MagicItem)`; `resolveByLevel` dirigido por dados da Tabela 9.3 com PO do 2º-3º = 1d6 x 10. Removido o suporte a "Jogue Novamente"/"1 em 1d6" em texto (a regra agora fica no serviço).
- `lib/utils/magic_item_resolver.dart` reescrito com a Tabela A1.1 completa como dados (colunas Todos, Não Arma, Armas, Tipo por categoria, Caóticos): "1 Qualquer" → Todos; "não Arma" → Não Arma (com Poção Amaldiçoada 15-20); "1 Arma" → Armas; "1 Poção"/"1 Pergaminho" → Tipo da categoria; "2 Qualquer" → 2 itens; Sacola Devoradora em Caóticos 95-00; "Flechas" e "Sacola Devoradora (Caótico)" corrigidos.
- `lib/utils/valuable_object_resolver.dart`: Tabela 9.7 correta, agora usada; `lib/utils/gem_resolver.dart`: Tabela 9.8, usada pelo resolver.
- Apagado `lib/utils/treasure_parser.dart` (morto).
- `lib/utils/dice_roller.dart`: novo método de instância `rollDice(times, sides)` (ponto de injeção; `rollStatic` mantido).

### Enums e textos (só seções de masmorra/sala/tesouro de `table_enums.dart`)
- "Civilização", "Em outro local"; `DungeonTarget.feminine`/`withArticle`, `DungeonTargetStatus.forTarget` → objetivo "Esconder um livro que está desaparecido", "Proteger uma espada que está roubada".
- `MonsterSlot` + `Monster.slots`; `Treasure.formula/magicItems`; `SpecialTreasure.formula/rollAgain/magicItems` (descrição de `rollAgainPlusMagicItem2` agora igual ao livro: "Jogue Novamente + Item Mágico"); `MagicItemCategory` + `MagicItem.count/category`; `TreasureLevel.goldFormula` 2º-3º = "1-3 em 1d6\n1d6 x 10".
- Mantido o rótulo "Encontro" para o tipo 8-9 (livro: "Monstro"), porque a UI e testes casam esse texto.

### Modelos
- `Room` e `Dungeon`: **nenhum campo novo/renomeado**. Mudanças de conteúdo: `room.treasure` = "Tesouro Especial" quando a Coluna 13 dá 10-11 (o valor vai em `room.specialTreasure`); `room.magicItem` pode listar vários itens separados por ", "; `room.specialTrap` agora também preenchido em "Sala Armadilha Especial"; monstro/armadilha/sala só aparecem no tipo de sala correspondente.
- `RoomGenerationDto` (não usado pela UI): `specialTreasure` → `specialTreasures: List<SpecialTreasure>`, `magicItem` → `magicItems: List<MagicItem>`.

### Testes
- Novo helper `test/utils/scripted_dice.dart` (dado com valores pré-definidos).
- Novo `test/services/room_generation_service_test.dart`: lookup da Coluna 13 por jogada, bônus por tipo, exemplo do livro (sala de armadilha da LB1 p. 147), cadeias especial…/especial 2…/Armadilha Especial…, "Jogue Novamente", "2 Qualquer", e teste estatístico com 30.000 salas e semente fixa (comum ≈ 6,3%, armadilha ≈ 13,2%, monstro ≈ 22,9%, tolerância 2-3 p.p.).
- Novo `test/services/dungeon_data_service_test.dart`: exemplo completo da LB1 p. 144 (15 colunas) e ocupantes das colunas 11/12.
- `test/utils/treasure_resolver_test.dart` reescrito determinístico (exemplo "200 PP e 30 PO", "1.000", 9.3 por nível, 9.7, 9.8, A1.1 por coluna, cobertura 1-100).
- `test/mappers/dungeon_mapper_test.dart`: testes de `fromRoomDto`. DTO/enum tests atualizados. Removido o grupo aleatório "Magic Item frequency validation" do regression test (substituído pelo teste acima) e variáveis não usadas.
- Resultado: `flutter analyze` sem avisos nos meus arquivos; testes da área (enums, integration, mappers, models, utils, dungeon_generator*, room_*, dungeon_data_service) 234/234 passando. Na suíte completa, 391 passam; as 24 falhas são todas de compilação em arquivos de exploração/Ermos/Solo Dragon que outro agente está editando (`exploration_service.dart`: `HexTerrain`/`TerrainType`, `_generateDetailedTempleSanctuaryDescription`, `NaturalDangerType.bog`).

### Não feito (fora do pedido)
- Valor 2d6 x 100 PO e marca de carga (*) dos Objetos de Valor; gemas não lapidadas/danificadas (B4).
- `occupant_table.dart` e `rumor_table.dart` continuam duplicados e sem uso (registrados no `table_manager.dart`, fora do meu escopo).
- Mapeamento PartyLevel → TreasureLevel (`dungeon_generator_refactored.dart`) mantido.

### Correções aplicadas (2ª rodada)
- `RoomType.monster` e `RoomGenerationDto.typeDescription` agora "Monstro" (livro); testes de integração/regressão/enum/mapper atualizados.
- Apagados `lib/tables/occupant_table.dart` e `rumor_table.dart`; removidos de `table_manager.dart` (`allTables` agora 14; `table_manager_test` ajustado).
- Gemas: estado por gema (1-2 em 1d6 bruta = −25%; 1 em 1d6 danificada = 50%; acumulam), ex.: "Preciosa bruta (375 PO)", "Decorativa bruta e danificada (3,75 PO)". Novo `lib/utils/money_format.dart` (`formatPo`: "1.000 PO", "187,5 PO"). `GemData` agora tem `baseValue` (int) e getter `value`.
- Objetos de Valor: valor 2d6 x 100 PO e "carga +1" para os 10 itens com * (conferidos pela imagem da p. 157), ex.: "Tapeçaria Fina (700 PO, carga +1)".
- Testes 246/246 na área; analyze limpo.

### Textos de armadilha em `dungeon_documento.dart` (`_armadilhas`) vs LB1 p. 148 (PDF 150)
- Fosso: "causando 2d6 de dano aos personagens que caírem" → livro "a todos que caírem"; "levando aqueles que caíram" → livro "levando quem caiu".
- Porta Secreta: "haja como se" → livro "aja como se".
- Spray Ácido: "até 6 metros" → livro "até 6 m" (equivalente).
- Demais (Alarme, Bloco que Cai, Dardos Envenenados, Desmoronamento, Guilhotina Oculta, Poço de Água, Portal Dimensional, Teto Retrátil): idênticos ao livro.

### Correções aplicadas (3ª rodada, revisão independente)
- **Bônus de tesouro nas colunas 13, 14 e 15.** Conferido de novo pela imagem do LB1 p. 146 (PDF 148): o "2D6*" e os três cabeçalhos (TESOURO*, TESOURO ESPECIAL*, ITEM MÁGICO*) têm o asterisco da nota "Para determinar seus tesouros, some +1 para salas de armadilhas e +2 para salas de monstros", e as três colunas terminam na linha "12-14". O +1/+2 agora vale também nas jogadas da coluna 14 (incluindo cada "Jogue Novamente") e da 15 (`room_generation_service.dart`). Com isso, a chance de item mágico fica em 6,3% (comum), 14,3% (armadilha) e 27,1% (monstro), conferida no teste estatístico.
- **Mínimo maior que o máximo** travava a página num laço infinito (`room_size_calculator.dart`). Agora a faixa é invertida, o sorteio usa um dado uniforme (d2 a d100, ou duas jogadas de d100 acima de 100) e a página avisa: "O mínimo era maior que o máximo; os dois foram trocados." Os ajustes ficam limitados a 100 salas.
- **Uma armadilha só por sala.** Em "Armadilha Especial…" o nome não aparece mais em `trap` e `specialTrap` ao mesmo tempo. O texto do livro (p. 148) volta completo, começando pelo nome, que a tela mostra em negrito como no livro.
- **"itens encontrados especial…"** é trocado pelo item da coluna 6.
- **Tela e documento exportado usam a mesma lista de campos** (`camposDaSala`/`camposDaMasmorra` em `dungeon_documento.dart`). Ela não repete o detalhe que já está no título nem o rótulo "Tesouro Especial"/"Item Mágico" quando o valor vem nas colunas 14 e 15.
- **Textos de tesouro.** "1 Gema", "1 Objeto de Valor", gemas iguais agrupadas ("2 Decorativas brutas (7,5 PO cada)") e objetos iguais em "n unidades". Os números saem com ponto de milhar ("6.000 PP", via `formatMilhar`/`formatMoedas`). A Tabela 9.3 lista só o que saiu ("40 PO + 300 PP + 1 Gema: … + Item mágico: …").
- **Ficha da masmorra.** O porte vem da coluna 9 (Pequena/Média/Grande). "Construída ou habitada por" (cabeçalho da coluna 2), e a coluna 3 aparece como "Os construtores estão: em outro local". O exemplo da p. 144 mostra que ela fala dos construtores.
- **Rumor.** A concordância usa uma lista de nomes femininos (9.1 e A13): "Um Fantasma", "Uma Esfinge", "Uma das Patrulhas decapitada", "A líder da masmorra, uma Sombra,". "Hidra (5 cabeças)" vira "Hidra de 5 cabeças" e "Licantropo, Homem-Lobo" vira "Homem-Lobo". Os testes cobrem todas as combinações das colunas 13-15 com os ocupantes da 9.1 e todos os monstros das A13.
- **Encontros (A13).** O ocupante guarda a quantidade sorteada ("Orc (5)", "Lobo (solitário)"). O "Novo Monstro" da coluna 10 sai da mesma tabela de encontro. Sem ela, o texto é "Um monstro novo à escolha do Mestre" (p. 148: "escolha um de acordo com o nível e poder de sua aventura").
- **Ajustes.** Ligar os encontros não liga mais o tesouro por nível. "Perigo" virou "Dificuldade da tabela". O nível do grupo heroico (3º-5º) usa a faixa 4º-5º da 9.3 quando o nível do tesouro não foi escolhido, e as seis faixas continuam selecionáveis.
- **Tesouro por nível (9.3).** A coluna 13 continua decidindo se a sala tem tesouro, e a 9.3 dá o valor de quem tem. O livro só diz "adotar um padrão de equivalência como a apresentada na tabela 9-3" (p. 148, "Equilibrando Tesouros").
- `Dungeon.toString`/`Room.toString` em português.

### Livro III (Monstros & Inimigos)

- **Ocupantes da 9.1.** Os ocupantes I e II rolam o número de covil, o Y de "X (Y)" (LB3 p. 8), com a rolagem à mostra: "Orcs, 1d6 × 10: 40", "Limo Cinzento, 1". O Líder é um só e fica sem número. Fungos Pigmeu dão 3d10 × 10 no covil, e o número fica como está no livro.
- **Ficha.** A ficha e o documento ganham "Ficha: Livro III, Orcs na p. 141, Kobolds na p. 118 e Hobgoblin na p. 110". "Dragão" aponta para a abertura dos Dragões (p. 44). O Necromante não tem entrada no LB3.
- **Tabelas A13.** O Novo Monstro e os ocupantes tirados das A13 mostram a rolagem da célula ("Orc, 2d4: 5"). Vale o número da tabela (LB3 p. 213), que nem sempre é o X da entrada.
- **Frequência.** A p. 213 manda testar a cada 2, 3 ou 4 turnos conforme os encontros sejam comuns, incomuns ou raros, sem dar raridade por monstro. O seletor ficou na página de Encontros, no Subterrâneo, e não na ficha da masmorra.
- Testes em `test/data/monstros_lb3_uso_test.dart`.

## Revisão de 17/12/2026 (branch `correcoes-review`)
- **Porte e código morto** (a90663c): o porte segue o número de salas. Fora das faixas da tabela, até 10 salas é Pequena, até 13 Média, e acima disso Grande. Saíram `toDto`, `regenerateOccupants` e o `TreasureDto`.
- **Edições do Mestre** (e5f4213):
  - trocar ocupante ou líder muda as salas, o rumor e a "Ficha";
  - Porta Secreta posta ou tirada muda a planta;
  - o .dd2vtt sai sem o "S" (LB1 p.148);
  - o PDF respeita 4096 px.
- **Sessão guardada** (337f29c): masmorra, mapa, edições, sala atual e ajustes voltam depois de recarregar.
- **Relógio de turnos** (27f8c2c, LB1 p.72-73):
  - teste de errante a cada 2 turnos; o monstro fica a critério do Mestre;
  - tocha de 6 turnos e lanterna de 24;
  - descanso a cada 5 turnos, com exaustão.
- **Sala principal** (9f5071f, LB1 p.144):
  - é a sala com mais corredores até a entrada, já que o livro pede caminho longo entre as duas;
  - o mapa marca com um anel e o cartão diz que o Líder pode estar ali;
  - o documento leva a linha "Sala principal" e o Líder na sala.
  - A escolha pelo grafo é do app: o livro só diz para destacá-la.

### Verificação
- `flutter analyze`: nenhum aviso.
- `flutter test`: 1128 testes passando, sem `print` na saída.
- `flutter build web --release`: compila.

## Segunda revisão de 17/12/2026
- **Inimigos**: conferidos de novo contra o LB1.
  - Toda masmorra sorteia Ocupante I, Ocupante II e Líder na Tabela 9.1, colunas 10 a 12 (p.142).
  - As salas de Monstro da Tabela 9.2, coluna 10 (p.145), põem esses ocupantes e o Novo Monstro nas salas. Sem as tabelas de encontro, o Novo Monstro fica à escolha do Mestre (p.147).
  - A chave "Ocupantes pelas tabelas de encontro" tira os três, e o Novo Monstro, das tabelas A13.
  - A sala principal é onde o grupo pode encontrar o Líder (p.144).
- **Sessão antiga** (56551ae): uma sessão gravada antes do relógio abre a mesma masmorra, em vez de gerar outra e perder as edições do Mestre.

### Verificação
- `flutter analyze`: nenhum aviso.
- `flutter test`: 1139 testes passando, sem `print` na saída.
- `flutter build web --release`: compila.
