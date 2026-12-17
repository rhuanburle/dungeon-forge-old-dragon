// tables/urban/evento_tables.dart
//
// Eventos Urbanos do OD2 Guia de Campanha Urbana (pp. 58–68).
//
// Os textos são resumos próprios de cada evento, com as mesmas mecânicas
// (quantidades, tipos de bandido, se reinicia o trajeto). Os colchetes de
// variação seguem o formato "[1d4 – 1. caixa | 2. saco | ...]"; o serviço
// resolve esses colchetes jogando o dado indicado.

import 'tabela_urbana.dart';

/// Um evento das listas de 1d20 (ou da lista de Eventos Noturnos).
class EventoUrbanoInfo {
  final String titulo;
  final String texto;

  const EventoUrbanoInfo(this.titulo, this.texto);

  /// Eventos com a marcação "Reinicie um novo trajeto" (p. 59).
  bool get reiniciaTrajeto => texto.contains('Reinicie um novo trajeto');
}

/// Chance de Evento: chance em 1d10 de ocorrer um evento em um trajeto com
/// mudança de distrito, pelo Status do distrito mais perigoso,
/// Guia Urbano p. 58 (Periculosidade).
const Map<int, int> chanceEventoEm1d10PorStatus = {
  5: 1,
  4: 2,
  3: 3,
  2: 4,
  1: 5,
};

TabelaUrbana<String> _tipoDiurno(int status, List<String> v) =>
    TabelaUrbana<String>(
      nome: 'Tabela 3.1 Tipo de Evento Diurno (Distrito Status $status)',
      pagina: 59,
      dado: '2d6',
      faixas: [
        FaixaUrbana(2, 3, v[0]),
        FaixaUrbana(4, 5, v[1]),
        FaixaUrbana(6, 7, v[2]),
        FaixaUrbana(8, 9, v[3]),
        FaixaUrbana(10, 11, v[4]),
        FaixaUrbana.unico(12, v[5]),
      ],
    );

/// Tabela 3.1 Tipo de Evento Diurno (2d6 por Status do distrito),
/// Guia Urbano p. 59.
final Map<int, TabelaUrbana<String>> tabelaTipoEventoDiurno = {
  5: _tipoDiurno(5, const [
    'Crime',
    'Pessoas',
    'Cotidiano',
    'Pessoas',
    'Drama',
    'Estranho',
  ]),
  4: _tipoDiurno(4, const [
    'Crime',
    'Pessoas',
    'Cotidiano',
    'Cotidiano',
    'Drama',
    'Estranho',
  ]),
  3: _tipoDiurno(3, const [
    'Crime',
    'Cotidiano',
    'Cotidiano',
    'Pessoas',
    'Drama',
    'Estranho',
  ]),
  2: _tipoDiurno(2, const [
    'Drama',
    'Crime',
    'Cotidiano',
    'Pessoas',
    'Cotidiano',
    'Estranho',
  ]),
  1: _tipoDiurno(1, const [
    'Cotidiano',
    'Pessoas',
    'Cotidiano',
    'Crime',
    'Drama',
    'Estranho',
  ]),
};

/// Eventos Noturnos: chance de 1–4 em 1d6 de o evento noturno ser ligado
/// ao crime, Guia Urbano p. 66.
const int chanceCrimeNoturnoEm1d6 = 4;

/// Eventos Noturnos: modificador do 1d20 na lista de Eventos Noturnos por
/// Status do distrito, Guia Urbano p. 66. Resultado menor que 1 cancela o
/// evento.
const Map<int, int> modificadorEventoNoturnoPorStatus = {
  5: -10,
  4: -5,
  3: 5,
  2: 10,
  1: 20,
};

/// Eventos Urbanos — Cotidiano (1d20), Guia Urbano pp. 60–61.
final eventosCotidiano = TabelaUrbana<EventoUrbanoInfo>.sequencial(
  nome: 'Eventos Urbanos (Cotidiano)',
  pagina: 60,
  dado: '1d20',
  valores: const [
    // 1
    EventoUrbanoInfo(
      'Carregadores',
      'estivadores tentam passar pela rua estreita com [1d4 – 1. uma '
          'caixa | 2. um saco | 3. uma estátua | 4. um barril] e brigam '
          'aos gritos sobre onde entregar. Ninguém passa. Reinicie um novo '
          'trajeto.',
    ),
    // 2
    EventoUrbanoInfo(
      'Padeiro',
      'o padeiro passa oferecendo [1d4 – 1. pão quente | 2. rosca velha '
          '| 3. torta barata | 4. pão mofado]. Abre o apetite de quem tem '
          'fome ou embrulha o estômago.',
    ),
    // 3
    EventoUrbanoInfo(
      'Pregoeiro',
      'um arauto grita a notícia do dia: [1d4 – 1. novos impostos | 2. '
          'navios no porto | 3. uma execução pública | 4. um decreto do '
          'rei]. Uns aplaudem, outros vaiam ou bocejam.',
    ),
    // 4
    EventoUrbanoInfo(
      'Músicos',
      'músicos de rua tocam [1d4 – 1. alaúde | 2. gaita | 3. tambor | 4. '
          'rabeca]. Alguns dançam; outros jogam moedas só para a música '
          'acabar.',
    ),
    // 5
    EventoUrbanoInfo(
      'Discussão',
      'dois homens brigam aos berros por [1d4 – 1. uma dívida de jogo | '
          '2. um peixe podre | 3. a honra da família | 4. um lugar na '
          'feira]. Está quase saindo soco, e já tem plateia.',
    ),
    // 6
    EventoUrbanoInfo(
      'Penico',
      'esvaziam um penico pela janela e a sujeira cai em [1d4 – 1. um '
          'dos personagens | 2. um nobre | 3. um guarda | 4. lugar '
          'nenhum]. A rua ri ou se revolta.',
    ),
    // 7
    EventoUrbanoInfo(
      'Procissão',
      'um cortejo religioso passa devagar, cantando e levando [1d4 – 1. '
          'uma relíquia | 2. um símbolo sagrado | 3. um andor pesado | 4. '
          'a imagem de um santo]. A rua fica tomada. Reinicie um novo '
          'trajeto.',
    ),
    // 8
    EventoUrbanoInfo(
      'Gado',
      'um boi bravo foge do curral e dispara pela rua. No tumulto, [1d4 '
          '– 1. uma carroça | 2. uma barraca | 3. um guarda | 4. um '
          'personagem] acaba no chão. Reinicie um novo trajeto.',
    ),
    // 9
    EventoUrbanoInfo(
      'Tropeço',
      'um bêbado se enrosca em [1d4 – 1. uma pedra solta | 2. um '
          'vira-lata | 3. uma poça imunda | 4. uma corda] e fica estirado '
          'no meio da rua, gargalhando e bloqueando a rua. Reinicie um '
          'novo trajeto.',
    ),
    // 10
    EventoUrbanoInfo(
      'Gritos',
      'um bando de crianças corre aos berros com [1d4 – 1. um trapo | 2. '
          'um gato apavorado | 3. um boneco de palha | 4. uma guirlanda de '
          'flores] e brinca bem no meio do caminho. Reinicie um novo '
          'trajeto.',
    ),
    // 11
    EventoUrbanoInfo(
      'Cortejo',
      'um enterro cruza a rua entre choro e lamento. O caixão mal '
          'fechado deixa ver parte do morto, e o fedor incomoda quem chega '
          'perto.',
    ),
    // 12
    EventoUrbanoInfo(
      'Fogão',
      'um fogareiro de rua solta uma nuvem de fumaça. [1d4 – 1. peixe '
          'torrado | 2. sopa derramada | 3. gordura quente | 4. vinho em '
          'chamas] se espalha e faz o povo recuar tossindo.',
    ),
    // 13
    EventoUrbanoInfo(
      'Mendigos',
      'mendigos cercam o grupo pedindo esmola. Um deles mostra [1d4 – 1. '
          'uma perna amputada | 2. uma tigela rachada | 3. um cão '
          'esfomeado | 4. um estandarte remendado]. A insistência comove '
          'ou irrita.',
    ),
    // 14
    EventoUrbanoInfo(
      'Derrame',
      'uma carroça de feira despeja sua carga na rua: [1d4 – 1. nabos | '
          '2. maçãs | 3. tomates | 4. batatas] para todo lado. Quem anda '
          'distraído tropeça.',
    ),
    // 15
    EventoUrbanoInfo(
      'Sermão',
      'um pregador anuncia o fim do mundo, com peste, fome e guerra. Ao '
          'redor se juntam [1d4 – 1. fiéis | 2. zombeteiros | 3. guardas '
          'impacientes | 4. bêbados rindo]. É uma bagunça.',
    ),
    // 16
    EventoUrbanoInfo(
      'Coletores',
      'o xerife recolhe impostos na rua, escoltado por quatro guardas. '
          'Uma multidão protesta, e a escolta vigia de perto para ninguém '
          'atacá-lo. Reinicie um novo trajeto.',
    ),
    // 17
    EventoUrbanoInfo(
      'Palco',
      'um palco montado às pressas junta gente para ver [1d4 – 1. uma '
          'comédia | 2. uma briga de cães | 3. um duelo com espadas de pau '
          '| 4. uma apresentação musical]. Até os comerciantes param para '
          'olhar.',
    ),
    // 18
    EventoUrbanoInfo(
      'Taverna',
      'a porta de uma taverna se abre e [1d4 – 1. um beberrão | 2. um '
          'casal aos tapas | 3. um guarda machucado | 4. um menestrel '
          'bêbado] é posto para fora aos empurrões e rola pela rua.',
    ),
    // 19
    EventoUrbanoInfo(
      'Aplausos',
      'um malabarista de facas arranca aplausos, até que uma lâmina '
          'quase acerta [1d4 – 1. um fidalgo | 2. um cão | 3. alguém da '
          'plateia | 4. um personagem]. O clima fica tenso.',
    ),
    // 20
    EventoUrbanoInfo(
      'Sinos',
      'os sinos da torre tocam fora de hora. O boato é de [1d4 – 1. um '
          'ataque | 2. um incêndio | 3. uma festa adiantada | 4. erro do '
          'sineiro], e a agitação toma a rua. Reinicie um novo trajeto.',
    ),
  ],
);

/// Eventos Urbanos — Pessoas (1d20), Guia Urbano pp. 61–62.
final eventosPessoas = TabelaUrbana<EventoUrbanoInfo>.sequencial(
  nome: 'Eventos Urbanos (Pessoas)',
  pagina: 61,
  dado: '1d20',
  valores: const [
    // 1
    EventoUrbanoInfo(
      'Arnaldus, o Teimoso',
      'quer vender ao grupo uma corda puída que, segundo ele, enforcou '
          'alguém famoso. Segue os personagens por várias ruas, elogiando '
          'a corda e pedindo moedas.',
    ),
    // 2
    EventoUrbanoInfo(
      'Beatrix da Fonte',
      'oferece uma caneca de água limpa da fonte central e não para de '
          'contar casos de cada viajante que já bebeu ali. A água é boa; a '
          'conversa não acaba.',
    ),
    // 3
    EventoUrbanoInfo(
      'Godofredo das Sardas',
      'um rapaz sardento gruda no grupo e quer saber de cada arma e cada '
          'façanha. Pergunta sem parar, encantado, sem notar que incomoda.',
    ),
    // 4
    EventoUrbanoInfo(
      'Ysabel, a Bondosa',
      'traz uma cesta de pão quente e faz questão de que os heróis '
          'provem. Depois abençoa cada um em nome dos santos do bairro, '
          'com rezas e simpatias demoradas.',
    ),
    // 5
    EventoUrbanoInfo(
      'Ruprecht da Lamparina',
      'um homem baixinho, de lamparina acesa, se oferece como guia por '
          'umas poucas moedas. Fala o tempo todo das sombras nas paredes.',
    ),
    // 6
    EventoUrbanoInfo(
      'Hugo do Cajado',
      'um velho de cajado pede ajuda para cruzar a rua, mas anda bem até '
          'demais. Do outro lado, desfia parábolas sem fim sobre santos, '
          'reis e guerras antigas.',
    ),
    // 7
    EventoUrbanoInfo(
      'Clotilda das Rãs',
      'carrega um balde de rãs vivas, cada uma com uma sorte diferente, '
          'diz ela. Tenta vendê-las ao grupo e abre a mão para mostrar uma '
          'pulando.',
    ),
    // 8
    EventoUrbanoInfo(
      'Baldric, o Ansioso',
      'um rapaz magrelo pergunta se o grupo foi pago para matá-lo. '
          'Paranoico, segue os personagens de perto e implora que jurem '
          'não estar atrás dele.',
    ),
    // 9
    EventoUrbanoInfo(
      'Berengar dos Pregos',
      'um ferreiro sujo de fuligem oferece punhados de pregos que, '
          'garante, furam qualquer armadura. Acompanha o grupo pelo '
          'quarteirão sacudindo um saco de ferro barulhento.',
    ),
    // 10
    EventoUrbanoInfo(
      'Gertrud, a Fofoqueira',
      'uma velha a caminho da fonte, com cestos de roupa suja, para o '
          'grupo e despeja todos os escândalos do bairro. Diz que '
          'forasteiros precisam saber a verdade sobre a cidade.',
    ),
    // 11
    EventoUrbanoInfo(
      'Kaspar do Dente Quebrado',
      'vendedor banguela e de bafo forte oferece ossinhos que seriam '
          'relíquias de santos, mártires ou bruxas queimadas. Quer o '
          'dinheiro na hora.',
    ),
    // 12
    EventoUrbanoInfo(
      'Isolda da Janela',
      'chama o grupo do alto de uma sacada e quer saber se são os '
          'campeões da profecia. Sem esperar, atira uma chave velha '
          'enrolada num pano e jura que ela abre um tesouro em algum '
          'porão.',
    ),
    // 13
    EventoUrbanoInfo(
      'Dietrich dos Mapas',
      'um ambulante desenrola pergaminhos e jura ter feito o mapa mais '
          'fiel da cidade. O desenho é borrado e confuso, mas ele garante '
          'que está perfeito.',
    ),
    // 14
    EventoUrbanoInfo(
      'Sigismundo do Chapéu',
      'homem de chapéu espalhafatoso pede que um herói o ajeite na '
          'cabeça dele, porque só um herói acerta o destino. Enquanto '
          'isso, conta histórias sem pé nem cabeça; no fim, pede moedas.',
    ),
    // 15
    EventoUrbanoInfo(
      'Brunhild da Voz Alta',
      'mulher grandalhona saúda o grupo aos berros e chama a atenção de '
          'todos. Quer abraçar cada um e reza alto por eles. Se tentarem '
          'sair, vai atrás abençoando.',
    ),
    // 16
    EventoUrbanoInfo(
      'Helena do Gato',
      'uma moça com um gato gordo e mole quer que os heróis acariciem o '
          'bicho, que espanta maus espíritos, diz ela. O gato reclama aos '
          'miados e arranha quem quer sair.',
    ),
    // 17
    EventoUrbanoInfo(
      'Engelbert das Canções',
      'um bêbado bonachão agarra o braço de um personagem e começa a '
          'cantar, pedindo coro. Se ninguém canta junto, se ofende, diz '
          'que o grupo despreza o povo e sai espalhando boatos.',
    ),
    // 18
    EventoUrbanoInfo(
      'Frida da Tempestade',
      'uma andarilha esquisita, sacudindo panos coloridos, se oferece '
          'para ler o futuro do grupo em troca de moedas ou de favores '
          'íntimos. Recusada, roga pragas teatrais que assustam o povo e '
          'sujam a reputação dos heróis.',
    ),
    // 19
    EventoUrbanoInfo(
      'Anselmo do Tambor',
      'um moleque com um tambor velho segue o grupo batucando e diz que '
          'aquele é o som da vitória do grupo. Quanto mais pedem silêncio, '
          'mais alto ele toca.',
    ),
    // 20
    EventoUrbanoInfo(
      'Odelina da Pomba',
      'traz uma pomba branca e quer que os heróis a toquem para ganhar '
          'paz. A pomba caga no ombro de quem toca, e ela jura que é '
          'sorte.',
    ),
  ],
);

/// Eventos Urbanos — Drama (1d20), Guia Urbano pp. 62–64.
///
/// Todos os eventos deste tipo devem ser tratados como se tivessem a
/// descrição "Reinicie um novo trajeto" (p. 62).
final eventosDrama = TabelaUrbana<EventoUrbanoInfo>.sequencial(
  nome: 'Eventos Urbanos (Drama)',
  pagina: 62,
  dado: '1d20',
  valores: const [
    // 1
    EventoUrbanoInfo(
      'Desabamento',
      'um prédio velho desaba e cobre a rua de pedra e madeira. O povo '
          'foge gritando, e a poeira e o entulho fecham a passagem.',
    ),
    // 2
    EventoUrbanoInfo(
      'Procissão',
      'uma procissão comprida toma a rua com imagens, cantos e incenso. '
          'Os fiéis se ajoelham e ninguém atravessa até o rito acabar.',
    ),
    // 3
    EventoUrbanoInfo(
      'Incêndio',
      'um prédio próximo pega fogo e a fumaça sufoca. Vizinhos passam '
          'baldes de mão em mão; guardas afastam os curiosos e fecham a '
          'rua.',
    ),
    // 4
    EventoUrbanoInfo(
      'Desfile',
      'tropas marcham em formação ao som de tambores, com cavalos e '
          'estandartes ocupando a rua de ponta a ponta. Todos esperam o '
          'desfile passar.',
    ),
    // 5
    EventoUrbanoInfo(
      'Linchamento',
      'uma turba arrasta um acusado até o meio da rua e o agride com '
          'paus e pedras. Ninguém passa por ali sem ser notado.',
    ),
    // 6
    EventoUrbanoInfo(
      'Desmoronamento',
      'a parede de uma obra cai de repente, levanta poeira e fecha parte '
          'da rua. Os operários gritam tentando salvar ferramentas e '
          'pertences enterrados.',
    ),
    // 7
    EventoUrbanoInfo(
      'Pânico',
      'corre o boato de que o poço foi envenenado. Gente empurra, cai e '
          'briga por espaço; a rua vira um tumulto impossível de '
          'atravessar.',
    ),
    // 8
    EventoUrbanoInfo(
      'Colapso',
      'uma ponte de madeira cede com o peso do povo. Há gente na água e '
          'gente pendurada nas beiradas. A passagem só volta depois do '
          'conserto.',
    ),
    // 9
    EventoUrbanoInfo(
      'Proclamação',
      'um arauto lê os decretos do rei no alto de uma escadaria. A '
          'multidão aplaude e vaia, e os guardas mantêm todos à distância.',
    ),
    // 10
    EventoUrbanoInfo(
      'Explosão',
      'a oficina de um alquimista explode. Voam cacos de vidro e uma '
          'nuvem tóxica toma a rua; o povo corre e ninguém passa até a '
          'fumaça baixar.',
    ),
    // 11
    EventoUrbanoInfo(
      'Briga',
      'marinheiros bêbados saem no braço e destroem [1d4 – 1. bancos de '
          'madeira | 2. mesas | 3. barris | 4. lampiões] no meio da rua. '
          'Juntam-se curiosos e guardas, e a passagem fica fechada '
          'enquanto durar a pancadaria.',
    ),
    // 12
    EventoUrbanoInfo(
      'Afogamento',
      'um menino cai num poço. O povo se junta em volta com cordas e '
          'gritos de instrução, e tudo para ao redor.',
    ),
    // 13
    EventoUrbanoInfo(
      'Execução',
      'soldados montam um cadafalso na praça e a multidão se espreme '
          'para ver. Não dá para seguir sem se meter ou esperar o fim.',
    ),
    // 14
    EventoUrbanoInfo(
      'Tempestade',
      'um temporal de vento arranca toldos e sacode tudo. O povo larga '
          'as coisas e corre para se abrigar; a rua se enche de lama e '
          'entulho.',
    ),
    // 15
    EventoUrbanoInfo(
      'Cavalgada',
      'nobres a cavalo cruzam a rua a galope com seus escudeiros, '
          'levando [1d4 – 1. lanças | 2. estandartes | 3. cofres | 4. '
          'peças de armadura]. A rua fica fechada, e é perigoso ficar no '
          'caminho.',
    ),
    // 16
    EventoUrbanoInfo(
      'Avalanche',
      'carroças cheias tombam numa ladeira e espalham a carga. Uns '
          'correm para salvar a mercadoria, outros para roubá-la. Ninguém '
          'passa até tudo ser recolhido.',
    ),
    // 17
    EventoUrbanoInfo(
      'Enforcamento',
      'um condenado sobe à forca na praça, entre gritos, rezas e '
          'insultos. Os guardas fecham o caminho até o fim.',
    ),
    // 18
    EventoUrbanoInfo(
      'Cerco',
      'soldados fecham a entrada da cidade e revistam [1d4 – 1. cargas | '
          '2. carruagens | 3. bagagens | 4. animais]. As filas são enormes '
          'e tudo anda devagar.',
    ),
    // 19
    EventoUrbanoInfo(
      'Colisão',
      'duas carroças batem de frente e espalham feno e destroços. Bichos '
          'e gente gritam; a rua trava.',
    ),
    // 20
    EventoUrbanoInfo(
      'Inundação',
      'um canal se rompe e a parte baixa da rua alaga de repente. O povo '
          'foge com o que consegue carregar, surgem barcos improvisados, e '
          'o caminho fica debaixo d\'água até baixar.',
    ),
  ],
);

/// Eventos Urbanos — Crime (1d20), Guia Urbano pp. 64–65.
final eventosCrime = TabelaUrbana<EventoUrbanoInfo>.sequencial(
  nome: 'Eventos Urbanos (Crime)',
  pagina: 64,
  dado: '1d20',
  valores: const [
    // 1
    EventoUrbanoInfo(
      'Assalto',
      'quatro bandidos armados fecham a rua e exigem dinheiro e '
          'pertences. Dois estão de faca na mão; os outros vigiam se vem '
          'guarda.',
    ),
    // 2
    EventoUrbanoInfo(
      'Emboscada',
      'seis bandidos saem das sombras e cercam o grupo, de espada curta '
          'e corrente na mão. Um deles é um bandido campeão, que berra '
          'ameaças para inflamar os comparsas.',
    ),
    // 3
    EventoUrbanoInfo(
      'Golpe',
      'três bandidos maltrapilhos oferecem mercadoria que dizem ser rara '
          'para enganar os incautos. Um conversa e os outros dois sondam '
          'as bolsas, prontos para fugir se aparecer guarda.',
    ),
    // 4
    EventoUrbanoInfo(
      'Sequestro',
      'cinco bandidos enfiam um mercador amordaçado numa carroça '
          'fechada. Um bandido campeão comanda e ameaça quem se meter.',
    ),
    // 5
    EventoUrbanoInfo(
      'Extorsão',
      'dois bandidos fortes cobram proteção na porta de uma taverna, '
          'batendo o porrete na palma da mão para assustar quem entra ou '
          'sai.',
    ),
    // 6
    EventoUrbanoInfo(
      'Espancamento',
      'num beco escuro, dois bandidos chutam um jovem nobre e exigem '
          'suas joias e anéis. Ele grita por socorro.',
    ),
    // 7
    EventoUrbanoInfo(
      'Assassinato',
      'seis bandidos rodeiam uma vítima no chão. Um bandido campeão a '
          'golpeia; os demais afastam os curiosos e apagam rastros. O '
          'sangue nas pedras chama atenção.',
    ),
    // 8
    EventoUrbanoInfo(
      'Saques',
      'quatro bandidos aproveitam uma confusão no mercado para saquear '
          'as bancas. Fogem com sacos de moedas, frutas ou tecidos, '
          'derrubando quem estiver no caminho.',
    ),
    // 9
    EventoUrbanoInfo(
      'Vingança',
      'oito bandidos armados chegam procurando alguém. Um bandido '
          'campeão vai à frente e um bandido líder escolhe, sem pressa, '
          'quem morre a seguir.',
    ),
    // 10
    EventoUrbanoInfo(
      'Armadilha',
      'três bandidos fingem estar caídos e feridos. Quem chega para '
          'ajudar vê comparsas saírem das sombras com lâminas '
          'enferrujadas, cobrando tudo de valor.',
    ),
    // 11
    EventoUrbanoInfo(
      'Dupla Face',
      'cinco bandidos vestidos de guarda real param quem passa e cobram '
          'multas inventadas. Um bandido campeão comanda a farsa e ameaça '
          'prender quem não pagar.',
    ),
    // 12
    EventoUrbanoInfo(
      'Túneis',
      'quatro bandidos saem de um bueiro com sacos pesados. Tampam a '
          'entrada às pressas e somem no esgoto ao menor sinal de perigo.',
    ),
    // 13
    EventoUrbanoInfo(
      'Roubo',
      'sete bandidos atacam uma carruagem, jogam os passageiros no chão '
          'e levam as bolsas. Um bandido campeão apressa os outros e manda '
          'bater em quem reagir.',
    ),
    // 14
    EventoUrbanoInfo(
      'Fuga',
      'três bandidos fogem de um roubo que deu errado, com guardas no '
          'encalço. Jogam moedas para trás para segurar o povo que tenta '
          'pegá-los.',
    ),
    // 15
    EventoUrbanoInfo(
      'Chantagem',
      'dois bandidos encurralam um escriba e ameaçam revelar seus '
          'segredos. Querem uma bolsa de moedas para ficar calados.',
    ),
    // 16
    EventoUrbanoInfo(
      'Emboscada',
      'oito bandidos saem dos becos e fecham a rua dos dois lados. Um '
          'bandido campeão berra ameaças e o bandido líder, de machado em '
          'punho, manda todos se renderem.',
    ),
    // 17
    EventoUrbanoInfo(
      'Mercado Negro',
      'sete bandidos vendem mercadoria proibida num beco escuro. O '
          'bandido campeão cobra caro; os outros ficam de mão na espada, '
          'prontos para quem chegar sem ser chamado.',
    ),
    // 18
    EventoUrbanoInfo(
      'Massacre',
      'oito bandidos invadem uma taverna cheia. O bandido campeão vira '
          'as mesas e o bandido líder manda matar. É pânico entre os '
          'fregueses.',
    ),
    // 19
    EventoUrbanoInfo(
      'Cerco',
      'quatro bandidos fazem reféns num armazém e gritam exigências, '
          'ameaçando matar inocentes se não forem atendidos. A rua inteira '
          'prende a respiração.',
    ),
    // 20
    EventoUrbanoInfo(
      'Interceptação',
      'seis bandidos detêm uma caravana. O bandido campeão trepa na '
          'carroça da frente e quer a carga inteira, com as lâminas '
          'apontadas.',
    ),
  ],
);

/// Eventos Urbanos — Estranho (1d20), Guia Urbano pp. 65–66.
final eventosEstranho = TabelaUrbana<EventoUrbanoInfo>.sequencial(
  nome: 'Eventos Urbanos (Estranho)',
  pagina: 65,
  dado: '1d20',
  valores: const [
    // 1
    EventoUrbanoInfo(
      'Névoa',
      'uma névoa densa cobre só uma rua, abafando fachadas e sons. Quem '
          'entra some por um instante e volta desorientado, como se '
          'tivesse andado em círculos.',
    ),
    // 2
    EventoUrbanoInfo(
      'Sussurros',
      'vozes ecoam nas paredes de pedra. Quem passa ouve o próprio nome, '
          'mas não há ninguém perto. O vento parece trazer segredos '
          'antigos.',
    ),
    // 3
    EventoUrbanoInfo(
      'Reflexo',
      'no vidro de uma janela, figuras que não existem andam ao lado dos '
          'personagens. Algumas parecem presas e batem no vidro, sem som, '
          'pedindo socorro.',
    ),
    // 4
    EventoUrbanoInfo(
      'Estátua',
      'a estátua de um santo na praça chora sangue. Uns se ajoelham para '
          'rezar; outros gritam que a desgraça está chegando.',
    ),
    // 5
    EventoUrbanoInfo(
      'Campainha',
      'na madrugada, um sino toca sozinho num campanário vazio. O som '
          'corre as ruas e ninguém consegue dormir.',
    ),
    // 6
    EventoUrbanoInfo(
      'Sombras',
      'as sombras se esticam sozinhas e andam para o lado contrário das '
          'pessoas. Uma delas para e encara quem ousar olhar de volta.',
    ),
    // 7
    EventoUrbanoInfo(
      'Pregão',
      'um arauto aparece proclamando as leis de um rei que morreu faz '
          'cem anos. Some ao dobrar a esquina; só a voz continua ecoando.',
    ),
    // 8
    EventoUrbanoInfo(
      'Perfume',
      'a rua se enche de um cheiro forte de flores, sem jardim, vendedor '
          'ou perfume por perto. O doce logo enjoa.',
    ),
    // 9
    EventoUrbanoInfo(
      'Mão',
      'uma mão de esqueleto brota entre as pedras e tenta agarrar o pé '
          'de quem passa. Logo se recolhe sem deixar sinal.',
    ),
    // 10
    EventoUrbanoInfo(
      'Chuva',
      'chove só em cima de um personagem, e a chuva o acompanha rua '
          'afora. Quando ele sai dali, a roupa está seca.',
    ),
    // 11
    EventoUrbanoInfo(
      'Criança',
      'uma criança descalça passa correndo e rindo. Se alguém a segue, '
          'ela atravessa uma porta trancada e desaparece.',
    ),
    // 12
    EventoUrbanoInfo(
      'Ecos',
      'os passos do grupo seguem ecoando depois que todos param. Soam '
          'mais pesados e em maior número do que deviam.',
    ),
    // 13
    EventoUrbanoInfo(
      'Janela',
      'de uma casa abandonada, rostos pálidos espiam pelas janelas. '
          'Aberta a porta, lá dentro não há móveis, escada nem segundo '
          'andar.',
    ),
    // 14
    EventoUrbanoInfo(
      'Choro',
      'um choro de criança vem de um beco. Lá só há uma boneca suja e '
          'rasgada, cujos olhos de vidro parecem seguir quem a pega.',
    ),
    // 15
    EventoUrbanoInfo(
      'Sangue',
      'surgem manchas de sangue fresco nas pedras da calçada, sem corpo '
          'nem pegadas. Pouco depois somem sem deixar marca.',
    ),
    // 16
    EventoUrbanoInfo(
      'Corvo',
      'um corvo enorme pousa numa estátua e diz frases enigmáticas com '
          'voz de gente. Depois voa e deixa penas que queimam quem as '
          'toca.',
    ),
    // 17
    EventoUrbanoInfo(
      'Toque',
      'um personagem sente a mão de alguém no ombro. Ao se virar, não vê '
          'ninguém, mas surgem hematomas em forma de dedos.',
    ),
    // 18
    EventoUrbanoInfo(
      'Pregador',
      'um velho pregador anuncia o fim do mundo e descreve o que vai '
          'acontecer com detalhes precisos demais. Depois some na '
          'multidão.',
    ),
    // 19
    EventoUrbanoInfo(
      'Galo',
      'ao cair da noite, um galo canta várias vezes, cada vez num canto '
          'da cidade. Ninguém acha o bicho; os moradores dizem que é sinal '
          'de morte.',
    ),
    // 20
    EventoUrbanoInfo(
      'Lanterna',
      'uma lanterna flutua sozinha, como se alguém invisível a '
          'carregasse. Ilumina o caminho, mas o caminho sempre acaba num '
          'lugar vazio ou num beco fechado.',
    ),
  ],
);

/// Eventos Noturnos de crime (1d20 modificado pelo Status), Guia Urbano
/// p. 66 (regra) e pp. 67–68 (lista de 1 a 40). Com os modificadores da
/// p. 66 o resultado vai de −9 (Status 5) a 40 (Status 1): a lista cobre
/// todos os resultados de 1 para cima.
final eventosNoturnos = TabelaUrbana<EventoUrbanoInfo>.sequencial(
  nome: 'Eventos Noturnos',
  pagina: 67,
  dado: '1d20 (modificado pelo Status)',
  valores: const [
    // 1
    EventoUrbanoInfo(
      'Seita',
      'encapuzados fazem um ritual num belo jardim particular, cantando '
          'sobre sangue e vida eterna.',
    ),
    // 2
    EventoUrbanoInfo(
      'Suborno',
      'um mercador passa uma bolsa de moedas a um magistrado, e os dois '
          'somem juntos numa liteira fechada.',
    ),
    // 3
    EventoUrbanoInfo(
      'Vigia',
      'dois cavaleiros da guarda escoltam um preso encapuzado e mandam a '
          'rua ficar calada. Reinicie um novo trajeto.',
    ),
    // 4
    EventoUrbanoInfo(
      'Contrabando',
      'criados descarregam numa mansão [1d4 – 1. caixotes de jade | 2. '
          'barris de vinho com veneno | 3. sacos de especiarias proibidas '
          '| 4. baús de armas], e guardas particulares não deixam ninguém '
          'passar. Reinicie um novo trajeto.',
    ),
    // 5
    EventoUrbanoInfo(
      'Sussurros',
      'cortesãs caras trocam cochichos sobre papéis roubados capazes de '
          'arruinar famílias inteiras.',
    ),
    // 6
    EventoUrbanoInfo(
      'Extorsão',
      'quatro criminosos cobram dinheiro de comerciantes ricos, sob o '
          'olhar de um bandido campeão.',
    ),
    // 7
    EventoUrbanoInfo(
      'Corrupção',
      'dois oficiais da guarda aceitam [1d4 – 1. um saco de sal | 2. '
          'jarras de azeite | 3. um baú de sedas | 4. moedas de ouro] para '
          'fazer vista grossa a crimes.',
    ),
    // 8
    EventoUrbanoInfo(
      'Ameaça',
      'cinco bandidos correm atrás de um mercador endividado. Um bandido '
          'campeão parece chefiar o bando.',
    ),
    // 9
    EventoUrbanoInfo(
      'Reunião',
      'gente de manto e máscara desce de carruagens e entra num prédio '
          'grande, discreto e sem janelas.',
    ),
    // 10
    EventoUrbanoInfo(
      'Fogo',
      'o fogo toma uma loja de [1d4 – 1. panos | 2. especiarias | 3. '
          'obras de arte | 4. antiguidades], e os criados tentam salvar o '
          'estoque. Reinicie um novo trajeto.',
    ),
    // 11
    EventoUrbanoInfo(
      'Emboscada',
      'seis bandidos armados esperam escondidos num beco escuro, '
          'chefiados por um campeão.',
    ),
    // 12
    EventoUrbanoInfo(
      'Traição',
      'um guarda paga dois criminosos para darem cabo de seus rivais, à '
          'vista de quem estiver olhando.',
    ),
    // 13
    EventoUrbanoInfo(
      'Necromante',
      'num beco, um mago murmura palavras e ossos se mexem sozinhos à '
          'sua frente.',
    ),
    // 14
    EventoUrbanoInfo(
      'Assalto',
      'quatro bandidos tentam roubar uma carroça carregada.',
    ),
    // 15
    EventoUrbanoInfo(
      'Falsários',
      'três homens cunham moedas falsas numa oficina improvisada.',
    ),
    // 16
    EventoUrbanoInfo(
      'Luta',
      'cinco bandidos, entre eles um campeão, brigam entre si pelo '
          'território.',
    ),
    // 17
    EventoUrbanoInfo(
      'Rastro',
      'uma trilha de sangue leva a uma porta trancada no fundo de um '
          'beco.',
    ),
    // 18
    EventoUrbanoInfo(
      'Mercado',
      'traficantes vendem caro [1d4 – 1. ervas que dão visões | 2. óleos '
          'enfeitiçados | 3. poções falsas | 4. sangue de bicho].',
    ),
    // 19
    EventoUrbanoInfo(
      'Briga',
      'oito bandidos, com um campeão e um líder, caem sobre rivais numa '
          'praça. Reinicie um novo trajeto.',
    ),
    // 20
    EventoUrbanoInfo(
      'Feitiço',
      'runas acesas brilham no muro de uma casa abandonada.',
    ),
    // 21
    EventoUrbanoInfo(
      'Sequestro',
      'três mascarados forçam uma moça que vive na rua a entrar numa '
          'liteira.',
    ),
    // 22
    EventoUrbanoInfo(
      'Assalto',
      'seis bandidos rodeiam uns viajantes; um campeão aponta o arco na '
          'cabeça de um deles.',
    ),
    // 23
    EventoUrbanoInfo(
      'Tráfico',
      'carroças descarregam [1d4 – 1. óleo batizado | 2. vinho ruim | 3. '
          'peles roubadas | 4. ferro de contrabando]. Reinicie um novo '
          'trajeto.',
    ),
    // 24
    EventoUrbanoInfo(
      'Extorsão',
      'dois bandidos cobram uma dívida de uma família apavorada.',
    ),
    // 25
    EventoUrbanoInfo(
      'Incêndio',
      'criminosos põem fogo numa taverna e o caos toma conta. Reinicie '
          'um novo trajeto.',
    ),
    // 26 (p. 68)
    EventoUrbanoInfo(
      'Corpo',
      'um morto boia numa fonte, com o pescoço marcado de corda e a água '
          'tingida de sangue.',
    ),
    // 27
    EventoUrbanoInfo(
      'Escravo',
      'uma criança esfarrapada aparece correndo e pede socorro: diz que '
          'um mercador a mantinha como escrava.',
    ),
    // 28
    EventoUrbanoInfo(
      'Execução',
      'três criminosos enforcam um traidor num poste.',
    ),
    // 29
    EventoUrbanoInfo(
      'Execução',
      'três mascarados enforcam um rival em silêncio, numa praça vazia à '
          'luz de tochas.',
    ),
    // 30
    EventoUrbanoInfo(
      'Morte',
      'numa carroça há um corpo esquartejado e podre. As moscas tomam '
          'tudo e o fedor é quase insuportável. Ninguém sabe de quem é a '
          'carroça.',
    ),
    // 31
    EventoUrbanoInfo(
      'Massacre',
      'doze mortos de duas famílias largados num beco estreito, todos '
          'assassinados com crueldade, inclusive oito crianças.',
    ),
    // 32
    EventoUrbanoInfo(
      'Mercado',
      'uma barraca escondida oferece [1d4 – 1. ossos de cabra | 2. '
          'tripas de galinha | 3. sangue talhado | 4. cabeças de peixe], e '
          'gente esfarrapada faz fila para comprar comida.',
    ),
    // 33
    EventoUrbanoInfo(
      'Tributo',
      'seis bandidos armados recolhem moedas dos moradores; quem comanda '
          'é um campeão.',
    ),
    // 34
    EventoUrbanoInfo(
      'Ruína',
      'casas caídas fecham o beco. Crianças reviram o entulho catando '
          'moedas e ferro velho que possam vender. Reinicie um novo '
          'trajeto.',
    ),
    // 35
    EventoUrbanoInfo(
      'Fome',
      'dezenas de famintos brigam em volta de um caldeirão já vazio '
          'pelos restos de sopa. Alguns desmaiam; outros lambem o fundo da '
          'panela.',
    ),
    // 36
    EventoUrbanoInfo(
      'Parto',
      'num beco imundo, uma jovem mendiga grita agachada, coberta de '
          'sangue. Está dando à luz.',
    ),
    // 37
    EventoUrbanoInfo(
      'Execução',
      'seis bandidos surram e queimam vivo um traidor na praça, sem que '
          'ninguém ligue.',
    ),
    // 38
    EventoUrbanoInfo(
      'Restos',
      'cães magros brigam por [1d4 – 1. ossada de cavalo | 2. pão '
          'bolorento | 3. couro velho | 4. ratos mortos] largados no chão, '
          'e moradores famintos tentam espantá-los para comer.',
    ),
    // 39
    EventoUrbanoInfo(
      'Doença',
      'doentes que tossem sangue foram largados no meio da rua, alguns '
          'deitados em mantas imundas. O ar fede a febre e podridão.',
    ),
    // 40
    EventoUrbanoInfo(
      'Desespero',
      'uma mãe pede moedas para comprar pão, com três crianças chorando '
          'agarradas à saia. Ninguém ajuda.',
    ),
  ],
);

/// Listas de 1d20 de cada tipo de evento diurno, Guia Urbano pp. 60–66.
final Map<String, TabelaUrbana<EventoUrbanoInfo>> listasEventosDiurnos = {
  'Cotidiano': eventosCotidiano,
  'Pessoas': eventosPessoas,
  'Drama': eventosDrama,
  'Crime': eventosCrime,
  'Estranho': eventosEstranho,
};
