# Plano de melhorias

Saiu da revisão de dezembro de 2026 (código, telas, entrega web e o que falta dos livros). Os commits vão direto na `main`, e cada push publica o site; antes de publicar uma fase, um review do que mudou. Marque `[x]` ao terminar.

## Regras para todas as fases

- Teste antes da correção: primeiro um teste que reproduz o bug, depois o conserto. Tabela nova ganha teste que cita a página do livro.
- Nada de texto literal dos livros: só nomes, números e páginas. Página impressa = PDF − 2 no LB2 e no LB3.
- Solo Dragon diverge do LB2 de propósito: não "corrigir para o livro" sem perguntar.
- Mudança no mapa ou na exportação: conferir no Foundry v14 (compatível v12 a v14, sem passo no servidor) e no .dd2vtt.
- `flutter analyze` e `flutter test` limpos em todo commit.

## Fase 0: rede de segurança (P)

Prepara o terreno para as refatorações não mudarem nada sem querer.

- [x] CI: fixar `flutter-version: '3.38.9'` nos dois workflows e adicionar `workflow_dispatch` ao da main (só publica a partir da main).
- [x] Teste de "foto" do mapa: uma semente fixa gera sempre o mesmo `MapaMasmorra` (salas, portas, corredores). Mudança no gerador passa a ser deliberada, porque os Salvos refazem o mapa pela semente.
- [x] Teste de cobertura da A1.1: cada coluna do `MagicItemResolver` cobre 1 a 100 sem buraco nem sobreposição.
- [x] Testes de "foto" de todos os geradores (Masmorras, Encontros, Ermos, Cidades e Solo), pelo Markdown exportado, em `test/fotos` (pré-requisito das Fases 3 e 4).
- [x] Tirar `archive` do `pubspec.yaml`. O `image` fica, sem import, só para travar a versão abaixo de 4.11, que quebra com o `archive` que o `pdf` exige.
- [x] Reescrever `test/README.md` com a estrutura atual.

## Fase 1: dados do usuário (M)

Bugs que perdem ou duplicam o que o Mestre guardou. Prioridade máxima.

- [x] `salvos_service.dart` `importar`: normalizar o registro guardado (`fromJson` → `toJson`) antes de comparar. Hoje restaurar o próprio backup duplica itens antigos com "(do arquivo)".
- [x] `exportarTudo`: levar também os itens de uma versão mais nova do app (chave `brutos`), que a importação devolve como vieram, sem sobrescrever nada (no mesmo id ou numa cópia ao lado, com o id da cópia dentro), e avisar na tela de Salvos quantos não abrem. Registro só estragado não vai junto nem entra no aviso.
- [x] `ItemSalvo.fromJson`: `secao` desconhecida ou `v` maior que o atual lança `FormatException`; o registro fica guardado como está, em vez de virar masmorra ou ser reescrito como v1.
- [x] `salvar`: id sem colisão no mesmo milissegundo (contador).
- [x] `SessaoService`: versão de formato por chave, e o dado que não abre fica guardado em `"$chave.anterior"` em vez de ser sobrescrito.
- [x] `dungeon_page.dart:74`: sessão que não monta fica em `masmorra.anterior` antes de a masmorra nova gravar por cima. O mesmo nos Ermos e no Solo.
- [ ] ~~`gravar` com espera de 300 ms por chave~~. Fica de fora: gravar uma masmorra de 100 salas custa cerca de 0,4 ms e os campos de texto não gravam a cada tecla; a espera só traria o risco de perder a última mudança ao recarregar.
- [x] `main.dart:14`: abrir as caixas de Salvos e de Sessão em `try` separados.

## Fase 2: estado das telas (M)

**2a: layout e foco**
- [x] `main_page.dart:65`: estrutura fixa (ou `KeyedSubtree` com `GlobalKey`) para a troca em 1000 px não recriar as seções.
- [x] Mesmo conserto nas trocas em 900 px: `dungeon_page.dart:452`, `solo_dragon_page.dart:158`, `covil_page.dart:236`, `encounters_page.dart:186`, `ermos_page.dart:382`.
- [x] `pagina.dart:41`: sempre o mesmo `Column`, com o rodapé opcional.
- [x] `relogio.dart:390`: `FocusNode` por seção e `requestFocus()` ao trocar de seção (atalhos T, D e Ctrl+Z).
- [x] Teste de widget: girar de 1200 para 900 px mantém o `State` e o texto em edição.

**2b: rotas, mapa e diálogos**
- [x] `painel_mapa.dart:89`: guardar mapa, título e texto das salas antes do `await`; desativar "Outro traçado" enquanto baixa; indicador de progresso. ~~Desativar "Nova masmorra"~~: com tudo lido antes do `await`, gerar outra masmorra no meio não muda o arquivo, e o botão principal não fica preso.
- [x] `painel_mapa.dart:136`: `try/catch` no `Clipboard.setData` com aviso.
- [x] `salvos_page.dart:62`: descartar o controlador só depois de o diálogo fechar.
- [x] Rotas com endereço para as telas de cima (`/salvos/<id>`, `/ermos/covil`) nas `pages` do `Navigator`, para o voltar funcionar sem histórico (PWA, link direto).
- [x] Covil dos Ermos grava sessão como a Masmorra (relógio, sala atual, traçado).
- [x] ~~`mapa_masmorra.dart:403`: o corredor de recurso passa por `corredorLivre`~~: não é defeito. O recurso nunca disparou em 1.620 mapas (100 a 200 salas, salas fixas grandes), e forçado ele também não encosta em sala alheia: sai da sala mais a leste, e nenhum corredor passa da parede leste dela. Ficou só o teste: 100 salas, 60 sementes por porte, nenhum chão de sala encosta em corredor fora das portas.

## Fase 3: dados e fórmulas num lugar só (M)

Vem antes do conteúdo novo, que vai usar tudo isto.

- [x] `Formula.parse()` em `utils`, com uma tabela de testes, substituindo os sete leitores (e o oitavo, `RoladorUrbano.rolarNotacao`): `DiceRoll.fromNotation`, `EncounterGenerationService.rollExpression`, `RoladorUrbano._totalQuantidade`, `_calculateDiceFormulas`, `TreasureResolver._dicePattern`, `RoomSizeCalculator._parseSizeFormula`, `SoloDragonService.rollDice/resolveDiceInText`.
- [x] `EncounterGenerationService._roll` passa por `rollDice` (hoje o dado fixo não controla as A13 dentro da Masmorra).
- [x] Solo Dragon recebe um `DiceRoller` em vez do próprio `Random`; `withSeed` deixa de usar duas sequências iguais.
- [x] `GemResolver.sortear(roller)` usado também pelo Solo (hoje repete a lógica).
- [x] Apagar `rollStatic`, `rollFormula`, `rollMultiple`, os métodos sem uso do `TableManager`, `getRoomTableInfo` e `getDungeonTableInfo` (e o `getTableInfo` das tabelas, que só eles usavam).

A foto do Solo Dragon mudou só nas sementes com gema, obra de arte ou item mágico: com o dado do LB1 à parte, o código novo refaz a foto antiga inteira.

## Fase 4: Ermos em pedaços (uma seção do guia por vez, M cada)

`exploration_service.dart` tem 4955 linhas. Fatia por fatia, com os testes de "foto" da Fase 0 garantindo saída idêntica.

- [x] Uma classe por seção do Guia Ermos, cada uma recebendo `DiceRoller`: Ancestral (4.4–4.12), Covis (4.13–4.24), Rios/Estradas/Ilhas, Castelos e Fortes (4.30–4.32), Templos e Santuários, Perigos naturais, Civilização, Guardiões. `ExplorationService` fica como fachada até a tela migrar. *Feito: `GeradorDe…` em `lib/services/exploration/`, um commit por seção; ajudantes comuns em `comum.dart`; a fachada tem as seções como campos públicos e repassa as chamadas.*
- [x] Tabelas viram listas `const` indexadas pela rolagem; rolagem fora da faixa dá erro (hoje 119 `default:` devolvem a linha 1 em silêncio). *Feito: 53 tabelas viraram listas (`linhaDaTabela`); as que rolam dados dentro da linha continuam `switch`, com a linha que o `default` cobria escrita por extenso e `RangeError` fora da faixa. `linhaDoD6` também deixou de fazer `clamp`. Os dois `default` que sobraram são "os outros povos não têm" da 4.24.*
- [x] Juntar `ancestral_basic.dart` e `ancestral_detailed.dart`; apagar os `generateDetailed*` só usados em teste, `generateAncestralDiscovery` e `continueRiverOrRoad`. *Feito: ficou um `generateAncestralDiscovery`, o que a tela usava (com o detalhe do tipo).*
- [x] `_relicText` e `:3045` param de cortar a descrição com `substring`; `GuardianType` pelo índice e não pelo texto. *Feito: `Relic.item`; a coluna Guardião da 4.14 e a A1.1 leem `GuardianType.values` pela rolagem.*
- [x] Renomear as classes `Object`, `Dungeon` e `Trap` de `models/exploration.dart`. *Feito: `ObjetoAncestral` e `MasmorraDoCovil`; `Trap`, `Giant`, `Undead`, `OtherGuardian` e `Dragon` não eram usadas e saíram.*
- [x] Juntar os testes que se sobrepõem (ninho/acampamento/tribo em 3 arquivos, caverna em 4, toca em 2). *Feito: `test/services/exploration/covis_caverna_test.dart`, `covis_toca_test.dart` e `covis_ninho_acampamento_tribo_test.dart`, com tabelas por linha e 30 sementes para as faixas dos dados.*
- [x] Renomear `DungeonGeneratorRefactored`. *Feito: `GeradorDeMasmorras`, em `gerador_de_masmorras.dart`.*

## Fase 5: conteúdo de alto valor (4 partes)

**5a: tesouro e XP do monstro (M)**
- [x] Tipos de tesouro A a V (LB1 Tabela 9.5, p.154–155; repetida no LB3 p.228–229), em `TiposDeTesouro`, com o Tesouro Rápido.
- [x] XP por DV e habilidades especiais (LB1 Tabela 9.4, p.150), inclusive acima de 10 DV e personagens do Mestre.
- [x] Índice `monstros_lb3.dart` ganha o XP e o tesouro de cada criatura e o XP de cada membro dos grupos. A ficha do LB3 já traz o XP pronto, então DV e habilidades não foram precisos. Extraído por script do texto do PDF; variações, animais e insetos conferidos nas páginas.
- [x] Encontros mostram XP, tesouro carregado (rolado) e tesouro do covil; Masmorra, Ermos e Solo ganham a linha XP ao lado da Ficha (os tesouros deles já vêm das tabelas próprias).

**5b: um dia nos Ermos (M)**
- [x] Clima do dia (Ermos Tabelas 1.1–1.3, p.12–14): 2d6 por clima, estação e tempo de ontem, com temperatura e a variação opcional de 2d10. O tempo de ontem fica na sessão. Neve, nevasca e tempestade elétrica rolam junto. O dia depois da tempestade usa a coluna Tempestuoso com a temperatura da coluna Chuvoso, e só neva com 0° ou menos.
- [x] Clima ligado ao redutor de navegação (hoje interruptor manual) e às notas de combate no clima (p.41). O interruptor ficou só para o nevoeiro.
- [x] Roupas, temperatura e hipo/hipertermia (Tabela 1.4, p.16–17).
- [x] Forragear, caçar, pescar e procurar água (Tabelas 2.7–2.10, p.33–36) gastando ponto de jornada; privação (p.37). O resultado da caça segue a regra (o dado do teste, +1 em grupo), e não o exemplo do livro, que contradiz a Tabela 2.9.
- [x] "Acampar" rola a ocorrência da noite pelo tipo de acampamento (Tabela 2.5, p.27).
- [x] Vegetação e solo do Hex (Tabela 4.2A, p.48).

**5c: tabelas rápidas (M)**
- [x] NPC completo: nome, personalidade, aparência e histórico (LB2 Tabelas 4.1–4.3, p.38–41; LB1 p.52–54). Completa o NPC urbano e serve de NPC avulso. *Feito: seção nova "Mesa" (`/mesa`), um cartão por tabela. Raça sorteada pela A3.1 (1d8, a dos plebeus); traços pelo Livro I (rápido, padrão) ou pelo Livro II. A coluna especial do Livro I vale uma vez só, para não sair "horrível" e "lindo" juntos; o histórico rola as quatro colunas e remete aos seis modelos de frase. O habitante das Cidades ganhou raça, nome, aparência e personalidade.*
- [x] Acertos críticos (LB2 Tabela 7.3, p.98). *Com o dano da arma e o bônus: calcula máximo, duplo, triplo e aumentado (d10 sobe para d12, fora da sequência do livro), rola o 1d4 da morte e o 1d6 do sangramento. A linha 4 (perna esquerda, cicatriz no braço) fica como o livro imprime.*
- [x] Pano de fundo de viagem (LB2 Tabela 9.16, p.142).
- [x] Fuga e perseguição (LB2 Tabela 6.16, p.85). *Rodada a rodada: distração, teste de fuga, moral dos perseguidores (opcional), alcance dos mais rápidos e, no fim, quantas rodadas correram. Os modificadores de fuga somam, para a "fuga certa" no 6 ser alcançável.*
- [x] Equipamento em tesouros (LB1 Tabela 9.6, p.156), feito junto da 5a.
- [x] Funil com ajudantes (LB2 Tabelas A3.1–A3.3, p.149–150). *Um ajudante ou a ficha de quatro, e a pilhagem (três rolagens na A3.3; o livro diz A3.2 nesse trecho). Estudante em 89–90 (o livro imprime 79–90). PV e idiomas nunca abaixo de 1.*
- [x] Eventos de batalha (LB2 Tabela 7.2, p.95). *Mais a calculadora de XP da aventura (Tabela 9.4 e 1 XP por PO), no mesmo lugar.*

**5d: a cidade que funciona (L)**
- [x] Comércio: disponibilidade, preço pelo tamanho do grupo urbano, indisponibilidade e desabastecimento (Urbana Tabelas 2.2–2.4, p.23–26), ligados à cidade gerada. *O cartão Mercado adota o grupo da última localidade ("Cidade ou Metrópole" vira Cidade, o teto menor). Abundante arredonda ¾ para a moeda de cobre mais próxima. Desabastecido por mais de 7 dias cai direto ao teto de Assentamento; só um Assentamento desabastecido fica abaixo dele e arrisca motim. O que só vem por encomenda aparece numa linha por prazo.*
- [x] Impostos e taxas (p.26–29). *Calculadora da entrada (pedágio, armas, carga para vender ou guardar, docas) e uma ficha de consulta com os outros.*
- [x] Taverna completa: categoria, cardápio, hospedagem, informações e rinhas (Tabelas 2.5, 2.6, 2.8, 2.9, p.30–37), junto do quadro de avisos. *O livro só dá o número de pratos da casa de luxo (1d3+1); rústica e padrão têm um prato do dia. Corte de cabelo em branco na coluna padrão = não oferecido. A MO do lobo não vem impressa. Contra animal, saem tantos lutadores da coluna 2 quantos o animal enfrenta, e um empate de d6 com o animal é rolado de novo para sempre haver favorito.*
- [x] Lei e crime: reação da guarda, julgamento, pena e fugitivos (Tabelas 2.11–2.12, p.42–46; LB2 Tabela 6.14, p.83). *Dia bom/ruim vale só para o dia seguinte. A pena pelo Livro II usa Leve→Simples, Médio→Médio, Grave→Grave, Especial→Gravíssimo.*

## Fase 6: entrega web e uso na mesa (2 partes)

**6a: carregar rápido e funcionar sem rede (M)**
- [x] Subset latino das 7 fontes Alegreya (2,1 MB → ~30 KB cada). *Ficou em 2,2 MB → 459 KB (~65 KB cada, TTF sem hinting, com kerning, ligaduras e os acentos separados da letra; o Flutter não lê woff2). Grego e cirílico ficaram de fora (~540 KB a mais). Script em `tool/reduzir_fontes.sh`; `test/fontes_test.dart` falha se o app usar um caractere que as fontes não têm.*
- [x] `pdf` e `printing` com `deferred as`; separar `nomeArquivo` e o Markdown de `exportacao.dart`. *O PDF foi para `exportacao_pdf.dart`; `main.dart.js` caiu de 4,86 MB para 3,96 MB (1,17 MB com gzip) e a parte do PDF tem 0,9 MB. O plugin web do `printing` ainda puxa o núcleo do `pdf` para o pacote principal.*
- [x] Build com `--no-web-resources-cdn` (CanvasKit no próprio site, guardado pelo service worker); medir `--wasm`. *`tool/ajustar_service_worker.py`, rodado no CI depois do build, faz qualquer seção abrir sem rede (o service worker do Flutter só conhecia `/`) e, logo que assume a página e a cada abertura, guarda o que falta das fontes, dos shaders e das ilustrações (na primeira visita o app baixava tudo isso antes de o service worker valer), conferindo com o servidor para reaproveitar o que já desceu. A variante do CanvasKit, quem diz é a página (`web/index.html`), no primeiro quadro. Só navegações para seções (sem extensão) e respostas em HTML entram no cache, e sob `/`. O `.wasm` passou a `no-cache` (sem versão no nome, um dia de cache quebraria o site depois de atualizar o Flutter). A parte do PDF é o app que pede, 3 s depois de abrir, para vir da mesma versão do `main.dart.js` (e o service worker guarda esse pedido); se falhar, o aviso pede para salvar e recarregar. Wasm medido: `main.dart.wasm` 1,6 MB com gzip contra 1,17 MB do JS, sem separar o PDF, e o skwasm só rende com COOP/COEP; fica o JS.*
- [x] `web/robots.txt`, `sitemap.xml` com as 6 seções, `<noscript>`, `og:locale`. *Os Salvos ficam fora do sitemap e do robots; `test/web_publicacao_test.dart` confere sitemap e atalhos contra o enum das seções.*
- [x] `manifest.json`: `id`, `lang`, `scope`, `shortcuts` para as seções, `screenshots`. *Capturas larga e estreita em `web/capturas/`.*
- [x] Cabeçalhos `nosniff` e `Referrer-Policy` no `firebase.json`.

**6b: celular e acessibilidade (M)**
- [x] Navegação embaixo no celular, marca escondida abaixo de 600 px, capa recolhida depois da primeira geração. *As sete seções na barra, com ícone e nome curto ("Solo"); a barra some com o teclado aberto. Entre 600 e 1000 px a marca fica no topo e a barra embaixo. A capa recolhe só abaixo de 760 px.*
- [x] Painel do mapa: instruções num bloco recolhível, os 5 botões num menu "Baixar", salas maiores para tocar. *"Outro traçado" ficou fora do menu. O toque até 24 px fora da parede vale pela sala mais perto (menos com zoom).*
- [x] "Baixar PDF" com `Printing.sharePdf` (Safari iOS e PWA); `navigator.share` quando houver. *Botão "PDF". Na web o `sharePdf` só cria um link de download, então o app usa `navigator.share` com o arquivo em telas de toque e baixa no computador. Se o navegador recusar por falta de toque (o PDF demora), o aviso traz "Compartilhar" para tocar de novo.*
- [x] `Semantics(selected:, button:)` na navegação; alvo de toque de 48 px. *Barra e trilho; itens da barra com 58 px de altura.*
- [x] Apagar `action_button.dart`, `responsive_layout.dart` e `custom_text_field.dart`.
- [x] Separar os cartões de `dungeon_page.dart` e `ermos_achados.dart` em widgets próprios. *O cartão da sala foi para `dungeon/cartao_sala.dart`. `ermos_achados.dart` não tinha widgets: é o gerador das descobertas e foi para `services/exploration/achados.dart`.*
- [x] A Roboto de reserva ainda vem do `fonts.gstatic.com` (o motor do Flutter a pede ao abrir); sem rede o app abre igual. Servir do próprio site com `fontFallbackBaseUrl`, ou dizer ao motor que a Alegreya basta. *A Alegreya também se chama "Roboto" no pubspec. Só letras fora das fontes do app (grego, cirílico) ainda buscam a Noto no Google.*

## Fase 7: subsistemas e nicho (um de cada vez, quando der vontade)

- [x] Itens mágicos completos do LB2, com espadas inteligentes (Tabelas 8.2–8.11, p.104–123). L *Tabelas em `lib/utils/itens_magicos_lb2.dart` e a mente da espada inteligente (8.4, poderes das pp.108–109) em `espada_inteligente.dart`. Na página de Masmorras: a chave "Itens mágicos do Livro II" nos ajustes, desligada por padrão para não mudar a masmorra de quem usa só o LB1 (as fotos antigas não mudaram; entrou um caso novo), e o cartão "Item mágico", por coluna da 8.2 ou por tipo. `TreasureResolver` e `TiposDeTesouro.sortear` aceitam `livroII`, mas Encontros e Mesa ainda não têm a chave (telas de outra frente); o Solo segue com a A1.1. Ficaram de fora o efeito de cada item (só nome, talento, cargas, quantidade e a mente da espada), as cargas do Anel do Desejo (o texto não fecha a conta) e o alinhamento das espadas inteligentes que não são amaldiçoadas, que o livro deixa com o Mestre. Na 8.9 falta o 90 (88-89, "91-91"): ficou com o Anel da Anti-Ilusão.*
- [x] Marcos urbanos e rejornada (Urbana p.80–87). L *Cartão "Marco Urbano" (`urbano/cartao_marco_urbano.dart`, `services/urban/marco_urbano.dart`): a estadia dia a dia com a Trilha de Ocorrências e a Tabela 4.1 (clima estranho sobe a trilha e manda as seguintes às especiais; 9–10 rola nas especiais; incêndio destrói 1d3 localidades pelo 1d10, sem repetir), os eventos do Arredor por acampado, a bebedeira (com os 1d4 rumores das tabelas que já existem e o 1 em 1d6 de briga, que aponta o cartão Briga de taverna), os estoques limitados da estadia e as dez localidades com preços, compras e treinos resumidos. Desabastecimento, feriado e medo valem para o dia seguinte, já que o teste é no fim do dia. Quem está em cada localidade e o dinheiro de cada um ficam no papel, como na folha do livro.*
- [x] Perigos urbanos (Urbana apêndice A, p.102–107). M *Cartão "Perigos urbanos" (`urbano/cartao_perigos.dart`, `services/urban/perigos.dart`): os dez perigos com os efeitos resumidos e cada chance em 1d6 já rolada (desabastecimento aponta o Mercado). Invasão pergunta se a cidade se rendeu; motim só testa a turba se houve repressão, e o vox populi quando não há turba; peste rola cada vizinho, vê a quarentena pelos distritos fechados e dá as baixas; o monstro gigante tem rodadas que somam construções e mortos até o abandono. Testes que são por pessoa ou por item (bombardeio, brutalidade, contágio, convocação) rolam uma vez, como exemplo. O desabastecimento não liga sozinho o Mercado.*
- [x] Telhados: regras de trajeto (Urbana p.47 e p.100). P *O cartão Telhados (`urbano/cartao_telhados.dart`) ganhou "Atravessar" (`services/urban/telhados.dart`): queda de cada não ladrão por hexágono (1–2 com sobrecarga, os últimos da conta), 1d6 por andar, tempo com atalho e o 1 em 1d6 de ser visto só quando alguém procura. Quem cai para de testar. O combate em telhados (p.72–73) ficou de fora.*
- [x] Urbancrawl sobre as galerias e telhados que já existem (Urbana p.96–101). L *Cartão "Urbancrawl" (`urbano/cartao_urbancrawl.dart`, `services/urban/urbancrawl.dart`): trajeto pelo menor Status do caminho (6 − Status em 1d6) com o evento de rua do gerador que já existe; atalho pelas ruas (bardo), pelos telhados (ladrão, com a travessia do item dos telhados e sem evento) ou pelos esgotos (um reconhecimento de galeria no lugar do evento); exploração de 1 turno com evento; abertura de atalho (1–3, ladrão e bardo 1–4; depois 1 e 2; dois testes por ponto; a falha esgota o ponto) gastando 1 turno por distrito; e o relógio em turnos e horas. O mapa, os pontos e as rotas ficam na Ficha de Urbancrawl, no papel; o +1 turno de um evento em que o grupo se envolve fica para o Mestre somar.*
- [x] Facções: reação e turno de facções (Urbana p.38–41). L *Cartão "Facções" (`urbano/cartao_faccoes.dart`, `services/urban/faccoes.dart`): criar facções pelo nível (dado, recursos e PV da p.39), Turno de Facções (ação política, conflitos par a par nos empates, novo nível depois), reação da Tabela 2.10 com +4/-4, as duas vinganças com a trilha, e o grupo atrapalhando a facção ou ela ao grupo. Leituras: o XP de cada nível (10/20/35/60) conta do zero a cada nível e o que sobra passa adiante, e os 100 XP do nível 5 ficam sem uso; o dano cai no recurso com mais PV; no 3º e no 5º nível os recursos vivos voltam ao PV cheio; no 5º o XP cura o recurso mais ferido. Fica só na tela, sem salvar entre visitas; metas, objetivos e nomes de recursos ficam no papel.*
- [x] Brigas de taverna (Urbana p.73–76). M *Cartão "Briga de taverna" ao lado da Taverna (`urbano/cartao_briga.dart`, `services/urban/briga_de_taverna.dart`): conta os brigões da p.76 e monta a multidão como um inimigo só (CA e nocaute pela média, arredondada; a BA fica para o Mestre, que o livro não dá), a guarda que cerca a casa, as sete regras resumidas, o teste de nocaute (Força, arma improvisada, +1 depois de improvisar), o fim (olho roxo, um rumor já confirmado das tabelas de rumores) e os reforços quando sacam armas. Sem brigão contado, a multidão é de arruaceiros. O Combate por Zona (p.76–79) ficou de fora.*
- [x] Perseguições urbanas (Urbana Tabela 3.2, p.68–71). M *Cartão "Perseguição urbana" (`urbano/cartao_perseguicao.dart`, `services/urban/perseguicao_urbana.dart`): dado de velocidade de cada um, as casas que o grupo anda (os dois menores; sozinho, o próprio dado) e a Tabela 3.2 nas ruas, telhados e esgotos, com o efeito guardado para a rodada seguinte. A matriz fica no papel. Leituras: "jogar de novo dois dados" relança os dois menores e vale o novo; subir de d10 dá d12; o d4 não desce; os nomes dos obstáculos foram reescritos. Dividir o grupo é só reescrever os movimentos. O rodapé aponta a regra do LB2, na Mesa.*
- [x] Testando Status (Urbana p.11). P *Cartão "Testando Status" em Cidades (`services/urban/status.dart`): 1d6 contra o Status do distrito; no sucesso, a ficha lembra que o dado pode servir de medida, como no exemplo do livro.*
- [x] Especializações de monstros (LB3 apêndice X, p.202–205). M *Feito: cartão "Especialização de monstro" na seção Encontros (`encounters/cartoes_de_monstros.dart`, gerador em `services/monstros/especializacoes.dart`). Entra só o DV; o resto da ficha aparece como modificadores. A contagem de habilidades usa os DV já especializados; o XP conta Veneno, Encantar, Abraçar o Caos e Magia como especiais. "Ataques 2" do Brutal vem só com o nome no livro; o cartão sugere ler como dois ataques. O apêndice acaba na p.204.*
- [x] Seletor de monstro por DV, habitat ou conceito (LB3 apêndice XIV, p.220–227). M *Feito: cartão "Monstro por DV, habitat ou conceito" na seção Encontros, que sorteia um ou lista os que servem com a página. Listas e páginas em `data/listas_lb3.dart`; quantidade, XP e tesouro vêm de `monstros_lb3.dart` quando a criatura está lá (sem mudar esse arquivo). Com um habitat escolhido, entram também os da lista "Qualquer" (dá para desligar). A segunda lista "Planta" do livro, a dos golens, virou "Construto"; Cobra Constritora e Abelha Assassina, sem conceito no livro, ficaram em Animal e Insetos; os dinossauros não têm habitat nas listas.*
- [x] Seguidores por classe (LB2 Tabelas 6.4–6.11, p.62–69). M *Feito: cartão "Seguidores" na Mesa (`cartao_seguidores.dart`), regra em `services/mesa/seguidores.dart`: as 32 subtabelas, chefe e grupo das classes básicas com as especiais, dois 2d6 nas especializações, uma rolagem a mais por ponto de bônus de Carisma, repetidos descartados, e o custo de 2 PO por DV ao mês (nível conta como DV; animais ficam sem custo calculado). Os itens mágicos dos seguidores não são rolados: o cartão aponta para o Capítulo 8.*
- [x] Domínios e Modo/Turno de Legado (LB2 Tabelas 9.9–9.14, p.133–139). L *Feito: cartões "Domínio", "Aventura do Modo Legado" e "Turno de Legado" na Mesa (`cartao_dominio.dart`, `cartao_modo_legado.dart`), regra em `services/mesa/dominio.dart` e `modo_legado.dart`. Domínio ano a ano: investimento e tesouro, apuração com o dado subindo e descendo, falência, retirada e distribuição (com as travas de ano), teste de governo da 9.9 com os modificadores da p.132, colonos, impostos, exército, conspiração, convulsão e reconstrução. Aventura da 9.10 com a conta dos pontos de vitória e do XP; turnos das 9.11 a 9.14. Decisões: impostos vão para o governante e não para o tesouro (o livro diz "ao seu Governante"); o ajuste do turno de legado entra à mão no Domínio; o "[=1]" do aprisionamento na 9.13 fica como o livro imprime. De fora: combate entre exércitos, construções (cap. 5), títulos, herdeiros e a morte dos aposentados.*
- [x] Reinos, assentamentos e distritos comerciais (LB2 Tabelas 9.17–9.19, p.143–145). P–M *Feito: cartões "Reino" e "Distrito comercial" na Mesa (`cartao_reinos.dart`), regra em `services/mesa/reinos.dart`: as seis colunas da 9.17, a extensão rolando quantos assentamentos (cidade-estado com um), cada um na 9.18 com população, teto e especialistas, e o mercado em 1d10+10 na 9.19, com o que falta e a procura em dia de feira (5, 3 ou 2 em 1d6). Nomes e mapa do reino ficam com o Mestre.*
- [x] Ventos e viagem por água (LB2 Tabelas 6.13 e 5.11). M *Feito: cartão "Viagem por água" na Mesa (`cartao_viagem_por_agua.dart`), regra em `services/mesa/viagem.dart`: as seis embarcações da 5.11, corrente dos rios (×2 ou ÷4), vento diário no mar, calmaria que só para as velas, tempestade (MV × 1d3, direção em 1d8 pelo diagrama, encalhe paralelo à costa, naufrágio 2 ou 1 em 1d6, perdidos sem capitão), nevoeiro de 10% e visibilidade. Passagens e combate entre barcos ficaram de fora.*
- [x] Animais em viagem (Ermos Tabela 2.6, p.29–31). P *Painel "Animais em viagem" nos Ermos (`services/exploration/animais_em_viagem.dart`, `ermos/widgets/painel_animais.dart`): os animais do grupo com movimento, carga (e a carga com montador, para quem tem montador na ficha do LB3), veículo e rações; a soma de moedas e rações e o mais lento. Avisos do Hex de agora (geleira força quem não é iaque nem cão, elefante no deserto, montanha e floresta fria, rodas só em estrada, pântano) e da marcha no 2º dia seguido (o dia guarda se o grupo marchou ontem). Moral (2d6, LB1 p.86) com o valor das fichas do LB3 (p.15–18), diante de perigo para todos ou forçado só para quem o Hex ou a marcha forçam (o dado de cada linha testa o forçado por outro motivo), anotado em "Hoje". Um teste por tipo de animal: o Guia não diz, e no LB1 o grupo testa junto; boi e iaque não têm ficha, e o Mestre decide. Carga acima da conta e ração a menos ficam no texto: o app não conta a carga nem as rações dadas aos animais.*
- [x] Luz natural e horizonte (Ermos Tabela 2.4, p.25). P *No painel da jornada, um seletor de período (manhã, tarde, noite, madrugada) liga as chaves "Sem luz natural" e "Viajando à noite" pela tabela, com o clima e a estação. Mexidas à mão (fumaça, escuridão mágica), ficam assim até o Mestre escolher um período: clima, estação e dia novo não as mudam; sessão antiga com uma delas ligada abre assim. De dia sem luz vale -2, de noite sem luz -4, sem somar (a p.24 dá -6 na floresta à noite); com o sol da meia-noite polar a noite não pesa. Acampar recomeça de manhã. Uma linha diz o alcance do horizonte. Ver o Inexplorado (espiar o Hex vizinho) não ganhou controle próprio.*
- [x] Doenças e venenos (LB2 p.99). P *Feito: cartões "Doenças" e "Venenos" na Mesa (`cartao_doencas_e_venenos.dart`), regra em `services/mesa/doencas_e_venenos.dart`: contágio por mordida (febre não cumulativa, cólera cumulativa), JPC, duração e morte; prazo da licantropia; venenos mortal, de criatura (1d6 por DV) e os quatro preparados turno a turno até 3, com superdose e o custo e o risco de preparar. O dreno de energia (p.100) ficou de fora.*
- [x] Contratar ajudantes e lealdade diária (LB1 p.77–78). P *Feito: cartão "Contratar ajudantes" na Mesa (`cartao_contratar_ajudantes.dart`), com a regra em `services/mesa/funil.dart`: limite pelo Carisma, 2 PP por semana, moral 7 ±1 pelo trato, teste secreto a cada noite que tira quem foge, e a parte do aprendiz (3d6 × 10 PO). Especialistas e mercenários (p.76) ficaram de fora.*

## Decisões em aberto

- ~~Onde ficam as tabelas rápidas da 5c~~: seção nova "Mesa" (decidido em 21/12/2026).
- ~~Navegação embaixo no celular (6b)~~: feita, com as sete seções à vista (decidido em 21/12/2026).
- ~~Língua dos arquivos novos e dos renomeados na Fase 4~~: português (decidido em 21/12/2026).
- Mapas salvos antes de uma mudança no gerador: guardar a versão do gerador ou aceitar que o traçado mude.
