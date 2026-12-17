# Auditoria: módulo Solo Dragon contra o LB2 (Apêndice V)

Fonte: `OD2 Livro II – Regras Expandidas.pdf`. O capítulo vai da página 159 à 169 do PDF, que são as páginas impressas 157 a 167 (impressa = PDF − 2).
Código auditado:
- `lib/services/solo_dragon/solo_dragon_service.dart` (citado como **svc**)
- `lib/presentation/features/solo_dragon/solo_dragon_page.dart` (citado como **page**)
- `test/solo_dragon/*.dart`

Método:
- Texto extraído página a página com `pdftotext -layout`.
- Tabelas A5.4, A5.5, A5.6 e A5.7 conferidas também pela imagem da página.
- As cores das células da A5.5 foram medidas pixel a pixel, por amostragem do fundo de cada célula.
- A lógica do quadro de rumores e o tesouro foram exercitados num script Dart externo, usando o `package_config` do projeto. Nenhum arquivo do repositório foi alterado.

## 1. Divergências

### 1.1 Rumores: cada linha deve vir de 3 rolagens independentes, uma por coluna (REGRA ERRADA)
- **svc:104-118** (`rollRumor`): o app faz **uma** rolagem d6d6 e copia a linha inteira da A5.2 (criador, propósito e alvo da mesma linha).
- **Livro, PDF 161 / p.159:** "um jogador lança na tabela e obtém os resultados 46, 12 e 64. Com isso, ele anota … um Antigo Vilão para Esconder um Opositor. O jogador deve repetir essa jogada de dados mais duas vezes e anotar os três rumores".
- O quadro de exemplo (PDF 163 / p.161) confirma a regra: a linha 2 é "cultista (61) / liberar (46) / armadura (45)", três números diferentes.
- **Correção:** cada rumor = 3 rolagens d6d6. A coluna A vem da 1ª, a B da 2ª e a C da 3ª. São 9 rolagens no total.
- Obs.: o próprio livro erra no exemplo. O resultado 64 na coluna C dá "confraria", e "opositor" é o 63.

### 1.2 A5.4, "Saindo de um corredor…", resultado 4 (REGRA ERRADA / erro de dado)
- **svc:815:** o app tem `4: 'Grande câmara com pilastras e estátuas'`.
- **Livro, PDF 164 / p.162** (confirmado pela imagem): na linha 4, a coluna "SAINDO DE UM CORREDOR…" diz **"Escada que sobe"**.

### 1.3 A5.5, coluna Armadilhas: falta a célula cinza 32 (REGRA ERRADA)
- **svc:1372:** `_grayTraps = {11,14,16,22,25,34,41,52,54,62,64}`.
- **Livro, PDF 165 / p.163:** a célula 32 "A sala começa a ser inundada de areia" é **cinza** (medido: RGB 212,211,212; o branco fica em torno de 248).
- Conjunto correto: `{11,14,16,22,25,32,34,41,52,54,62,64}`.

### 1.4 A5.5, células azuis na coluna Conteúdo não implementadas (REGRA ERRADA + FALTANTE)
- **svc:1371-1373 e svc:235:** só cinza e amarelo do Conteúdo disparam a rolagem de Armadilha. Não existe conjunto azul.
- **Livro, PDF 167 / p.165:**
  - "Se o resultado estiver numa célula com fundo colorido (cinza, amarelo ou azul), jogue novamente para a coluna seguinte".
  - "Portas secretas: se a célula tiver um fundo azul, pode haver uma porta secreta neste cômodo. Faça um teste para ver se seu personagem a identifica."
- Células azuis (medidas: RGB ~206,218,229): **21, 25, 33, 44, 55, 63** (PDF 165-166 / p.163-164).
- **Correção:**
  - criar `_blueContent = {21,25,33,44,55,63}`;
  - incluir esse conjunto na condição que leva à Armadilha;
  - marcar a sala com "possível porta secreta" e oferecer o teste de procurar portas secretas.
  - O LB1 define a chance de achar portas secretas; não conferi o valor aqui.

### 1.5 Armadilha "Encontro! Jogue na coluna ao lado!" não rola o encontro (REGRA ERRADA)
- **svc:249 (e a cópia em svc:1445):** o encontro só é rolado quando a armadilha é cinza.
- As células 21, 26, 35, 43, 53, 56 e 65 da coluna Armadilhas são **brancas**, mas o texto manda rolar na coluna Encontros (PDF 165-166 / p.163-164). Hoje o app mostra a frase e para.
- **Correção:** se a armadilha sorteada for "Encontro!…", rolar d6d6 na coluna Encontros, como acontece com as células cinza.

### 1.6 A5.6 Tesouros: fórmula resolvida errado e procedimento incompleto (REGRA ERRADA)
- **svc:319-331** (`_resolveFormula`) concatena o número da chance com os dados. Saída real do app para 2d6 = 4:
  `PO: 31d6 PO, PP: 22d6 PP, Gemas: 1 em 1d6, Arte: 1 em 1d6, Mágicos: 21 poção`.
  - "3 em 1d6 para 1d6 PO" é uma **chance** de 3 em 6 de achar **1d6 PO**. Não é "31d6" e não é "3d6" (o comentário na linha 322 também está errado).
  - A chance nunca é rolada, e as quantidades nunca são roladas.
- **svc:1100-1178 / 455-469:** a coluna **"TIPOS DE TESOURO"** (Itens Mágicos, Objetos de Arte, Gemas, PO+PP, PO) não existe no modelo.
- **Livro, PDF 167 / p.165:** "Jogue na tabela A5-6 para determinar se há um tesouro. Caso haja, determine o tipo de tesouro encontrado lançando na primeira coluna e depois na correspondente." No exemplo: "ele joga na tabela A5.6 para descobrir se consegue localizar e quais tesouros consegue. Infelizmente, ele não encontra nada."
- **Correção mínima:** para cada coluna com "X em 1d6", rolar 1d6. Se sair ≤ X, rolar a quantidade (1d6 PO, 3d6 PP, …). Gerar gemas, objetos de arte e itens mágicos pelas tabelas de tesouro do LB1, ou pelo menos indicar "1 gema", "1 objeto de arte", "1 item mágico" ou "1 poção". Mostrar também o tipo da 1ª coluna. A leitura exata do procedimento está nos itens INCERTOS.
- Os valores numéricos da tabela no código conferem com o livro nas linhas 2 a 12 (ver seção 3).

### 1.7 Oráculo, resultado 6 (ERRO DE DIGITAÇÃO)
- **svc:69:** `'Sim, e'`.
- **Livro, PDF 160 / p.158:** "Sim, e..." (na tabela A5.1 e no texto "Sim, e…:").
- O teste `test/solo_dragon/solo_dragon_oracle_test.dart:13` fixou o valor errado e precisa ser corrigido junto.

### 1.8 "Investigar entrada" é regra inventada (REGRA ERRADA)
- **page:1406-1464** (`_investigateEntrance`) e o botão em **page:~691** fazem um Teste de Investigação de 1-2 em 1d6 na entrada.
- No livro, a entrada só elimina rumor pela A5.3, com resultado 2 ou 12 (PDF 163 / p.161: "Se o resultado da tabela for 2 ou 12, um rumor é eliminado…"). Isso o app já faz em svc:162-170.
- O Teste de Investigação vale **só** para cômodos do tipo Câmara (PDF 168 / p.166). Recomendo remover o botão.

### 1.9 A investigação não aceita a "Grande câmara com pilastras e estátuas" (REGRA ERRADA)
- **page:1482:** `room.type.contains('Câmara')`. "Grande **c**âmara…" tem c minúsculo, então o app recusa a investigação.
- **Livro, PDF 168 / p.166:** "Ao adentrar em um cômodo do tipo Câmara, **não importando qual tipo seja**, você precisa fazer um Teste de Investigação."
- **Correção:** usar `toLowerCase().contains('câmara')`, ou melhor, um enum de tipo de cômodo.
- O mesmo problema aparece em page:1556 (contexto do próximo cômodo). Ali o resultado sai certo só por sorte: o fallback é `leavingChamber`.

### 1.10 A pista registrada pode não ser o trecho eliminado (BUG)
- **page:1430-1447 e page:1517-1533:** o texto da pista vem da célula sorteada (`getRumorAt(rowIdx)` + coluna). Quando a célula já estava eliminada ou era uma descoberta, `eliminate()` migra para outra célula, e a pista mostra o trecho errado.
- **Correção:** `eliminate` deve retornar a célula efetivamente eliminada (ou null).

### 1.11 O botão "Rolar Encontro" sorteia um encontro novo (BUG menor)
- **page:563 → `_rollEncounterAndShowTable` (page:1211):** na sala que já tem `room.encounter` rolado, o botão rola outro d6d6. Fica um segundo encontro, diferente do primeiro.

### 1.12 Itens menores
- **svc:622**, A5.3 resultado 7: app "Escolha livremente", livro "Escolha Livremente" (PDF 163 / p.161). Diferença só de maiúscula. Erro de digitação.
- **page:1452:** "Rumo eliminado" deveria ser "Rumor eliminado". Erro de digitação.
- **svc:1375-1487:** o `extension SoloDragonServiceRooms.generateRoom` é cópia exata de `SoloDragonService.generateRoom` (svc:181-290) e nunca é chamado, porque o método da instância tem precedência. É código morto e deixa a correção dos itens 1.3-1.5 sujeita a ser feita no lugar errado. Remover.
- **svc:436-450 / 841-1097:** o campo `RoomEvents.hasTreasure` não é usado e não bate com as células amarelas. Por exemplo, 11 está como `true`, mas o conteúdo 11 é branco. Remover.
- **svc:495-500:** `eliminateRow` passa pela migração. No início da aventura funciona, porque nada está eliminado. Se um dia for chamado com células já eliminadas, vai migrar em vez de eliminar a linha.

## 2. Teste que falha: veredito

`solo dragon rumors elimination follows migration rules A1>A2>A3>B1>…` falha em `solo_dragon_rumors_test.dart:59`, em `expect(board.isEliminated(ColumnId.a, 2), true)`.

O que acontece (confirmado no script; a semente 99 gera typeRoll 6, então nenhuma linha é eliminada no início):

```
A1 -> x.. ... ...
A2 -> xx. ... ...
A3 -> xx. x.. ...   (A3 é a última da coluna A = descoberta; o código migra para B1)
```

**O código está certo e o teste está errado.** Livro, PDF 169 / p.167, "Fazendo uma Descoberta":
- "Sempre que você tiver um único trecho disponível em uma coluna, aquele trecho se torna uma descoberta. Ou seja, fica em definitivo entre os rumores, **não podendo mais ser eliminado**";
- "Sempre que você tiver uma descoberta, trate este resultado como um resultado eliminado em um teste de investigação. Se ele for sorteado novamente, **migre para o próximo trecho disponível**."

Uma coluna nunca pode ficar vazia. Depois de A1 e A2, sortear A3 deve migrar para B1.

**Correção do teste:**
- Montar o quadro com `RumorBoard.fromRumors([...])` em vez de `generateDungeonSetupWithRumors()`. Com a semente atual o teste só funciona porque o 2d6 não deu 2 nem 12.
- Esperar:
  - após A1 e A2: `isEliminated(a,2) == false` e `hasDiscoveryA == true`;
  - `eliminate(a,2)` → `isEliminated(b,0) == true` e `isEliminated(a,2) == false`;
  - `eliminate(a,0)` de novo → migra para B2 (A1 e A2 eliminadas, A3 descoberta, B1 eliminada), então `isEliminated(b,1) == true`.
- Vale acrescentar o exemplo do livro (PDF 168 / p.166): com C2 já eliminada, sortear C2 elimina C3. Também o fim da ordem: depois de C3, a migração volta para A1. O script confirmou os dois casos no código atual.

## 3. Conferido e correto

- **A5.1 Oráculo** (PDF 160 / p.158): 1d6, com 1 Não e… / 2 Não / 3 Não, mas… / 4 Sim, mas… / 5 Sim / 6 Sim, e…. O livro **não tem modificadores**, e o app também não usa. Só o texto do 6 está errado (1.7).
- **A5.2 Rumores** (PDF 162 / p.160): as 36 linhas, nas três colunas, conferem palavra por palavra. A falha está só no procedimento (1.1).
- **A5.3 Tipos e Entrada** (PDF 163 / p.161): os resultados 2-12 (tipo e entrada) estão corretos. Com 2 ou 12, o app rola 1d6 e elimina a linha certa: 1-2 → linha 1, 3-4 → linha 2, 5-6 → linha 3.
- **A5.4 Cômodos** (PDF 164 / p.162): as colunas Entrando, Saindo de Câmara e Saindo de Escada estão 100% corretas. Na de Corredor, só o resultado 4 está errado.
- **A5.5 Eventos** (PDF 165-166 / p.163-164):
  - os 36 textos de Portas, Conteúdo, Armadilhas e Encontros conferem, inclusive o erro do próprio livro "A sala começa e se encher de água" no 36;
  - cinza em Portas: {11,12,14,15,21,22,24,25,31,32,34,35,41,42,44,45,51,52,54,55,61,62,64,65}, correto;
  - cinza em Conteúdo: {13,31,36,51,56}, correto;
  - amarelo em Conteúdo: {12,15,23,26,35,42,46,53,61,65}, correto;
  - a coluna Encontros é toda branca;
  - o encadeamento Portas → Conteúdo → Armadilhas → Encontros segue o exemplo do livro, exceto nos itens 1.3, 1.4 e 1.5.
- **A5.6 Tesouros** (PDF 167 / p.165): os valores de PO, PP, Gemas, Arte e Mágicos nas linhas 2 a 12 batem com o livro. Os erros estão na resolução e na falta da coluna de tipo (1.6).
- **A5.7 Câmara Final** (PDF 168 / p.166):
  - Subtabela A em 1d6: 1-2 → B, 3-4 → C, 5-6 → D;
  - as Subtabelas B, C e D conferem célula por célula;
  - o exemplo do livro (A = 4, C = 3, "o construtor foi amaldiçoado") é reproduzido pelo app.
  - O cabeçalho da tabela diz "2d6", mas as linhas são 1-6 e o texto diz "lançamos 1d6 na Subtabela A". O app está certo em usar 1d6.
- **Investigação** (PDF 168 / p.166):
  - chance de 1-2 em 1d6;
  - coluna e linha por 1d6, com 1-2/3-4/5-6 → A/B/C e 1/2/3, igual ao quadro A [1-2], B [3-4], C [5-6];
  - migração A1>A2>A3>B1>…>C3>A1 com pulo de células eliminadas e de descobertas: o código bate com a regra e com os dois exemplos.
- **Descoberta e Desvendando** (PDF 169 / p.167): `hasDiscoveryX` vale quando resta um único trecho na coluna. `isFinalMysteryRevealed` exige as três colunas, e o botão da Câmara Final só aparece nesse caso. Está correto.
- **Encontro aleatório no painel opcional:** 1 em 1d6 a cada 2 turnos bate com o LB1 (Sequência de Exploração, LB1 p.71 impressa).

## 4. Faltando (procedimentos do capítulo que o app não implementa)

1. Porta secreta nas células azuis, com o teste para identificá-la (PDF 167 / p.165). Ver 1.4.
2. Seguir para Encontros nas armadilhas "Encontro! Jogue na coluna ao lado!" (PDF 165-166). Ver 1.5.
3. A5.6 completa: coluna de tipo, rolagens de chance e quantidades, e o encaminhamento para as tabelas de gemas, arte e itens mágicos (PDF 167 / p.165).
4. Teste de Investigação automático ao entrar em Câmara. O livro diz "você precisa fazer"; o app depende de clique manual. Tolerável como UX, mas pode virar automático.
5. Composição do grupo: Grupo Completo (4 classes) ou Grupo de Ajudantes (1 aventureiro + até 4 ajudantes). Lembrete de que ajudantes dividem XP (PDF 159-160 / p.157-158).
6. Combate com ajudantes: postura ofensiva (+1 para o aventureiro; o texto não diz em quê, presumivelmente no ataque) ou defensiva (+1 na CA). Ferimentos descontados primeiro dos ajudantes ofensivos, depois dos defensivos, por último do aventureiro (PDF 160 / p.158). Daria um rastreador simples.
7. "Folha de Exploração Solo" (PDF 160 / p.158 e o quadro em p.161): um registro ou exportação da aventura (rumores, cômodos, mapa). Encaixa no pedido de "Salvar e exportar".
8. Começo da aventura definido pelo oráculo (como achar a entrada, PDF 163 / p.161). É só narrativo e o oráculo genérico já cobre.

## 5. INCERTOS

- **Leitura exata do procedimento da A5.6.** "determine o tipo de tesouro encontrado lançando na primeira coluna e depois na correspondente" admite duas leituras:
  - (a) rolar 2d6 e aplicar as chances de todas as colunas daquela linha;
  - (b) rolar 2d6 para o tipo e usar só a(s) coluna(s) daquele tipo.
  Também não está claro se "determinar se há um tesouro" é uma rolagem separada. O bug "31d6" (1.6) vale em qualquer leitura.
- **Painel "Opcional — Suplemento Solo Dragon Dungeon"** (page:~170-260; svc:75-97 e 1489-1544): Eventos de Viagem e de Cidade em d6, Encontro 1d20 "Tabela 6" com líder em 19-20, Mercenário com custo ×10, e luz/barulho elevando o encontro para 1-2 em 1d6. **Nada disso está no LB2 nem nos outros três livros fornecidos.** A fonte parece ser outro suplemento, que não consegui verificar. Só o 1 em 1d6 a cada 2 turnos confere com o LB1.
- **`getTrapDetail`** (svc:698-782): os textos vêm do LB1 ("Coluna 11-12: Armadilhas", ~p.148 impressa) e os valores batem com o LB1. Mas a busca por palavra-chave liga armadilhas do Solo Dragon a descrições erradas:
  - "Dardo sai de fissura na parede" (14, 52) vira "Dardos Envenenados", e o livro não fala de veneno nesses dois;
  - "A porta de entrada abre um alçapão com pedras" (45) vira "Desmoronamento".
  O Solo Dragon não traz mecânica para as armadilhas, então qual detalhe usar é decisão de design, não regra.
- **Exemplo de rumores do livro** (p.159): 64 na coluna C dá "confraria", mas o exemplo escreve "Opositor". É erro do livro; não afeta o app.
- **Achar a porta secreta** (item 4.1): o capítulo diz só "Faça um teste". A chance exata fica no LB1 e não foi verificada nesta auditoria.

## 6. Correções aplicadas (branch repaginada, sem commit)

### Arquivos
- `lib/services/solo_dragon/solo_dragon_service.dart`: reescrito. Exporta os três arquivos abaixo, então quem já importa só ele continua funcionando.
- `lib/services/solo_dragon/solo_dragon_models.dart` (novo): todos os modelos.
- `lib/services/solo_dragon/solo_dragon_tables.dart` (novo): `SoloDragonTables`, com as tabelas A5.1 a A5.7 como constantes públicas.
- `lib/services/solo_dragon/solo_dragon_party.dart` (novo): composição do grupo, posturas e ferimentos dos ajudantes.
- `lib/presentation/features/solo_dragon/solo_dragon_page.dart`: só edições mínimas, sem mudança de estilo.
  - Removido o "Investigar Entrada" (`_entranceInvestigated`, `_investigateEntrance`, o botão e o selo). Quando a A5.3 elimina uma linha, isso agora vira uma entrada no quadro de pistas.
  - `_investigateRoom` passou a chamar `investigateRoom` do serviço.
  - A checagem de Câmara usa `room.isChamber`.
  - O contexto do próximo cômodo vem de `SoloDragonService.nextRoomContext`.
  - `_rollEncounterAndShowTable` virou `_showRoomEncounter(room)`, que mostra o encontro já sorteado para a sala.

### Regras corrigidas (com teste citando a página)
| Item | Correção | Teste |
|---|---|---|
| 1.1 | `rollRumor` faz 3 rolagens d6+d6, uma por coluna. `RumorEntry` ganhou `rollA/rollB/rollC` | rumors: "46, 12 e 64" (p.159); 18 dados por quadro |
| 1.2 | A5.4, saindo de corredor, 4 = "Escada que sobe" | room_generation (p.162) |
| 1.3 | `grayTraps` passou a incluir o 32 | room_generation (p.163); tables |
| 1.4 | Criado `blueContent = {21,25,33,44,55,63}`. Conteúdo azul segue para a Armadilha e liga `secretDoorPossible`. Adicionados `searchSecretDoor` / `searchSecretDoorInRoom` (1 em 1d6, LB1 p.73) | room_generation, secret doors |
| 1.5 | Armadilha "Encontro! Jogue na coluna ao lado!" rola na coluna Encontros (`encounterFromTrapText`) | room_generation; tables (21,26,35,43,53,56,65) |
| 1.6 | A5.6: rola cada "X em 1d6", rola a quantidade de PO/PP e inclui a coluna "Tipos de Tesouro". Resumo legível, por exemplo "PO: 5, PP: 18, Objetos de arte" ou "Nada encontrado" | treasure (linhas 2, 4 e 7, mais uma checagem que proíbe fórmula crua); exemplo do livro p.165 |
| 1.7 | Oráculo 6 = "Sim, e..." (teste corrigido) | oracle |
| 1.8 | Regra inventada "Investigar entrada" removida | n/a |
| 1.9 | `isChamber` sem diferenciar maiúscula: "Grande câmara…" agora é investigada | investigation |
| 1.10 | `RumorBoard.eliminate` retorna a `RumorCell` efetivamente eliminada. A pista é o trecho real, com `migrated` indicando migração | investigation, com o exemplo do livro C2→C3 (p.166) |
| 1.11 | O botão de encontro mostra o encontro da própria sala | n/a (UI) |
| 1.12 | Removidos o `generateRoom` duplicado e `hasTreasure`. "Escolha Livremente". `eliminateRow` não migra mais | tables |
| Teste que falhava | Reescrito com `RumorBoard.fromRumors`. A3 vira descoberta e migra para B1. Adicionados C2→C3, C3→A1, descoberta sorteada de novo e mistério desvendado | rumors |
| A5.7 | Teste do exemplo do livro: A=4, C=3, "amaldiçoado" (p.167) | final_chamber |
| Ajudantes | `SoloParty.bonusFor`: +1 por ajudante ofensivo, +1 CA por ajudante defensivo. `distributeWounds`: dano vai primeiro aos ofensivos, depois aos defensivos, depois ao aventureiro. `maxHelpers` = 4. `SoloPartyComposition` com textos (p.157-158) | tables_test, grupo "party" |
| `getTrapDetail` | "Dardo sai de fissura" deixou de receber a descrição de veneno. "pedra" deixou de mapear para Desmoronamento | tables |

### Também
- `SoloDragonService.scripted([...])` roda o serviço com dados pré-definidos, para testes determinísticos.
- O painel opcional (viagem, cidade, 1d20, mercenário) ficou como estava, com o comentário de que a fonte não foi verificada.
- A Folha de Exploração não foi feita, como combinado.

### Status
- `flutter analyze` (serviço, página e testes): nenhum aviso novo. Continuam as 11 infos que já existiam na página: 10 de `withOpacity` e 1 de `unnecessary_underscores`.
- `flutter test test/solo_dragon/solo_dragon_*_test.dart`: **48/48 passam**.
- `test/solo_dragon/exploration_refactor_structure_test.dart` (não é do Solo Dragon; testa o `ExplorationService`) não compila no momento. O erro é `NaturalDangerType.bog` sem caso no switch de `lib/services/exploration_service.dart:5212`, que está sendo editado por outro agente. O erro do compilador também derruba o carregamento de outro arquivo no mesmo lote, quando a pasta roda inteira.

## 7. Livro III (Monstros & Inimigos)

- Cada encontro das tabelas A5.x mostra a página do LB3, na tela como nota da linha Encontro e no documento como linha "Ficha". O Minotauro está na p. 133, e os 22 nomes da coluna estão no índice.

## Revisão de 17/12/2026 (branch `correcoes-review`)

O Solo Dragon segue sem ser cópia fiel do Apêndice V. Continuam como escolha de design, e não como erro:
- a investigação automática ao entrar numa câmara;
- o caminho linear de cômodo em cômodo;
- os ajudantes;
- a leitura "b" da A5.6.

Nesta rodada só entraram correções de coerência e recursos da mesa:
- **Quadro de rumores sem trecho repetido** (6e4b119): um trecho que se repete na coluna é rolado de novo, para o quadro não ter duas linhas iguais.
- **Ficha do monstro errante** (6e4b119): o turno com errante traz a página do LB3, como o encontro do cômodo.
- **Confirmação antes de outra masmorra** (6e4b119): com cômodos explorados e a aventura em andamento, o botão da capa pergunta antes de descartar.
- **Aventura guardada no navegador** (337f29c): quadro, cômodos, diário, Câmara Final, grupo e relógio voltam depois de recarregar a página. O JSON tem versão.
- **Relógio de turnos** (27f8c2c, LB1 p.72-73):
  - errante a cada 2 turnos, com 1 em 1d6, ou 1-2 com luz ou barulho;
  - tocha de 6 turnos e lanterna de 24;
  - 1 turno de descanso a cada 5, com aviso de exaustão.

### Verificação
- `flutter analyze`: nenhum aviso.
- `flutter test`: 1128 testes passando, sem `print` na saída.
- `flutter build web --release`: compila.

## Segunda revisão de 17/12/2026
- **Sessão antiga** (56551ae): uma aventura gravada antes do relógio volta com os turnos que ela contava.
- O monstro errante do relógio continua saindo da coluna Encontros; a cadência e as chances são as do LB1 p.72. Divergência de propósito.

### Verificação
- `flutter analyze`: nenhum aviso.
- `flutter test`: 1139 testes passando, sem `print` na saída.
- `flutter build web --release`: compila.
