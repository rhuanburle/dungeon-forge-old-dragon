# Testes

```bash
flutter analyze
flutter test                      # tudo
flutter test test/solo_dragon     # uma pasta
flutter test test/fotos           # só as fotos dos geradores
```

O CI roda os dois primeiros a cada push e em cada pull request, antes do build.

## Como os testes são escritos

- **Página do livro.** Teste de tabela cita a página de onde o valor saiu, como em `test/services/tables/encounter_tables_book_test.dart`. O registro da última conferência com os livros está em [`docs/auditoria-regras.md`](../docs/auditoria-regras.md).
- **Dados controlados.** Os geradores recebem um `DiceRoller`. Use `DiceRoller.withSeed(n)` para um resultado reproduzível, ou um dado com resultados na ordem: `ScriptedDice` (`test/utils/scripted_dice.dart`) ou `DadosFixos` (`test/services/urban/dados_fixos.dart`), que também registram os dados pedidos. Nada de teste que dependa da sorte.
- **Telas.** Os testes de widget ficam em `test/presentation`, com a mesma estrutura de `lib/presentation`.

## Fotos dos geradores

`test/fotos` guarda a saída de cada gerador com sementes fixas: o Markdown exportado da Masmorra, dos Encontros, dos Ermos, das Cidades e do Solo Dragon, e a planta do mapa e da caverna. O teste falha se a saída mudar e aponta a primeira linha diferente.

Servem para refatorar sem mudar resultado. Quando a mudança é de propósito (uma regra corrigida, uma tabela nova que consome outro dado, um traçado novo), grave as fotos de novo e confira o diff dos `.txt` antes do commit:

```bash
ATUALIZAR_FOTOS=1 flutter test test/fotos
git diff test/fotos
```

A planta do mapa merece atenção: os Salvos guardam só a receita (semente, salas, porte) e refazem a planta ao abrir. Mudar `mapa_masmorra.dart` muda o mapa das masmorras já salvas.

## Pastas

| Pasta | O que testa |
| --- | --- |
| `app` | rotas e seções |
| `data` | índice do Livro III e o uso dele nos geradores |
| `enums`, `models`, `mappers` | enums das tabelas, modelos, Documento e conversões |
| `fotos` | saída de cada gerador com sementes fixas |
| `integration` | geração completa de masmorras |
| `presentation` | telas e documentos de cada seção |
| `services` | geradores de Masmorras, Encontros e Ermos, salvos, sessão e exportação |
| `services/mapa` | planta da masmorra e da caverna, exportação para mesa virtual |
| `services/urban` | Cidades |
| `solo_dragon` | Solo Dragon |
| `theme` | contraste das cores |
| `utils` | dados, tesouro e itens mágicos |
