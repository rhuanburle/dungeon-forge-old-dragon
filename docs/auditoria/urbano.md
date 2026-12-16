# Módulo Urbano: camada de regras (OD2 Guia de Campanha Urbana)

Páginas = numeração impressa (PDF = impressa + 2). Textos conferidos no pdftotext e, nas tabelas críticas,
na imagem da página (pp. 16, 21, 32–33, 54–55, 57, 59, 66, 94–95).

## Arquivos
- lib/tables/urban/: tabela_urbana.dart (TabelaUrbana/FaixaUrbana), localidade_tables.dart, npc_tables.dart,
  rumor_tables.dart, construcao_tables.dart, galeria_tables.dart, evento_tables.dart
- lib/services/urban/: urban_service.dart (fachada, reexporta enums/resultados), urban_enums.dart,
  urban_results.dart, dados_urbanos.dart (RoladorUrbano sobre DiceRoller.rollDice, Sorteio, colchetes [1d4 – ...])
- test/services/urban/: tabelas_urbanas_test.dart, urban_service_test.dart, dados_fixos.dart (dublê de DiceRoller)

## Tabelas implementadas
| Tabela | Página |
|---|---|
| Status 1–5 (nome e descrição) | 11–12 |
| Tabela 1.1 Atividade Econômica (4 colunas, 1d6, disponibilidade) | 13 |
| Governo típico por Estatuto Político | 13–14 |
| Tabela 1.2 Classe Social + Homens Livres / Clero / Nobreza (1d100) | 16 |
| Rumor Tradicional (4 exemplos) + Verdadeiro ou Falso 1–2 em 1d6 | 19 |
| Tabela 2.1 Sussurros (10 pistas, 1d12) + frase/frase inicial | 20–21 |
| Tabela 2.7 Quadro de Anúncios & Serviços (1d4 coluna, 1d20) + 1d4+1 anúncios | 31–33 |
| Tipos de Telhados por Status (1d6) | 48 |
| Tabela 2.13 Reconhecimento de Galerias (2d6) | 51 |
| Tabela 2.14 Desdobramento: Marcos, Marcos Especiais, Característica, Eventos, Achados (sem valor/úteis/valiosos) | 54 |
| Tabela 2.15 Encontros no Esgoto (3 níveis; dado por dificuldade 1d6/1d10/1d12, p. 53) | 53, 55 |
| Construções Abandonadas: Procurando e Ocupação por Status (1d6) | 55–56 |
| Tabela 2.16 Gerando Construções Abandonadas (6 colunas) | 57 |
| Chance de Evento por Status (1d10) | 58 |
| Tabela 3.1 Tipo de Evento Diurno (2d6 × 5 Status) | 59 |
| Listas 1d20: Cotidiano, Pessoas, Drama, Crime, Estranho (100 eventos) | 60–66 |
| Eventos Noturnos: crime 1–4 em 1d6, 1d20 ± Status, 25 eventos | 66–67 |
| Gotejamento de Dados (passos 4, 6–10) + Tabela 5.1 Especialidade | 89–93 |
| Grupo Urbano Pequeno 1d10; Tabelas 5.2 Assentamentos, 5.3 Povoado, 5.4 Aldeia, 5.5 Vila | 93–95 |

Os textos dos eventos foram extraídos por script (colunas do pdftotext) e mantidos como impressos, com os
colchetes `[1d4 – 1. ... | 4. ...]` resolvidos em tempo de execução.

## UNCERTAIN / interpretações (o livro não define, ou é ambíguo)
1. p. 51: o texto diz "jogue 1d6 na tabela Reconhecimento de Galerias", mas a Tabela 2.13 é 2d6 (2–12). Usado 2d6.
2. p. 66: evento noturno que NÃO é crime (5–6 no 1d6): o livro não diz o que jogar. Usada a Tabela 3.1 (marcado em nota no resultado).
3. p. 66: Status 1 (1d20+20) e Status 2 (1d20+10) passam de 25, último item da lista noturna. Resultados acima de 25 usam o evento 25 (nota no resultado).
4. p. 66: no crime noturno o Mestre escolhe entre a lista diurna de Crime e a lista noturna; padrão = lista noturna, opção `crimeNoturnoNaListaDiurna`.
5. Gotejamento (pp. 88–93): a parte espacial (posição na Ficha, dados fora da folha, isolado/ilhado, pontes) não é simulada; considera-se que os 7 dados caem na folha e o primeiro é o "dado diferente". Empates de Status, que o livro resolve pela soma dos dados vizinhos, são resolvidos pela ordem de rolagem (nota no resultado).
6. Status (p. 90): "empate no maior → um 5, os demais 4" e "empate no menor → um 1, os demais 2"; os demais dados recebem 4, 3, 2... (3, 2... se houve empate no maior), mínimo 2.
7. Especialidade/Alinhamento/Esgoto (p. 92): "maior número que se repete" lido como o valor que mais se repete, empate = o mais alto. "Quina" lida como 5 ou mais dados iguais.
8. Cidade x Metrópole: o livro não decide pelo número; classificação derivada das faixas das pp. 9–10 (até 10 mil Cidade, acima de 30 mil Metrópole, entre eles "Cidade ou Metrópole").
9. p. 90: 7 resultados 6 não têm multiplicador (piada da loteria): habitantes = nulo, com o texto do livro.
10. p. 19: Rumor Tradicional não tem tabela; os 4 exemplos são sorteados em 1d4 só por conveniência.
11. pp. 94–95: "Salinas Pesca (fluvial e marítima)" mantido como impresso nas Tabelas 5.2–5.5 (provável erro; a Tabela 1.1 traz "Pesca (fluvial e marítima)"). Grafias "Baroneza" (p. 16) mantidas.
12. p. 55: as linhas tracejadas que separam as faixas de dificuldade da Tabela 2.15 não são visíveis no PDF; implementado como o livro descreve na p. 53 (o dado limita as linhas: 1d6 → 1–6 etc.).
13. Investigação (pp. 20–22) não é tabelada: o SussurroGerado traz a frase completa (Mestre), a frase inicial com só as Pistas 2 e 5 (jogadores) e as 10 pistas como roteiro.

## Fora do escopo (existem no livro, não implementados)
Tabelas 2.2–2.6 (preços, comida, hospedagem), 2.8 Comprando Informações, 2.9 Rinhas de Luta, 2.10–2.12
Testes de Reação (Facções, Guarda, Julgamento), 3.2 Obstáculos de Perseguição, 4.1 Ocorrência de Marcos
Urbanos, Evento de Arredor (p. 87), caçadores de fugitivos (p. 47), Apêndice A (perigos urbanos).

## Verificação
- `flutter analyze lib/tables/urban lib/services/urban test/services/urban`: No issues found.
- `flutter test test/services/urban/`: 138 testes passando (cobertura de faixa de todas as tabelas, entradas
  específicas por página, geradores determinísticos com dublê de DiceRoller, 300 sementes aleatórias sem falha).
- LLM local: nada delegado (transcrição exata de tabelas não é verificável barato com modelo de 9b).
