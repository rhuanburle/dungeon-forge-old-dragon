# Módulo Urbano: camada de regras (OD2 Guia de Campanha Urbana)

Páginas = numeração impressa (PDF = impressa + 2). Textos conferidos no pdftotext e, nas tabelas críticas,
na imagem da página (pp. 16, 21, 32–33, 54–55, 57, 59, 66, 94–95).

## Arquivos
- lib/tables/urban/: tabela_urbana.dart (TabelaUrbana/FaixaUrbana), localidade_tables.dart, npc_tables.dart,
  rumor_tables.dart, construcao_tables.dart, galeria_tables.dart, evento_tables.dart
- lib/services/urban/: urban_service.dart (fachada, reexporta enums/resultados), urban_enums.dart,
  urban_results.dart, dados_urbanos.dart (RoladorUrbano sobre DiceRoller.rollDice, Sorteio, colchetes [1d4 – ...])
- test/services/urban/: tabelas_urbanas_test.dart, urban_service_test.dart, urban_textos_test.dart (frase do
  Sussurro em todas as combinações, dado fora da folha, nível da água, rótulos), dados_fixos.dart (dublê de DiceRoller)
- test/presentation/features/urbano/urbano_page_test.dart: todos os botões da página, opção noturna, dado fora da folha

## Tabelas implementadas
| Tabela | Página |
|---|---|
| Status 1–5 (nome e descrição) | 11–12 |
| Tabela 1.1 Atividade Econômica (4 colunas, 1d6, disponibilidade) | 13 |
| Governo típico por Estatuto Político | 13–14 |
| Tabela 1.2 Classe Social + Homens Livres / Clero / Nobreza (1d100) | 16 |
| Rumor Tradicional (4 exemplos) + Verdadeiro ou Falso 1–2 em 1d6 | 19 |
| Tabela 2.1 Sussurros (10 pistas, 1d12) + frase do Mestre e frase inicial dos jogadores em texto corrido | 20–22 |
| Tabela 2.7 Quadro de Anúncios & Serviços (1d4 coluna, 1d20) + 1d4+1 anúncios | 31–33 |
| Tipos de Telhados por Status (1d6) | 48 |
| Tabela 2.13 Reconhecimento de Galerias (2d6) | 51 |
| Tabela 2.14 Desdobramento: Marcos, Marcos Especiais, Característica, Eventos, Achados (sem valor/úteis/valiosos) | 54 |
| Nível da água (Seco a Enxurrada), turnos por reconhecimento, Enxurrada (1d2 turnos, termina num Marco, Seco) | 49–51 |
| Tabela 2.15 Encontros no Esgoto (3 níveis; dado por dificuldade 1d6/1d10/1d12, p. 53) | 53, 55 |
| Construções Abandonadas: Procurando e Ocupação por Status (1d6) | 55–56 |
| Tabela 2.16 Gerando Construções Abandonadas (6 colunas) | 57 |
| Chance de Evento por Status (1d10) | 58 |
| Tabela 3.1 Tipo de Evento Diurno (2d6 × 5 Status) | 59 |
| Listas 1d20: Cotidiano, Pessoas, Drama, Crime, Estranho (100 eventos) | 60–66 |
| Eventos Noturnos: crime 1–4 em 1d6, 1d20 ± Status, 40 eventos | 66–68 |
| Gotejamento de Dados (passos 1 em parte, 4, 6–10) + Tabela 5.1 Especialidade + descrição dos Status | 88–93 |
| Grupo Urbano Pequeno 1d10; Tabelas 5.2 Assentamentos, 5.3 Povoado, 5.4 Aldeia, 5.5 Vila | 93–95 |

Os textos dos eventos foram extraídos por script (colunas do pdftotext) e mantidos como impressos, com os
colchetes `[1d4 – 1. ... | 4. ...]` resolvidos em tempo de execução.

## UNCERTAIN / interpretações (o livro não define, ou é ambíguo)
1. p. 51: o texto diz "jogue 1d6 na tabela Reconhecimento de Galerias", mas a Tabela 2.13 é 2d6 (2–12). Usado 2d6.
2. p. 66: evento noturno que NÃO é crime (5–6 no 1d6): o livro não diz o que jogar. Usada a Tabela 3.1; se ela der Crime, o 2d6 é jogado de novo até sair outro tipo, para nunca contradizer o "não ligado ao crime" (nota no resultado).
3. (corrigido) A lista de Eventos Noturnos vai de 1 a 40 (pp. 67–68); a versão anterior parava no 25 e trocava 26–40 pelo 25. Com os modificadores da p. 66 o resultado fica entre −9 e 40, sempre dentro da lista. O evento 37 não tem ponto final no livro; foi acrescentado.
4. p. 66: no crime noturno o Mestre escolhe entre a lista diurna de Crime e a lista noturna; padrão = lista noturna, opção `crimeNoturnoNaListaDiurna`, exposta na página como chave quando o Período é Noite.
5. Gotejamento (pp. 88–93): onde cada dado cai na Ficha só o Mestre vê. A página deixa ele dizer qual dado caiu fora da folha (`dadoForaDaFolha`, 1 a 7): esse dado é eliminado de todos os passos (p. 88); se for o dado diferente, seu valor ainda decide a Economia, como se jogado de novo na mesa (p. 92). Com dois ou mais fora o livro manda jogar tudo de novo, por isso só um pode sair. Isolado/ilhado/pontes não são simulados. Empates de Status, que o livro resolve pela soma dos dados vizinhos, são resolvidos pela ordem dos dados (nota só quando há empate no maior ou no menor).
6. Status (p. 90): "empate no maior → um 5, os demais 4" e "empate no menor → um 1, os demais 2"; os demais dados recebem 4, 3, 2... (3, 2... se houve empate no maior), mínimo 2.
7. Especialidade (p. 92): leitura literal de "maior número que se repete": o maior valor que aparece em dois ou mais dados. Sem repetição (só possível com dado fora da folha) usa-se o maior resultado, com nota. Alinhamento e Esgoto usam "o resultado que mais se repetir", empate = o mais alto (texto diferente no livro). "Quina" lida como 5 ou mais dados iguais.
7a. Muralhas (p. 92): pares x ímpares entre os dados na folha. Com os 7 dados nunca há empate, então "não há muralha" só aparece quando um dado cai fora da folha, como no livro.
7b. Governo típico do Domínio (p. 14) escolhido pelo tipo: Cidade → Duque ou Duquesa; Metrópole → Rei ou Imperador (capital).
8. Cidade x Metrópole: o livro não decide pelo número; classificação derivada das faixas das pp. 9–10 (até 10 mil Cidade, acima de 30 mil Metrópole, entre eles "Cidade ou Metrópole").
9. p. 90: 7 resultados 6 não têm multiplicador (piada da loteria): habitantes = nulo, com o texto do livro.
10. p. 19: Rumor Tradicional não tem tabela; os 4 exemplos são sorteados em 1d4 só por conveniência.
11. pp. 94–95: "Salinas Pesca (fluvial e marítima)" mantido como impresso nas Tabelas 5.2–5.5 (provável erro; a Tabela 1.1 traz "Pesca (fluvial e marítima)"). Grafias "Baroneza" (p. 16) mantidas.
12. p. 55: as linhas tracejadas que separam as faixas de dificuldade da Tabela 2.15 não são visíveis no PDF; implementado como o livro descreve na p. 53 (o dado limita as linhas: 1d6 → 1–6 etc.).
13. Investigação (pp. 20–22) não é tabelada: o SussurroGerado traz a frase completa (Mestre), a frase inicial com só as Pistas 2 e 5 (jogadores) e as 10 pistas como roteiro.
14. Frase do Sussurro (p. 20): o modelo impresso, preenchido com a tabela, gera "da A Guilda", "planeja subornar contra" e "pode fazer com que ... pode queimar". Cada entrada da Tabela 2.1 ganhou uma forma para a frase (rumor_tables.dart, `...NaFrase`), com artigo minúsculo e contração ("do Conselho Real", "junto aos cobradores", "de um culto secreto de…"). Os conectivos mudaram: "planeja [ação + preposição própria] [alvo] [da facção], por conta de [motivo], mas [reviravolta], e, se ninguém agir, [consequência]. Segundo [fonte], tudo começou por causa de [origem]." Consequência sem verbo no livro ("Um golpe de estado empreendido") virou "um golpe de Estado será dado"; "Um sargento durante a folga" virou "um sargento de folga"; as barras ("A Coroa Real/Governo da Cidade") viraram "(ou ...)". A frase dos jogadores não usa colchetes: "alguém da [facção] planeja algo contra alguém da [facção]...", com nota de que as pistas completam o resto. As pistas na lista continuam como impressas. Entradas com "…" (Culto Secreto de…, Igreja de…, Guilda dos…, Contrabando de…) geram uma pergunta para o Mestre completar.
15. Características da Tabela 2.14 (impressas no masculino) concordam com o marco: "Câmara de Tortura finamente decorada", "Ruínas Ancestrais abandonadas há muito tempo".
16. Nível da água (pp. 49–51): a página guarda o nível atual; Eventos 1–2 sobem, 9–10 descem (limitados a Seco e Enxurrada), 7 é Enxurrada. Chegando à Enxurrada: 1d2 turnos, termina num Marco aleatório (jogado na Tabela 2.14), água volta ao Seco, personagens perdidos. O tempo do reconhecimento é 1 turno, 2 na Cintura, 4 no Pescoço.
17. Colchete de variação no começo de frase ("fumaça. [1d4 – ...]") ganha maiúscula ao ser resolvido.

## Fora do escopo (existem no livro, não implementados)
Tabelas 2.2–2.4 (preços, pp. 23–25), 2.5 Comida & Bebida (p. 30), 2.6 Hospedagem (p. 31), 2.8 Comprando
Informações (p. 35), 2.9 Rinhas de Luta (p. 37), Facções e 2.10 Reação da Facção (pp. 38–41), 2.11 Reação da
Guarda (p. 42), 2.12 Julgamentos (p. 45), caçadores de fugitivos (p. 47), Testando Status (p. 11), 3.2 Obstáculos
de Perseguição (p. 71), Brigas de Taverna (pp. 73–76), Localidades 1d10 e 4.1 Ocorrências (pp. 82–83), Evento de
Arredor (p. 87), Urbancrawl (pp. 96–101), Apêndice A (perigos urbanos, pp. 102–107).

## Revisão independente (dez/2026)
Conferência célula por célula de todas as tabelas acima contra o livro, comparação por script dos 140 textos de
eventos com o pdftotext, e teste temporário com todas as 279.936 combinações de 7d6. Correções: lista noturna 26–40
(p. 68), noite sem crime nunca vira Crime, chave da lista diurna de Crime na página, fonte "p. 58 a 68", frase do
Sussurro, Especialidade literal, dado fora da folha, nível da água, rótulos em caixa de frase com "Rótulo, 1d6: 4"
(sem parênteses duplos nem número de evento repetido), descrição dos Status no resultado da cidade, rótulo
"Dificuldade" no lugar de "Perigo".

## Verificação
- `flutter analyze lib/tables/urban lib/services/urban lib/presentation/features/urbano test/services/urban
  test/presentation/features/urbano`: No issues found.
- `flutter test test/services/urban test/presentation/features/urbano`: todos passando (cobertura de faixa de
  todas as tabelas, entradas por página, geradores determinísticos com dublê de DiceRoller, 300 sementes,
  frase do Sussurro em todas as combinações das pistas, página com todos os botões em dois tamanhos).
- LLM local: nada delegado (transcrição exata de tabelas não é verificável barato com modelo de 9b).

## Revisão de 17/12/2026 (branch `correcoes-review`)
- **Textos próprios com o sentido do livro** (644c369):
  - as consequências do Sussurro viraram substantivos ("o que pode levar à ruína do comércio");
  - o Status 1 da localidade diz que as gangues mandam;
  - o bandido campeão da Emboscada é um dos atacantes.
- **Regras** (1ed71d7):
  - Enxurrada nas galerias com a chance de afogamento do LB1 p.69: 1-2 em 1d6, mais 1 sobrecarregado, mais 1 de armadura pesada.
  - Grupo perdido nas galerias: "Perdido!" liga o estado, "Acesso" o desliga, e com o grupo perdido o Acesso não vira Atalho.
  - Rumores da mesma noite sem repetição.
  - Quantidades da construção abandonada resolvidas dentro do texto, ex.: "1d4 (3)".
- **Fora do escopo**: a distância de encontro nas ruas (LB2 p.84: 1d6 × 3 m de dia, 1d6 × 10 m à noite) não entrou, porque Cidades não tem cartão de encontro. Ela já está em `AproximacaoDoEncontro`, se um dia entrar.

### Verificação
- `flutter analyze`: nenhum aviso.
- `flutter test`: 1128 testes passando, sem `print` na saída.
- `flutter build web --release`: compila.
