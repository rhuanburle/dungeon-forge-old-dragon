# Conferência das regras com os livros

Em dezembro de 2026 cada gerador foi comparado, tabela por tabela, com os livros de Old Dragon 2. Toda divergência foi conferida na página e corrigida, e cada correção ganhou um teste que cita a página de origem.

| Módulo | Livro | Relatório |
| --- | --- | --- |
| Masmorras e tesouro | Livro I, tabelas 9.1 a 9.3 (p. 142 a 146) e A1.1 | [masmorras](auditoria/masmorras.md) |
| Encontros | Guia de Campanha Ermos, apêndice C (p. 86 a 97) | [encontros](auditoria/encontros.md) |
| Ermos | Guia de Campanha Ermos, cap. 4 e apêndice B | [ermos](auditoria/ermos.md) |
| Solo Dragon | Livro II, Solo Dragon (p. 157 a 167) | [solo](auditoria/solo.md) |
| Cidades (novo) | Guia de Campanha Urbana | [urbano](auditoria/urbano.md) |
| Fichas dos monstros | Livro III, Monstros & Inimigos | esta página, seção Livro III |

## O que estava errado

**Masmorras.** O segundo ocupante e o líder vinham da coluna errada, então Kobolds, Hobgoblins, Necromantes e Dragões nunca apareciam. As colunas de detalhe da sala não seguiam o tipo rolado: toda armadilha era um fosso e toda sala especial era de treinamento. A coluna de tesouro estava deslocada uma faixa e sem o bônus de armadilha e monstro. "1d6 x 1.000" virava 1d6 x 1. Poções e pergaminhos geravam espadas. Os objetos de valor eram inventados. O ouro do 2º e 3º nível estava dez vezes maior.

**Encontros.** Toda célula "Jogue na Tabela" virava um monstro fixo: Qualquer era sempre Goblin, Humanos sempre Cultistas. A quantidade dependia do monstro e não da célula, o que deixava 66 células erradas. A tabela de Humanos quebrava em 7 a 12. Faltavam Oceanos e o teste de encontro da Tabela 3.1.

**Ermos.** A chance de descoberta em área civilizada usava 1d8 em vez de 1d6. O terreno escolhido era ignorado: tudo saía como Floresta. Várias tabelas estavam deslocadas uma linha ou coluna (4.35, 4.38, 4.39) ou lidas na horizontal (4.36). Algumas usavam um único dado para todas as colunas. Faltavam Atoleiro, Incêndio florestal e os desdobramentos do apêndice B.

**Solo Dragon.** Os rumores usavam uma rolagem só em vez de uma por coluna. A tabela A5.5 perdia sete células, entre elas a porta secreta. O tesouro aparecia como "31d6 PO" sem rolar as chances. A página tinha uma regra de investigação que não existe no livro.

## Decisões de leitura

Onde o livro deixa margem, ficou a leitura mais literal, com um comentário no código:

- o bônus de tesouro de armadilha e monstro vale nas colunas 13, 14 e 15, que têm o asterisco da nota e a linha "12-14" (LB1 p. 146);
- com a Tabela 9.3 ligada, a coluna 13 decide se a sala tem tesouro e a 9.3 dá o valor;
- "Jogue Novamente" rola a mesma coluna;
- a sobreposição de faixas da A1.1 segue a tabela impressa;
- nas tabelas de encontro, animais sem número saem solitários, como manda a p. 86;
- grupos de humanos seguem a composição do Livro III (Apêndice VI, p. 180 a 191).

Os relatórios de cada módulo listam os pontos que continuam incertos.

## Livro III: Monstros & Inimigos

O índice `lib/data/monstros_lb3.dart` guarda, para cada criatura, só o nome, a página impressa e a Quantidade de Encontro X (Y). Nada de descrição ou de ficha de combate. Todas as criaturas que as tabelas A13 sorteiam estão no índice. Também estão os ocupantes e líderes da Tabela 9.1, os guardiões e covis dos Ermos e os encontros do Solo Dragon, com os plurais que cada gerador escreve. No PDF, a página é a impressa mais 2.

- **Quantidade de Encontro (p. 8).** X é quantos andam vagando; Y, entre parênteses, quantos vivem no covil. Dragões jovens e velhos e elementais menores e maiores ficam num quadro "Variações" sem número próprio, e repetem o da entrada.
- **Masmorras.** Os ocupantes I e II da Tabela 9.1 moram na masmorra, então rolam Y com a rolagem à mostra ("Orcs, 1d6 × 10: 40"). O líder é um só. A ficha e o documento ganham "Ficha: Livro III, Orcs na p. 141 e ...". O Necromante não tem entrada no LB3 e fica sem página.
- **Monstros errantes.** O Novo Monstro e os ocupantes tirados das A13 usam o número da célula, como manda a p. 213 ("Número de Encontro"). Esse número muda com a dificuldade e o nível. Em 89 das 166 criaturas ele não é o X da entrada; quase sempre a célula não traz número, e o encontro é solitário.
- **Frequência (p. 213).** O teste é 1 em 1d6: a cada 2 turnos se os encontros são comuns, 3 se incomuns, 4 se raros. O livro não dá raridade por monstro, então o Mestre escolhe no seletor "Encontros" da página de Encontros, no Subterrâneo. O barulho ou a luz continuam subindo a chance para 1-2 (LB1 p. 72).
- **Encontros.** O cartão e o documento mostram "Ficha: Livro III, p. N". Os grupos de humanos rolam a composição do Apêndice VI. As tabelas das p. 213 a 219 são as mesmas A13 do Guia Ermos.
- **Ermos.** Os blocos com guardião, morador, ocupante, dono, povo, quem está no acampamento, lorde ou guarnição ganham uma linha "Ficha". Os "bárbaros" do acampamento são os Nômades (p. 189), que o livro diz serem chamados assim e que têm a mesma tribo de 3d10x10.
- **Solo Dragon.** Cada encontro da A5.x mostra a página, por exemplo "Minotauro: Livro III, p. 133".
- **Sem entrada no LB3.** Necromante (Tabela 9.1), Aranha Peluda Gigante (Tabela 4.19 dos Ermos; o livro só tem a Aranha Caçadora, descrita como peluda, mas a 4.19 traz as duas), Kawamung e os ocupantes humanos genéricos de castelos.
