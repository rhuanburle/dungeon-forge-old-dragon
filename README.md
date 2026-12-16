# Dungeon Forge

Ferramentas de mestre para **Old Dragon 2**, no navegador: <https://dungeon-forge-1ca19.web.app>

| Seção | O que faz | Fonte |
| --- | --- | --- |
| Masmorras | Masmorra completa: origem, ocupantes, rumor e cada sala com ar, cheiro, som, armadilhas e tesouro. Mapa desenhado com portas e porta secreta, em PNG ou .dd2vtt (paredes e portas para Foundry e outras mesas virtuais). O Mestre reescreve qualquer linha e acrescenta anotações | Livro I, tabelas 9.1 a 9.3 e A1.1 |
| Encontros | Encontros por terreno, perigo e nível do grupo, com as subtabelas roladas até o fim | Guia de Campanha Ermos, apêndice C |
| Ermos | Exploração de hexágonos: descobertas, covis, ruínas, castelos, rios, estradas e perigos naturais | Guia de Campanha Ermos, cap. 4 e apêndice B |
| Cidades | Localidades, NPCs, rumores, sussurros, construções, encontros e galerias | Guia de Campanha Urbana |
| Solo Dragon | Masmorra para um jogador: rumores, oráculo, salas, investigação e câmara final | Livro II, Solo Dragon |
| Salvos | Guarda qualquer resultado no navegador, exporta em Markdown e imprime em PDF | |

Ferramenta de fã, sem vínculo com a editora. As ilustrações foram geradas para este projeto.

## Rodar

Precisa do Flutter 3.38 ou mais novo.

```bash
flutter pub get
flutter run -d chrome
```

## Testar

```bash
flutter analyze
flutter test
```

Os testes das tabelas citam a página do livro de onde cada valor saiu. O registro da última conferência com os livros está em [`docs/auditoria-regras.md`](docs/auditoria-regras.md).

## Publicar

O GitHub Actions analisa, testa, compila e publica no Firebase Hosting a cada push na `main`; pull requests ganham um canal de pré-visualização. Para publicar à mão:

```bash
rm -rf build/web   # o build não limpa a pasta; sobras iriam junto
flutter build web --release
firebase deploy --only hosting
```

## Estrutura

```
lib/
  app/            seções e rotas
  enums/          enums das tabelas
  tables/         tabelas dos livros (urban/ para o Guia Urbano)
  services/       geradores, salvos e exportação
  models/         resultados e o Documento comum usado para salvar e exportar
  presentation/   páginas e componentes do tema pergaminho
  theme/          cores e tipografia (Alegreya e Alegreya SC)
assets/
  fonts/          fontes embutidas (licença OFL)
  images/         ilustrações em nanquim
```
