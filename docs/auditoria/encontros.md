# Auditoria — Módulo Encontros (tabelas A13) vs. livros oficiais OD2

**Fonte oficial:** *OD2 Guia de Campanha – Ermos DIGITAL.pdf*, Apêndice C "Tabelas de Encontros" (PDF pp. 88–99, páginas impressas 86–97). O Livro II não contém as tabelas A13 (busca por "A13" não encontrou nada). Regras de chance de encontro: Ermos, Tabela 3.1 (PDF 40, p.38) e "Frequência" (PDF 41, p.39); procedimento de viagem, passo 6 (PDF 106, sem número impresso).
**Repo:** `(caminho local)` (somente leitura, nada foi editado).
**Método:** transcrevi as 12 tabelas do livro (pdftotext -layout, e conferi com imagem as pp. 90/92, 93/95 e 97/99), depois um script comparou cada célula com os arquivos Dart e simulou a lógica de quantidade do serviço (`work/compare.py`, saída bruta em `work/diffs.txt`).

---

## 1. Problemas de regra (graves) — o gerador não segue o livro

| # | Onde | App | Livro | Severidade |
|---|------|-----|-------|------------|
| R1 | `lib/services/encounter_generation_service.dart:526-583` (`_getMonsterFromTableReference`, `_getRandomAnimal`, `_getRandomHuman`, `_getRandomAnyMonster`, `_getRandomExtraplanar`) | Toda célula "Jogue na Tabela …" vira um monstro **fixo**: Animais → um animal fixo por terreno (Subterrâneo=Rato, Planície=Búfalo, Colina=Javali, Montanha=Águia, Pântano=Crocodilo, Geleira=Urso Polar, Deserto=Camelo, Floresta=Lobo); Humanos → sempre "Cultistas"; Qualquer I/II/III → sempre "Goblin"; Extraplanar I/II/III → sempre "Diabrete". As tabelas A13.9–A13.12 do app nunca são roladas. | "Jogue na Tabela de Animais / Qualquer I/II/III / Humanos e Semi-Humanos / Extraplanar I/II/III" = rolar na subtabela (A13.12 1d6 pela coluna do terreno; A13.9 coluna I/II/III; A13.11 2d6; A13.10 1d8 coluna I/II/III). Ermos PDF 89–99, pp. 87–97. | Regra errada. Cerca de 5 a 6 dos 12 resultados de cada tabela de terreno ficam errados. |
| R2 | `encounter_generation_service.dart:294-331` (`_rollForTableReference`) | Para essas referências o app inventa uma quantidade: Animais 1d6, Qualquer 1d4, Humanos 1d6, Extraplanar 1d4. | A quantidade vem da célula da subtabela, se houver. A A13.12 (Animais), a A13.10 e a A13.11 não trazem números. Pela regra "Solitário: se não houver um número ao lado do encontro significa que este é um encontro do tipo solitário" (PDF 88, p.86), esses resultados seriam solitários. | Regra errada |
| R3 | `encounter_generation_service.dart:165-509` (`_isSolitaryMonster` + `_getDefaultQuantityForMonster`) | A quantidade fica presa ao **tipo de monstro**, não à célula. Além disso, a lista de solitários é checada antes e sobrepõe o `switch`. Resultado: 66 células com quantidade errada (lista completa na seção 3). Exemplos: Troll é sempre 1d6, mas o livro dá 1d3, 1d6, 1d8, 2d6 ou 4d4 conforme a célula. Treant, Górgon, Harpia, Wyvern, Gigante da Colina, Urso Coruja, Árvore Maldita, Escorpião Gigante, Drider e Devorador de Cérebro saem como solitários, mas o livro dá número. Monstros que não estão no `switch` caem no `default` 1d4 (por exemplo Múmia, Zumbi, Sombra, Grifo, Banshee, Dragão de Ossos Jovem, dragões das Sombras). | O número entre parênteses é próprio de cada célula, e sem número o encontro é solitário (PDF 88, p.86). | Regra errada |
| R4 | `lib/tables/humans_table.dart:21,27-83,110-115` + `lib/tables/base_table.dart:120-139` | A tabela A13.11 usa `custom2d6`, que tem `diceSides=6`, então `maxRoll=6`. Rolagens de 7 a 12 lançam `ArgumentError`. O índice é `roll-1`, então o 2 cai em Cultistas, deslocando tudo em uma linha. "Jogue na Coluna Especial" foi trocado por "Homens das Cavernas" fixo. A coluna Especial tem 10 itens (precisa de 11: falta o segundo "Elfos"). `getSpecialResult` usa uma condição inventada (`roll==2||roll==6`). Hoje é código morto por causa de R1, mas quebra quando R1 for corrigido. | A13.11 (PDF 98, p.96): 2D6. Linhas 2 e 12 = "Jogue na Coluna Especial". 3 Cultistas, 4 Aventureiros Iniciantes/Experientes, 5 Mercenários, 6 Patrulhas, 7 Homens Comuns, 8 Mercadores, 9 Bandidos, 10 Nobres, 11 Nômades. Especial: 2 Homens das Cavernas, 3 Halflings, 4 Elfos, 5 Elfos, 6 Fanáticos, 7 Fanáticos, 8 Berserkers, 9 Berserkers, 10 Anões, 11 Anões, 12 Gnomos. | Regra errada |
| R5 | `humans_table.dart:46,60` | Colunas 3º–5º e 6º+, linha 4: "Aventureiros Iniciantes" (`noviceAdventurers`). Não existe enum para "Aventureiros Experientes". | "Aventureiros Experientes" (PDF 98, p.96) | Erro de dado |
| R6 | `lib/services/dungeon_data_service.dart:319-337` (ocupantes da masmorra via A13) | As referências viram textos fixos: Animais='Rato Gigante' em qualquer terreno; Qualquer I/II/III='Goblin'/'Orc'/'Ogre' (em inglês); Extraplanar I='Imp', II='Demônio Menor', III='Demônio Maior'. Nenhum desses resultados existe na A13.10 (o livro usa Diabrete, Homem Esguio etc.). | Igual a R1 | Regra errada (fora dos arquivos listados, mas usa as A13) |
| R7 | Módulo inteiro (o app não tem teste de chance de encontro) | O módulo só sorteia "qual encontro". Não implementa **se** o encontro acontece. | Tabela 3.1 (PDF 40, p.38): dado por terreno = Planície/Colina d6, Floresta d10, Deserto/Geleira/Pântano d8, Montanha d10. Periculosidade do Hex: Normal 1, Perigoso 1-2, Extremo 1-3 chances. Frequência (PDF 41, p.39): um teste a cada Hex adentrado, mais um teste extra ao Explorar e outro ao Caçar. | Faltando |

## 2. Erros de célula (nome do monstro)

| Tabela | file:line | App | Livro (citação) | Fonte | Severidade |
|---|---|---|---|---|---|
| A13.4 Montanhas, 6º+, linha 10 | `lib/tables/mountains_encounter_table.dart:70` | `MonsterType.iceGiant` "Gigante de Gelo" (solitário) | "Gigante da Colina (1d4)" | PDF 92, p.90 (conferido na imagem) | Erro de dado |
| A13.6 Geleiras, 3º–5º, linha 3 | `lib/tables/glaciers_encounter_table.dart:47` | `MonsterType.troll` "Troll" (1d6) | "Orc (6d6)" | PDF 94, p.92 | Erro de dado |
| A13.7 Deserto, 3º–5º, linha 9 | `lib/tables/deserts_encounter_table.dart:53` | `scarletWorm` "Verme Escarlate" | "Ogro (1d6)" | PDF 95, p.93 (conferido na imagem) | Erro de dado |
| A13.7 Deserto, 3º–5º, linha 10 | `lib/tables/deserts_encounter_table.dart:54` | `mummy` "Múmia" | "Verme Escarlate" | PDF 95, p.93 (conferido na imagem) | Erro de dado |
| A13.12 Animais, Planície, linhas 3–6 | `lib/tables/animals_table.dart:41-44` | Leão, Rinoceronte, Javali, Águia | "3 Hiena, 4 Leão, 5 Rinoceronte, 6 Javali" (falta Hiena, a lista está deslocada e "Águia" está sobrando) | PDF 99, p.97 (imagem) | Erro de dado |
| A13.12 Animais, Montanha, linhas 4–5 | `lib/tables/animals_table.dart:60-61` | Urso Negro, Formiga Gigante | "4 Dente-de-Sabre, 5 Urso Negro" (falta Dente-de-Sabre) | PDF 99, p.97 (imagem) | Erro de dado |
| A13.12 Animais (nome da tabela) | `lib/tables/animals_table.dart:6,12`; `lib/tables/table_manager.dart:89` | "Tabela A13.2 - Animais" | "TABELA A13.12" | PDF 99, p.97 | Erro de digitação |
| Enum | `lib/enums/table_enums.dart` (`MonsterType`) | Faltam "Hiena", "Dente-de-Sabre" e "Aventureiros Experientes" | idem | PDF 98–99 | Faltando |
| Enum | `table_enums.dart` `owlbear('Urso-Coruja')` | "Urso-Coruja" | "Urso Coruja" (sem hífen) | PDF 96, p.94 | Erro de digitação (cosmético) |
| Enum | `table_enums.dart` `fireGiant('Ferra Refratora')` / `fireGiant2('Gigante do Fogo')` | O texto bate com o livro, mas o identificador `fireGiant` é enganoso (é a "Ferra Refratora"). | "Ferra Refratora (1d4)", provável erro do próprio livro para "Fera Refratora" | PDF 92, p.90 | Cosmético (nomenclatura) |
| Hidra | `swamps_encounter_table.dart:39,54,69` | "Hidra" solitária, sem cabeças | "Hidra (5 cabeças)", "Hidra (5+1d3 cabeças)", "Hidra (8+1d4 cabeças)" | PDF 93, p.91 | Faltando (o número de cabeças não é modelado) |
| Dragões | `encounter_generation_service.dart:485-503` | Os dragões (Azul, Dourado, Vermelho, Negro, Branco, Verde, jovens e adultos) recebem quantidade 1, mas `isSolitary=false`, então a tela mostra "(1)" em vez de "(Solitário)". 14 células. | sem número = solitário | PDF 88, p.86 | Cosmético |
| Serviço | `encounter_generation_service.dart:423` e `:449` | `case MonsterType.iceGiant` aparece duplicado (1d4 e depois 1, um deles é inalcançável). Os cases `blackSpiderGiantForest` e `werebearForest` nunca são usados, porque a tabela Florestas usa `blackSpiderGiant`/`werebear`. | — | — | Defeito de código |

## 3. Quantidades divergentes, célula a célula (66 casos de regra errada)

Colunas: tabela (fonte) | arquivo:linha | linha/coluna (col1 = 1º–2º, col2 = 3º–5º, col3 = 6º+) | enum | valor efetivo no app | livro. "solitário" = está em `_isSolitaryMonster` (quantidade 1). "fallback" = `default` 1d4.

| Tabela | file:line | Célula | Enum | App | Livro |
|---|---|---|---|---|---|
| A13.1 (PDF 89, p.87) | tables/subterranean_encounter_table.dart:41 | row12 col1 | `MonsterType.youngBoneDragon` | app='Dragão de Ossos Jovem' qty=1d4 (fallback) | book='Dragão de Ossos Jovem' |
| A13.1 (PDF 89, p.87) | tables/subterranean_encounter_table.dart:61 | row2 col3 | `MonsterType.shriekerFungus` | app='Fungo Gritador' qty=solitário | book='Fungo Gritador (2d4)' |
| A13.1 (PDF 89, p.87) | tables/subterranean_encounter_table.dart:67 | row8 col3 | `MonsterType.drider` | app='Drider' qty=solitário | book='Drider (1d3)' |
| A13.1 (PDF 89, p.87) | tables/subterranean_encounter_table.dart:68 | row9 col3 | `MonsterType.brainDevourer` | app='Devorador de Cérebro' qty=solitário | book='Devorador de Cérebro (1d4)' |
| A13.2 (PDF 90, p.88) | tables/plains_encounter_table.dart:53 | row8 col2 | `MonsterType.troll` | app='Troll' qty=1d6 | book='Troll (1d3)' |
| A13.2 (PDF 90, p.88) | tables/plains_encounter_table.dart:55 | row10 col2 | `MonsterType.gorgon` | app='Górgon' qty=solitário | book='Górgon (1d2)' |
| A13.2 (PDF 90, p.88) | tables/plains_encounter_table.dart:63 | row3 col3 | `MonsterType.gorgon` | app='Górgon' qty=solitário | book='Górgon (1d2)' |
| A13.2 (PDF 90, p.88) | tables/plains_encounter_table.dart:66 | row6 col3 | `MonsterType.treant` | app='Treant' qty=solitário | book='Treant (1d4)' |
| A13.3 (PDF 91, p.89) | tables/hills_encounter_table.dart:40 | row10 col1 | `MonsterType.ogre` | app='Ogro' qty=1d6 | book='Ogro (1d2)' |
| A13.3 (PDF 91, p.89) | tables/hills_encounter_table.dart:48 | row3 col2 | `MonsterType.oniMage` | app='Oni Mago' qty=1d4 | book='Oni Mago (1d2)' |
| A13.3 (PDF 91, p.89) | tables/hills_encounter_table.dart:54 | row9 col2 | `MonsterType.griffon` | app='Grifo' qty=1d4 (fallback) | book='Grifo (1d3)' |
| A13.3 (PDF 91, p.89) | tables/hills_encounter_table.dart:55 | row10 col2 | `MonsterType.troll` | app='Troll' qty=1d6 | book='Troll (1d8)' |
| A13.3 (PDF 91, p.89) | tables/hills_encounter_table.dart:66 | row6 col3 | `MonsterType.gorgon` | app='Górgon' qty=solitário | book='Górgon (1d2)' |
| A13.3 (PDF 91, p.89) | tables/hills_encounter_table.dart:68 | row8 col3 | `MonsterType.treant` | app='Treant' qty=solitário | book='Treant (1d4)' |
| A13.3 (PDF 91, p.89) | tables/hills_encounter_table.dart:71 | row11 col3 | `MonsterType.hillGiant` | app='Gigante da Colina' qty=solitário | book='Gigante da Colina (1d4)' |
| A13.4 (PDF 92, p.90) | tables/mountains_encounter_table.dart:51 | row6 col2 | `MonsterType.griffon` | app='Grifo' qty=1d4 (fallback) | book='Grifo (1d3)' |
| A13.4 (PDF 92, p.90) | tables/mountains_encounter_table.dart:55 | row10 col2 | `MonsterType.wyvern` | app='Wyvern' qty=solitário | book='Wyvern (1d2)' |
| A13.4 (PDF 92, p.90) | tables/mountains_encounter_table.dart:62 | row2 col3 | `MonsterType.harpy` | app='Harpia' qty=solitário | book='Harpia (1d6)' |
| A13.5 (PDF 93, p.91) | tables/swamps_encounter_table.dart:38 | row9 col1 | `MonsterType.sibilant` | app='Sibilante' qty=4d4 | book='Sibilante (2d4)' |
| A13.5 (PDF 93, p.91) | tables/swamps_encounter_table.dart:39 | row10 col1 | `MonsterType.hydra` | app='Hidra' qty=solitário | book='Hidra (5 cabeças)' |
| A13.5 (PDF 93, p.91) | tables/swamps_encounter_table.dart:52 | row8 col2 | `MonsterType.troll` | app='Troll' qty=1d6 | book='Troll (1d8)' |
| A13.5 (PDF 93, p.91) | tables/swamps_encounter_table.dart:54 | row10 col2 | `MonsterType.hydra` | app='Hidra' qty=solitário | book='Hidra (5+1d3 cabeças)' |
| A13.5 (PDF 93, p.91) | tables/swamps_encounter_table.dart:61 | row2 col3 | `MonsterType.giantViper` | app='Víbora Gigante' qty=solitário | book='Víbora Gigante (1d2)' |
| A13.5 (PDF 93, p.91) | tables/swamps_encounter_table.dart:62 | row3 col3 | `MonsterType.troll` | app='Troll' qty=1d6 | book='Troll (4d4)' |
| A13.5 (PDF 93, p.91) | tables/swamps_encounter_table.dart:69 | row10 col3 | `MonsterType.hydra` | app='Hidra' qty=solitário | book='Hidra (8+1d4 cabeças)' |
| A13.6 (PDF 94, p.92) | tables/glaciers_encounter_table.dart:37 | row8 col1 | `MonsterType.goblin` | app='Goblin' qty=1d6 | book='Goblin (2d6)' |
| A13.6 (PDF 94, p.92) | tables/glaciers_encounter_table.dart:38 | row9 col1 | `MonsterType.hobgoblin` | app='Hobgoblin' qty=1d6 | book='Hobgoblin (2d6)' |
| A13.6 (PDF 94, p.92) | tables/glaciers_encounter_table.dart:39 | row10 col1 | `MonsterType.ogre` | app='Ogro' qty=1d6 | book='Ogro' |
| A13.6 (PDF 94, p.92) | tables/glaciers_encounter_table.dart:50 | row6 col2 | `MonsterType.troll` | app='Troll' qty=1d6 | book='Troll (1d8)' |
| A13.6 (PDF 94, p.92) | tables/glaciers_encounter_table.dart:61 | row2 col3 | `MonsterType.troll` | app='Troll' qty=1d6 | book='Troll (2d6)' |
| A13.6 (PDF 94, p.92) | tables/glaciers_encounter_table.dart:65 | row6 col3 | `MonsterType.werebear` | app='Licantropo, Homem-Urso' qty=solitário | book='Licantropo, Homem-Urso (1d3)' |
| A13.6 (PDF 94, p.92) | tables/glaciers_encounter_table.dart:68 | row9 col3 | `MonsterType.iceGolem` | app='Golem de Gelo' qty=solitário | book='Golem de Gelo (1d3)' |
| A13.7 (PDF 95, p.93) | tables/deserts_encounter_table.dart:32 | row3 col1 | `MonsterType.sibilant` | app='Sibilante' qty=4d4 | book='Sibilante (2d4)' |
| A13.7 (PDF 95, p.93) | tables/deserts_encounter_table.dart:38 | row9 col1 | `MonsterType.ogre` | app='Ogro' qty=1d6 | book='Ogro' |
| A13.7 (PDF 95, p.93) | tables/deserts_encounter_table.dart:39 | row10 col1 | `MonsterType.mummy` | app='Múmia' qty=1d4 (fallback) | book='Múmia' |
| A13.7 (PDF 95, p.93) | tables/deserts_encounter_table.dart:47 | row3 col2 | `MonsterType.mummy` | app='Múmia' qty=1d4 (fallback) | book='Múmia (1d4)' |
| A13.7 (PDF 95, p.93) | tables/deserts_encounter_table.dart:61 | row2 col3 | `MonsterType.scorpionGiantDesert` | app='Escorpião Gigante' qty=solitário | book='Escorpião Gigante (2d4)' |
| A13.7 (PDF 95, p.93) | tables/deserts_encounter_table.dart:62 | row3 col3 | `MonsterType.orc` | app='Orc' qty=2d4 | book='Orc (10d4)' |
| A13.7 (PDF 95, p.93) | tables/deserts_encounter_table.dart:65 | row6 col3 | `MonsterType.scarletWorm` | app='Verme Escarlate' qty=solitário | book='Verme Escarlate (1d3)' |
| A13.7 (PDF 95, p.93) | tables/deserts_encounter_table.dart:67 | row8 col3 | `MonsterType.mummy` | app='Múmia' qty=1d4 (fallback) | book='Múmia (2d4)' |
| A13.8 (impressa 'A13.6') (PDF 96, p.94) | tables/forests_encounter_table.dart:50 | row6 col2 | `MonsterType.owlbear` | app='Urso-Coruja' qty=solitário | book='Urso Coruja (1d4)' |
| A13.8 (impressa 'A13.6') (PDF 96, p.94) | tables/forests_encounter_table.dart:54 | row10 col2 | `MonsterType.wyvern` | app='Wyvern' qty=solitário | book='Wyvern (1d2)' |
| A13.8 (impressa 'A13.6') (PDF 96, p.94) | tables/forests_encounter_table.dart:61 | row2 col3 | `MonsterType.blackSpiderGiant` | app='Aranha Negra Gigante' qty=solitário | book='Aranha Negra Gigante (3d6)' |
| A13.8 (impressa 'A13.6') (PDF 96, p.94) | tables/forests_encounter_table.dart:62 | row3 col3 | `MonsterType.harpy` | app='Harpia' qty=solitário | book='Harpia (2d4)' |
| A13.8 (impressa 'A13.6') (PDF 96, p.94) | tables/forests_encounter_table.dart:67 | row8 col3 | `MonsterType.cursedTree` | app='Árvore Maldita' qty=solitário | book='Árvore Maldita (1d3)' |
| A13.8 (impressa 'A13.6') (PDF 96, p.94) | tables/forests_encounter_table.dart:68 | row9 col3 | `MonsterType.owlbear` | app='Urso-Coruja' qty=solitário | book='Urso Coruja (2d4)' |
| A13.8 (impressa 'A13.6') (PDF 96, p.94) | tables/forests_encounter_table.dart:69 | row10 col3 | `MonsterType.treant` | app='Treant' qty=solitário | book='Treant (1d4)' |
| A13.8 (impressa 'A13.6') (PDF 96, p.94) | tables/forests_encounter_table.dart:70 | row11 col3 | `MonsterType.werebear` | app='Licantropo, Homem-Urso' qty=solitário | book='Licantropo, Homem-Urso (1d3)' |
| A13.9 (PDF 97, p.95) | tables/any_habitat_table.dart:35 | row6 col1 | `MonsterType.zombie` | app='Zumbi' qty=1d4 (fallback) | book='Zumbi (2d4)' |
| A13.9 (PDF 97, p.95) | tables/any_habitat_table.dart:36 | row7 col1 | `MonsterType.ghoul` | app='Ghoul' qty=1d4 (fallback) | book='Ghoul (1d6)' |
| A13.9 (PDF 97, p.95) | tables/any_habitat_table.dart:37 | row8 col1 | `MonsterType.inhumano` | app='Inumano' qty=1d4 (fallback) | book='Inumano (1d6)' |
| A13.9 (PDF 97, p.95) | tables/any_habitat_table.dart:38 | row9 col1 | `MonsterType.shadow` | app='Sombra' qty=1d4 (fallback) | book='Sombra (1d8)' |
| A13.9 (PDF 97, p.95) | tables/any_habitat_table.dart:39 | row10 col1 | `MonsterType.homunculus` | app='Homúnculo' qty=1d4 (fallback) | book='Homúnculo (1d3)' |
| A13.9 (PDF 97, p.95) | tables/any_habitat_table.dart:40 | row11 col1 | `MonsterType.woodGolem` | app='Golem de Madeira' qty=1d4 (fallback) | book='Golem de Madeira (1d4)' |
| A13.9 (PDF 97, p.95) | tables/any_habitat_table.dart:41 | row12 col1 | `MonsterType.youngShadowDragon` | app='Dragão das Sombras Jovem' qty=1d4 (fallback) | book='Dragão das Sombras Jovem' |
| A13.9 (PDF 97, p.95) | tables/any_habitat_table.dart:45 | row1 col2 | `MonsterType.wereRat` | app='Licantropo, Homem-Rato' qty=1d4 (fallback) | book='Licantropo, Homem-Rato (1d8)' |
| A13.9 (PDF 97, p.95) | tables/any_habitat_table.dart:47 | row3 col2 | `MonsterType.gargoyle` | app='Gárgula' qty=1d4 (fallback) | book='Gárgula (1d6)' |
| A13.9 (PDF 97, p.95) | tables/any_habitat_table.dart:48 | row4 col2 | `MonsterType.wereBoar` | app='Licantropo, Homem-Javali' qty=1d4 (fallback) | book='Licantropo, Homem-Javali (1d4)' |
| A13.9 (PDF 97, p.95) | tables/any_habitat_table.dart:50 | row6 col2 | `MonsterType.medusa2` | app='Medusa' qty=1d4 (fallback) | book='Medusa (1d3)' |
| A13.9 (PDF 97, p.95) | tables/any_habitat_table.dart:51 | row7 col2 | `MonsterType.wereCat` | app='Licantropo, Homem-Gato' qty=1d4 (fallback) | book='Licantropo, Homem-Gato (1d4)' |
| A13.9 (PDF 97, p.95) | tables/any_habitat_table.dart:52 | row8 col2 | `MonsterType.apparition` | app='Aparição' qty=1d4 (fallback) | book='Aparição (1d4)' |
| A13.9 (PDF 97, p.95) | tables/any_habitat_table.dart:53 | row9 col2 | `MonsterType.specter` | app='Espectro' qty=1d4 (fallback) | book='Espectro (1d4)' |
| A13.9 (PDF 97, p.95) | tables/any_habitat_table.dart:54 | row10 col2 | `MonsterType.troll` | app='Troll' qty=1d6 | book='Troll (1d8)' |
| A13.9 (PDF 97, p.95) | tables/any_habitat_table.dart:55 | row11 col2 | `MonsterType.banshee` | app='Banshee' qty=1d4 (fallback) | book='Banshee' |
| A13.9 (PDF 97, p.95) | tables/any_habitat_table.dart:56 | row12 col2 | `MonsterType.shadowDragon` | app='Dragão das Sombras' qty=1d4 (fallback) | book='Dragão das Sombras' |
| A13.9 (PDF 97, p.95) | tables/any_habitat_table.dart:67 | row8 col3 | `MonsterType.stormGiant` | app='Gigante da Tempestade' qty=1d4 (fallback) | book='Gigante da Tempestade' |

Mais 14 células de dragão (jovem/adulto) são só cosméticas: aparecem como "(1)" em vez de "Solitário" (seção 2).

## 4. Faltando no app

- **Oceanos** (PDF 88, p.86): "recomendamos que um encontro em região de oceano use as tabelas dos terrenos vizinhos ou a tabela A13.9". O app não tem opção Oceano (`TerrainType`, `table_enums.dart:415-429`). Daria para resolver com um apelido para A13.9.
- **Teste de chance de encontro** (Tabela 3.1 + periculosidade + frequência). Ver R7.
- **Cabeças da Hidra** (ver seção 2).
- **"Aventureiros Experientes", "Hiena", "Dente-de-Sabre"** (enums).
- **A13.11 coluna Especial**: falta o segundo "Elfos" (linha 5) e não existe o redirecionamento "Jogue na Coluna Especial".

## 5. O que foi conferido e está correto

- **Dados por dificuldade**: Fácil 1d6, Mediano 1d10, Desafiador 1d12 (`table_enums.dart:388-393`), igual ao livro (PDF 88, p.86). O serviço rola o dado escolhido sobre as 12 linhas, o que bate com as linhas tracejadas após 6 e 10 vistas nas imagens. A tela esconde os níveis `custom*` (`encounters_page.dart:256-257`).
- **Colunas por nível**: 1º–2º / 3º–5º / 6º+. O app usa 3º–5º, como os cabeçalhos das tabelas.
- **Estrutura das linhas** (todas as 8 tabelas de terreno): linha 1 Animais, 4 Qualquer (I/II/III conforme a coluna), 5 Humanos, 7 Extraplanar I/II/III, 11 Qualquer da coluna seguinte (col1→II, col2→III), 12 dragão jovem/adulto/velho. Tudo correto.
- **Nomes de monstros** corretos em todas as células de A13.1 Subterrâneo, A13.2 Planícies, A13.3 Colinas, A13.5 Pântanos, A13.8 Florestas e A13.9 Qualquer Habitat, e em A13.4, A13.6 e A13.7, exceto as 4 células da seção 2.
- **A13.10 Extraplanar** (1d8, 3 colunas, 24 células): todas corretas (`extraplanar_table.dart`). O dado 1d8 é fixo (`encounter_generation_service.dart:67-73`).
- **A13.12 Animais**: Subterrâneo, Colina, Pântano, Geleira, Deserto e Floresta corretos. Só Planície e Montanha divergem.
- **Quantidades corretas** em muitas células: Rato Gigante 3d6, Kobold 4d4, Troglodita 1d8, Thoul 1d6, Fungo Pigmeu 2d6, Fungo Violeta 1d4, Elfo Drow 2d4, Bugbear 2d4, Derro 2d4, Gnoll 1d6, Goblin 1d6 (exceto Geleira linha 8), Homem Lagarto 2d4, Orc 2d4 (exceto Deserto 10d4), Cão Infernal 2d4, Oni Mago 1d4 (Planície), Drakold 4d4, Hobgoblin 1d6 (exceto Geleira linha 9), Stirge 1d10, Sibilante 4d4 (exceto Pântano e Deserto 2d4), Mantícora 1d2, Worg 1d3, Víbora Gigante (Pântano col2, solitária), e os solitários verdadeiros (Otyugh, Roper, Observador, Basilisco, Quimera, Bulette, Esfinge, Ciclope, Ettin, Cocatriz, Bruxa, Naga Negra, Fogo Fátuo, Remorhaz, Golem de Pedra, Cavaleiro da Morte, Golem de Carne, Fantasma, Lich etc.).
- **Ajuste de quantidade**: o livro diz "aumentando ou diminuindo em 50% a quantidade sorteada" (PDF 88, p.86). A tela usa um slider de -50% a +50% (`encounters_page.dart:132-134`). O modelo aceita ±100% (`encounter_generation.dart:105-115`), mais que o livro, sem impacto na tela.
- **Tabela A1.1 Guardiões** (Ermos PDF 78, p.76; não é do módulo Encontros): enums em `lib/enums/exploration_enums.dart:279-360`. As 6 colunas (Tipo, Armadilha, Gigantes, Mortos-Vivos, Outros, Dragões) batem nos nomes e na ordem. Danos das armadilhas: ver INCERTO.

## 6. INCERTO

- **Nível dos Heroicos**: o texto do livro diz "Heroicos, para personagens de 3º a 4º nível" e "Avançado … a partir do 6º nível" (PDF 88, p.86), mas todos os cabeçalhos das tabelas dizem "3º a 5º nível". O app usa 3º–5º. Parece erro do livro, não do app.
- **Número impresso da tabela de Florestas**: o livro imprime "TABELA A13.6" (PDF 96, p.94), repetindo o número de Geleiras. O app usa A13.8, que é a sequência lógica (A13.7 Deserto, A13.9 Qualquer). Provável errata do livro.
- **"Ferra Refratora"**: está assim no livro. Pode ser errata de "Fera Refratora". Não alterei.
- **Dado de Montanha na chance de encontro**: a Tabela 3.1 dá d10. O resumo da p. final (PDF 106) lista "Floresta: 1d10" e de novo "Floresta/Montanha: 1d10". É inconsistência de diagramação do livro, mas o valor (d10) é o mesmo.
- **A1.1, detalhes das armadilhas** (`lib/services/exploration_service.dart` ~5677-5689): o app usa "1d4 de dano ácido" e "Teto retrátil: Morte em 1d8 turnos", e acrescenta "1-2 chances em 1d6 de não haver estacas". O livro só traz "(1d4 de dano)" e "(morte)". Não achei os textos extras na A1.1. Podem vir de outro livro (LB1/LB2), o que não verifiquei.
- **Chance de encontro em masmorra/subterrâneo** (texto do Solo Dragon "a cada 2 turnos, 1 em 1d6; barulho/luz 1–2", `solo_dragon_page.dart:277`): fora do escopo, não conferido contra o LB1/LB2.

---
Arquivos de trabalho: `(arquivo de trabalho local)` (script de comparação, livro transcrito), `(arquivo de trabalho local)` (saída bruta).

---

## Correções aplicadas (branch `repaginada`, sem commit)

**Dados das tabelas**
- Cada célula agora é um `EncounterEntry` (`lib/tables/base_table.dart`): monstro + expressão de quantidade impressa no livro ("2d4", nulo = solitário), ou `TableReference` ("Jogue na Tabela ..."), ou cabeças da Hidra ("5", "5+1d3", "8+1d4"). Novas bases: `LeveledEncounterTable` (3 colunas por nível) e `TerrainEncounterTable`. `MonsterTable` ganhou `source` (página do livro) e `diceNotation`.
- As 9 tabelas de terreno (A13.1 a A13.9) foram regeneradas a partir da transcrição do livro (`work/gen.py`). Isso corrige Montanhas 6º+ linha 10 (Gigante da Colina 1d4), Geleiras 3º-5º linha 3 (Orc 6d6) e Deserto 3º-5º linhas 9 e 10 (Ogro 1d6 / Verme Escarlate), e aplica todas as 66 quantidades por célula.
- A13.12 Animais: nome corrigido, 8 colunas por terreno (`getByTerrain`), com Hiena e Dente-de-Sabre incluídos.
- A13.11 Humanos: 2d6 (de 2 a 12), sem erro nos resultados de 7 a 12. Linhas 2 e 12 apontam para `TableReference.humansSpecialColumn`. Coluna Especial com 11 entradas. "Aventureiros Experientes" nas colunas 3º-5º e 6º+.
- A13.10 Extraplanar: sem mudança de dados, só o novo tipo.
- Enums (`table_enums.dart`): foram removidas as duplicatas (`medusa2`, `deathKnight2`, `fleshGolem2`, `stoneGolem2`, `werebearForest`, `blackSpiderGiantForest`, `antGiantForest`, `spiderHunterGiant`, `scorpionGiantDesert`). `fireGiant` (que era a "Ferra Refratora") virou `refractoryBeast`, e `fireGiant2` virou `fireGiant`. Entraram `hyena`, `sabertooth`, `experiencedAdventurers`, `TerrainType.oceans`, `DangerLevel` (Normal 1 / Perigoso 2 / Extremo 3) e `TableReference.humansSpecialColumn`. "Urso Coruja" ficou sem hífen. `custom2d6.diceSides` passou a ser 12. Comentários registram as inconsistências do livro (Heroicos 3º-4º no texto contra 3º-5º nas tabelas; A13.6 impresso na tabela de Florestas; "Ferra Refratora").
- `TableManager.encounterTableFor(TerrainType)` ganhou o caso Oceanos, que usa a A13.9.

**Serviço** (`lib/services/encounter_generation_service.dart`, reescrito)
- `generateEncounter` segue as referências recursivamente. Animais usam a coluna do terreno (1d6). Qualquer I/II/III usa a coluna indicada pela referência e o dado da dificuldade. Humanos usam a coluna do nível do grupo (2d6). Especial também rola 2d6. Extraplanar I/II/III usa 1d8. Cada passo fica registrado em `chain`.
- A quantidade sai da célula final (`rollExpression` aceita "2d4", "10d4", "5+1d3" e "5"). As cabeças da Hidra são roladas.
- Oceanos usam `request.neighborTerrain` ou, sem vizinho, a A13.9.
- Teste da Tabela 3.1: `encounterCheckDie`, `checkForEncounter` e `checksForHex` (um teste por Hex, mais um extra ao Explorar e outro ao Caçar).
- O rolador agora é injetável (`DiceRoller`), o que permite testes determinísticos.

**Modelo** (`lib/models/encounter_generation.dart`)
- Novos campos em `EncounterGeneration`: `tableTerrain`, `chain` (`List<EncounterStep>`: tabela, nome curto, dado, rolagem, texto da célula, fonte), `quantityExpression`, `quantityUnspecified` (grupos da A13.11), `hydraHeadsExpression`, `hydraHeads`.
- Getters: `monsterName`, `chainDescription`, `quantityLabel`, `summary`, `source`.
- `getAdjustedQuantity` limita o ajuste a ±50% (p. 86). As descrições não usam mais emojis.
- Novo: `EncounterCheck` e `EncounterCheckReason`. `EncounterGenerationRequest` ganhou `neighborTerrain`.

**Masmorra** (`lib/services/dungeon_data_service.dart`): os ocupantes via A13 agora chamam `EncounterGenerationService`. Saíram os helpers duplicados e os nomes inventados ('Ogre', 'Imp', 'Demônio Menor/Maior').

**Testes**
- Novo `test/services/tables/encounter_tables_book_test.dart`: confere as 12 tabelas célula a célula contra o texto do livro, com a página citada.
- `test/services/encounter_generation_service_test.dart` reescrito: cadeias, quantidades, Hidra, Oceanos, dados, ajuste e Tabela 3.1, todos com página citada.
- Removidos os 6 testes antigos por tabela, que validavam os valores errados.
- Ajustados `table_manager_test.dart` (A13.12) e `encounter_generation_simple_test.dart` (grupos sem número).
- `flutter test` em tables, encounter, dungeon_generator e integration: 187 testes passando. `flutter analyze` não acusa nada nos arquivos alterados.

**Decisões e limites**
- Animais (A13.12), Extraplanar (A13.10) e Humanos (A13.11) não trazem número no livro. Animais e Extraplanar ficam solitários pela regra da p. 86. Humanos ficam como "Grupo (tamanho no LB3)", porque o LB3 não está disponível.
- A Tabela 3.1 não cobre Subterrâneo, Qualquer Habitat, Extraplanar nem Oceanos. Para esses terrenos, `checkForEncounter` lança `ArgumentError`.

## Livro III (Monstros & Inimigos)

- `lib/data/monstros_lb3.dart` dá a página e a Quantidade de Encontro X (Y) de todas as criaturas que as A13 sorteiam. O cartão e o documento mostram "Ficha: Livro III, p. N".
- Os grupos de humanos (A13.11) rolam a composição do Apêndice VI (p. 180 a 191). A decisão antiga de "Grupo (tamanho no LB3)" não vale mais.
- As tabelas do Apêndice XIII (LB3 p. 213 a 219) são as mesmas A13. O número da célula continua valendo para o encontro, e em 89 das 166 criaturas ele não é o X da entrada.
- Subterrâneo: o seletor "Encontros" escolhe a frequência da p. 213, comuns a cada 2 turnos, incomuns a cada 3 e raros a cada 4. O dado continua 1 em 1d6, 1-2 com barulho ou luz.

## Revisão de 17/12/2026 (branch `correcoes-review`)
- **Documento** (88e04c9): leva os testes de encontro da tela e quem apareceu em cada teste positivo. Os encontros anteriores só mostram o terreno quando ele é diferente da tabela usada.
- **Grupos pequenos do LB3** (Elfos, Anões, Halflings, Gnomos e Berserkers; 88e04c9): sempre 1 Líder.
  - Com 1-2 em 1d6, um aventureiro (Elfo, Anão ou Halfling) lidera no lugar dele.
  - Nomes no plural quando há mais de um.
- **Com as tabelas A13 na masmorra** (e5f4213): o Líder é um só e as três posições não repetem a criatura.
- **Aproximação no cartão e no documento** (e3c690e):
  - Distância pelo terreno (LB2 p.84): Subterrâneo 1d6 × 3 m; Planícies, Colinas, Geleiras, Desertos e Oceanos 4d6 × 10 m; Montanhas, Florestas e Pântanos 1d6 × 10 m. Qualquer Habitat e Extraplanar ficam a critério do Mestre.
  - Surpresa: 1d6 para cada lado, surpreso com 1-2, ou 1-3 se o outro lado estava escondido (LB1 p.80).
  - Reação: 2d6 na Tabela 6.15 (LB2 p.84). O Carisma do porta-voz não entra no total; o texto lembra de somá-lo.
- **Ermos** (374dbab): cada Hex adentrado na viagem faz o teste da Tabela 3.1, com a periculosidade vinda da Tabela 4.2. O oceano não tem dado na 3.1 e fica sem teste.

### Verificação
- `flutter analyze`: nenhum aviso.
- `flutter test`: 1128 testes passando, sem `print` na saída.
- `flutter build web --release`: compila.

## Segunda revisão de 17/12/2026
- **Surpresa** (927ab85): com 3 no 1d6 o cartão dizia "Ninguém é surpreendido". Agora diz que o lado é surpreendido se o outro estava escondido, camuflado ou no escuro (LB1 p.80), e o Mestre decide.
- Conferidos de novo e certos: distâncias da LB2 p.84, faixas da Tabela 6.15 e o teste de encontro da Tabela 3.1 na viagem dos Ermos.
- **Fica com o Mestre**: a caixa "Tochas acesas ou barulho" do relógio não marca sozinha com a tocha acesa, porque o livro diz que a luz *pode* aumentar a chance (LB1 p.72).

### Verificação
- `flutter analyze`: nenhum aviso.
- `flutter test`: 1139 testes passando, sem `print` na saída.
- `flutter build web --release`: compila.
