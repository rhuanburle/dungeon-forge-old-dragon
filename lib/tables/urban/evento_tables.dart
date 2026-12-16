// tables/urban/evento_tables.dart
//
// Eventos Urbanos do OD2 Guia de Campanha Urbana (pp. 58–68).
//
// Os textos são mantidos como impressos, inclusive os colchetes de
// variação no formato "[1d4 – 1. caixa | 2. saco | ...]"; o serviço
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

/// Eventos Noturnos: "um evento noturno possui 1–4 chances em 1d6 de ser
/// um evento ligado ao crime", Guia Urbano p. 66.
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
      'um grupo de estivadores tenta transportar [1d4 – 1. caixa | 2. '
          'saco | 3. estátua | 4. barril] pela rua estreita. Eles discutem '
          'alto sobre o destino da carga, atrapalhando quem passa. Reinicie '
          'um novo trajeto.',
    ),
    // 2
    EventoUrbanoInfo(
      'Padeiro',
      'o padeiro da rua aparece vendendo [1d4 – 1. pão fresco | 2. rosca '
          'dura | 3. torta barata | 4. pão embolorado]. O cheiro pode atrair '
          'personagens famintos ou causar nojo imediato.',
    ),
    // 3
    EventoUrbanoInfo(
      'Pregoeiro',
      'um arauto anuncia novidades: [1d4 – 1. impostos novos | 2. chegada '
          'de navios | 3. execução pública | 4. decreto real]. A multidão '
          'reage de maneira variada, entre aplausos, bocejos e reclamações.',
    ),
    // 4
    EventoUrbanoInfo(
      'Músicos',
      'artistas de rua tocam [1d4 – 1. alaúdes | 2. gaitas | 3. tambores '
          '| 4. rabecas]. Suas músicas animam alguns transeuntes, mas outros '
          'atiram moedas apenas para que parem logo.',
    ),
    // 5
    EventoUrbanoInfo(
      'Discussão',
      'dois homens discutem acaloradamente sobre [1d4 – 1. dívida de jogo '
          '| 2. peixe estragado | 3. honra da família | 4. espaço na feira]. '
          'A tensão ameaça virar pancadaria, atraindo transeuntes curiosos.',
    ),
    // 6
    EventoUrbanoInfo(
      'Penico',
      'alguém despeja um penico pela janela, e [1d4 – 1. um personagem | '
          '2. um nobre | 3. um guarda | 4. ninguém] é atingido pela '
          'imundície, causando gargalhadas ou indignação na rua.',
    ),
    // 7
    EventoUrbanoInfo(
      'Procissão',
      'uma procissão religiosa avança lentamente com cânticos. Carregam '
          '[1d4 – 1. relíquia sagrada | 2. símbolo divino | 3. andor pesado | '
          '4. estátua santa]. O cortejo bloqueia todo o trânsito da rua. '
          'Reinicie um novo trajeto.',
    ),
    // 8
    EventoUrbanoInfo(
      'Gado',
      'um boi enfurecido escapa de um curral e corre entre os passantes. '
          '[1d4 – 1. uma carroça | 2. uma banca | 3. um guarda | 4. um '
          'personagem] pode ser derrubado no caos. Reinicie um novo trajeto.',
    ),
    // 9
    EventoUrbanoInfo(
      'Tropeço',
      'um bêbado tropeça em [1d4 – 1. pedra solta | 2. cão vira-lata | 3. '
          'poça imunda | 4. corda no chão]. Ele cai no meio da rua, rindo '
          'alto, impedindo a passagem. Reinicie um novo trajeto.',
    ),
    // 10
    EventoUrbanoInfo(
      'Gritos',
      'crianças correm, gritando e rindo, carregando [1d4 – 1. pedaço de '
          'pano | 2. gato assustado | 3. boneco de palha | 4. coroa de '
          'flores]. Brincam no meio da rua, atrapalhando o trânsito de '
          'pessoas. Reinicie um novo trajeto.',
    ),
    // 11
    EventoUrbanoInfo(
      'Cortejo',
      'um funeral atravessa a rua, seguido por choros e lamentos. O '
          'caixão está mal pregado, deixando à mostra parte do cadáver. O '
          'cheiro causa desconforto em todos que se aproximam.',
    ),
    // 12
    EventoUrbanoInfo(
      'Fogão',
      'uma cozinha improvisada explode em fumaça. [1d4 – 1. peixe '
          'queimado | 2. sopa derramada | 3. gordura fervente | 4. vinho em '
          'chamas] espalha-se pela rua, obrigando transeuntes a recuar '
          'tossindo.',
    ),
    // 13
    EventoUrbanoInfo(
      'Mendigos',
      'um grupo de mendigos pede esmolas insistentemente. Um deles segura '
          '[1d4 – 1. perna amputada | 2. tigela quebrada | 3. cão faminto | '
          '4. estandarte improvisado]. As súplicas podem comover ou irritar.',
    ),
    // 14
    EventoUrbanoInfo(
      'Derrame',
      'uma carroça de legumes perde parte da carga. [1d4 – 1. nabos | 2. '
          'maçãs | 3. tomates | 4. batatas] rolam pelo chão, fazendo '
          'personagens tropeçarem se não prestarem atenção.',
    ),
    // 15
    EventoUrbanoInfo(
      'Sermão',
      'um pregador grita sobre o fim dos tempos. Ele anuncia pragas, fome '
          'e guerra, atraindo [1d4 – 1. fiéis | 2. zombadores | 3. guardas '
          'irritados | 4. bêbados debochados]. A cena é caótica.',
    ),
    // 16
    EventoUrbanoInfo(
      'Coletores',
      'quatro guardas escoltam o xerife que faz a arrecadação de impostos '
          'na rua. A rua está cheia de pessoas protestando. Há muita confusão '
          'e a guarda se mostra atenta para evitar que o xerife seja atacado. '
          'Reinicie um novo trajeto.',
    ),
    // 17
    EventoUrbanoInfo(
      'Palco',
      'um pequeno palco improvisado atrai curiosos. [1d4 – 1. teatro '
          'cômico | 2. luta de cães | 3. duelo de espadas falsas | 4. '
          'exibição musical] diverte a multidão e distrai comerciantes.',
    ),
    // 18
    EventoUrbanoInfo(
      'Taverna',
      'as portas de uma taverna se abrem e [1d4 – 1. um bêbado | 2. um '
          'casal brigando | 3. um guarda ferido | 4. um artista bêbado] é '
          'jogado para fora, rolando pela rua.',
    ),
    // 19
    EventoUrbanoInfo(
      'Aplausos',
      'uma multidão aplaude um malabarista que joga facas no ar. Ele '
          'quase acerta [1d4 – 1. um nobre | 2. um cachorro | 3. um '
          'espectador | 4. um personagem], causando tensão súbita.',
    ),
    // 20
    EventoUrbanoInfo(
      'Sinos',
      'os sinos da torre soam fora de hora. Populares especulam [1d4 – 1. '
          'ataque iminente | 2. incêndio | 3. celebração antecipada | 4. '
          'engano do sineiro]. O alvoroço se espalha rapidamente. Reinicie um '
          'novo trajeto.',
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
      'insiste em vender aos personagens uma corda gasta que jura já ter '
          'servido em uma execução famosa. Ele segue o grupo por várias ruas, '
          'exaltando a durabilidade do item e pedindo moedas.',
    ),
    // 2
    EventoUrbanoInfo(
      'Beatrix da Fonte',
      'oferece aos aventureiros uma caneca de água fresca retirada da '
          'fonte central, mas insiste em contar longas histórias sobre cada '
          'viajante que já bebeu dela. A bebida é limpa, mas a conversa é '
          'interminável.',
    ),
    // 3
    EventoUrbanoInfo(
      'Godofredo das Sardas',
      'um jovem cheio de sardas tenta acompanhar os personagens, pedindo '
          'que descrevam suas armas e feitos heroicos. Ele faz perguntas '
          'incessantes, com brilho infantil nos olhos, sem perceber o '
          'incômodo que causa.',
    ),
    // 4
    EventoUrbanoInfo(
      'Ysabel, a Bondosa',
      'surge carregando uma cesta de pães recém-assados e insiste que os '
          'heróis aceitem um pedaço. Junto, vem sua benção em nome de santos '
          'locais, demorando-se em sinais, rezas, simpatias e votos de '
          'proteção.',
    ),
    // 5
    EventoUrbanoInfo(
      'Ruprecht da Lamparina',
      'um sujeito baixo acende sua lamparina e insiste em oferecer seu '
          'serviço de guia aos personagens em troca de poucas moedas. Ele '
          'fala sem parar sobre as sombras nas paredes das casas.',
    ),
    // 6
    EventoUrbanoInfo(
      'Hugo do Cajado',
      'um velho andarilho apoia-se em um cajado e pede ajuda para '
          'atravessar a rua, embora ande surpreendentemente bem. Após a '
          'travessia, insiste em contar parábolas intermináveis sobre santos, '
          'reis e batalhas antigas.',
    ),
    // 7
    EventoUrbanoInfo(
      'Clotilda das Rãs',
      'aparece com um balde cheio de rãs vivas e garante que cada uma '
          'traz sorte diferente. Ela tenta vender os animais aos heróis, '
          'abrindo a mão para mostrar o bicho que salta.',
    ),
    // 8
    EventoUrbanoInfo(
      'Baldric, o Ansioso',
      'um jovem magricela se aproxima perguntando se os personagens “são '
          'assassinos contratados para matá-lo”. Sua paranoia o leva a seguir '
          'o grupo de perto, implorando para que jurem não estar em sua '
          'perseguição.',
    ),
    // 9
    EventoUrbanoInfo(
      'Berengar dos Pregos',
      'um ferreiro coberto de fuligem tenta convencer os personagens a '
          'comprar punhados de pregos “perfeitos para atravessar armaduras”. '
          'Ele os segue pelo quarteirão, chacoalhando um saco metálico que '
          'faz um barulho estridente a cada passo.',
    ),
    // 10
    EventoUrbanoInfo(
      'Gertrud, a Fofoqueira',
      'uma idosa carregando cestos de roupas para lavar na fonte para o '
          'grupo e começa a relatar todos os escândalos da vizinhança. Ela '
          'insiste que os aventureiros precisam “saber das verdades” da '
          'cidade.',
    ),
    // 11
    EventoUrbanoInfo(
      'Kaspar do Dente Quebrado',
      'mercador de rua, com sorriso falho e bafo forte, tenta empurrar '
          'aos personagens pequenas relíquias de osso. Garante que foram '
          'arrancadas de santos, mártires ou bruxas condenadas. Pede '
          'pagamento imediato.',
    ),
    // 12
    EventoUrbanoInfo(
      'Isolda da Janela',
      'aparece gritando de uma sacada, perguntando se os heróis são os '
          '“campeões profetizados”. Sem esperar resposta, joga-lhes uma chave '
          'velha embrulhada em pano, insistindo que pertence a um tesouro '
          'escondido em algum porão.',
    ),
    // 13
    EventoUrbanoInfo(
      'Dietrich dos Mapas',
      'um vendedor ambulante abre um rolo de pergaminhos e tenta '
          'convencer o grupo de que desenhou o “mapa mais confiável da '
          'cidade”. O traço é confuso e cheio de manchas, mas ele jura '
          'precisão absoluta.',
    ),
    // 14
    EventoUrbanoInfo(
      'Sigismundo do Chapéu',
      'um homem com chapéu extravagante pede aos personagens para '
          'ajustá-lo na cabeça dele, alegando que “só um herói pode alinhar o '
          'destino”. Enquanto ajustam, ele conta histórias desconexas e pede '
          'moedas em seguida.',
    ),
    // 15
    EventoUrbanoInfo(
      'Brunhild da Voz Alta',
      'uma mulher corpulenta grita saudações exageradas aos personagens, '
          'atraindo olhares indesejados. Ela insiste em abraçá-los e rezar '
          'alto por sua proteção. Caso tentem se afastar, ela os segue por '
          'alguns metros, ainda abençoando.',
    ),
    // 16
    EventoUrbanoInfo(
      'Helena do Gato',
      'uma jovem segurando um gato gordo e preguiçoso insiste em que os '
          'heróis façam carinho no animal. Garante que “traz sorte contra '
          'espíritos ruins”. O gato mia alto e arranha quem tenta se afastar.',
    ),
    // 17
    EventoUrbanoInfo(
      'Engelbert das Canções',
      'um bêbado simpático agarra o braço de um dos personagens e começa '
          'a cantarolar, pedindo coro. Se não acompanham, ele se ofende, '
          'jurando que os heróis “desprezam as tradições do povo” e espalha '
          'rumores.',
    ),
    // 18
    EventoUrbanoInfo(
      'Frida da Tempestade',
      'uma andarilha excêntrica surge agitando panos coloridos, e promete '
          'prever o futuro dos heróis. Ela pede moedas ou favores íntimos em '
          'troca. Se rejeitada, ela lança maldições teatrais, assustando '
          'camponeses próximos e manchando a reputação do grupo.',
    ),
    // 19
    EventoUrbanoInfo(
      'Anselmo do Tambor',
      'um menino de rua com um tambor velho segue os personagens, '
          'batucando sem parar. Afirma que é “o ritmo da vitória deles”. '
          'Quanto mais pedem para que pare, mais alto ele toca, tornando-se '
          'insuportável.',
    ),
    // 20
    EventoUrbanoInfo(
      'Odelina da Pomba',
      'aparece segurando uma pomba branca e insiste que os heróis toquem '
          'a ave “para receber paz”. A ave caga nos ombros de quem a toca, e '
          'ela garante que é “sinal de sorte”.',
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
      'um prédio antigo cede, derrubando pedras e madeira sobre a rua. A '
          'multidão assustada grita e corre em pânico, enquanto poeira e '
          'entulho bloqueiam a passagem e dificultam qualquer avanço '
          'imediato.',
    ),
    // 2
    EventoUrbanoInfo(
      'Procissão',
      'uma longa marcha religiosa invade a via, carregando imagens e '
          'entoando cânticos solenes. Fiéis ajoelham-se, queimando incensos, '
          'e não permitem que ninguém atravesse o cortejo até que o ritual '
          'termine.',
    ),
    // 3
    EventoUrbanoInfo(
      'Incêndio',
      'chamas devoram uma construção próxima, espalhando uma fumaça '
          'sufocante. Baldes passam de mão em mão, enquanto vizinhos tentam '
          'controlar o fogo. Guardas afastam curiosos e impedem a travessia '
          'pela rua incendiada.',
    ),
    // 4
    EventoUrbanoInfo(
      'Desfile',
      'soldados marcham em fileiras fechadas, acompanhados por tambores '
          'ensurdecedores. Cavalos e estandartes ocupam toda a largura da '
          'rua, forçando todos a parar e aguardar o fim da demonstração '
          'militar.',
    ),
    // 5
    EventoUrbanoInfo(
      'Linchamento',
      'uma turba furiosa arrasta um acusado para o centro da rua, '
          'agredindo-o com pedras e paus. O ódio coletivo domina o ambiente e '
          'torna impossível passar despercebido em meio à violência.',
    ),
    // 6
    EventoUrbanoInfo(
      'Desmoronamento',
      'uma parede de construção rui inesperadamente, levantando poeira '
          'espessa e bloqueando parte da via. Trabalhadores gritam '
          'desesperados tentando salvar ferramentas e pertences soterrados em '
          'meio ao caos.',
    ),
    // 7
    EventoUrbanoInfo(
      'Pânico',
      'rumores de veneno no poço provocam correria desordenada. Pessoas '
          'se empurram, algumas caem, outras brigam por espaço. O medo '
          'coletivo transforma a rua em um campo de desespero intransponível.',
    ),
    // 8
    EventoUrbanoInfo(
      'Colapso',
      'a ponte de madeira range e quebra sob o peso da multidão. Pessoas '
          'caem na água e sobreviventes se agarram às bordas. O acesso fica '
          'destruído até que reparos sejam feitos.',
    ),
    // 9
    EventoUrbanoInfo(
      'Proclamação',
      'um arauto anuncia decretos do rei, reunindo uma multidão '
          'barulhenta. Gritos de aprovação e vaias ecoam, enquanto guardas '
          'mantêm todos afastados da escadaria onde ele lê os éditos reais.',
    ),
    // 10
    EventoUrbanoInfo(
      'Explosão',
      'um alquimista sofre acidente em sua oficina. Frascos quebram, '
          'vidros voam, e uma nuvem tóxica invade a rua. O caos gera correria '
          'imediata, bloqueando o trânsito até que a fumaça se dissipe.',
    ),
    // 11
    EventoUrbanoInfo(
      'Briga',
      'marinheiros embriagados iniciam confronto, quebrando [1d4 – 1. '
          'bancos | 2. mesas | 3. barris | 4. lâmpadas] em plena rua. O '
          'conflito atrai curiosos e policiais, mas fecha completamente a '
          'passagem durante a confusão.',
    ),
    // 12
    EventoUrbanoInfo(
      'Afogamento',
      'um garoto cai em um poço. Pessoas se aglomeram para socorrê-lo, '
          'jogando cordas e gritando instruções. O poço se torna o centro da '
          'atenção, interrompendo todo o movimento ao redor.',
    ),
    // 13
    EventoUrbanoInfo(
      'Execução',
      'no centro da praça, soldados erguem um patíbulo e uma multidão se '
          'acotovela para assistir. O espetáculo macabro domina a atenção, '
          'tornando impossível seguir adiante sem se envolver ou esperar o '
          'fim.',
    ),
    // 14
    EventoUrbanoInfo(
      'Tempestade',
      'chuva torrencial e ventos fortes arrancam toldos e balançam '
          'estruturas. As pessoas correm buscando abrigo, abandonando '
          'objetos. A rua vira um rio de lama e restos, forçando todos a '
          'recuar.',
    ),
    // 15
    EventoUrbanoInfo(
      'Cavalgada',
      'cavaleiros nobres atravessam a rua em alta velocidade, cercados '
          'por escudeiros. Suas montarias arrastam [1d4 – 1. lanças | 2. '
          'estandartes | 3. cofres | 4. armaduras], fechando a via por '
          'completo com pompa e risco.',
    ),
    // 16
    EventoUrbanoInfo(
      'Avalanche',
      'carroças abarrotadas tombam em descida íngreme, espalhando '
          'mercadorias pela rua. Pessoas correm para salvar os bens, outras '
          'para roubar. O caos físico impede qualquer travessia até tudo ser '
          'recolhido.',
    ),
    // 17
    EventoUrbanoInfo(
      'Enforcamento',
      'um condenado é levado à forca em praça pública. A multidão grita, '
          'alguns rezam, outros insultam. Guardas formam barreira '
          'intransponível até o fim da execução.',
    ),
    // 18
    EventoUrbanoInfo(
      'Cerco',
      'soldados bloqueiam a entrada da cidade, revistando [1d4 – 1. '
          'mercadorias | 2. carruagens | 3. mochilas | 4. animais]. A '
          'inspeção gera filas gigantescas e atrasa todo o movimento.',
    ),
    // 19
    EventoUrbanoInfo(
      'Colisão',
      'duas carroças se chocam violentamente, espalhando feno e '
          'destroços. Animais relincham, pessoas gritam, e o trânsito inteiro '
          'da rua fica travado.',
    ),
    // 20
    EventoUrbanoInfo(
      'Inundação',
      'a rua baixa é tomada por água repentina, vinda de canais rompidos. '
          'Pessoas correm, carregando pertences, enquanto barcos improvisados '
          'surgem. O caminho fica submerso até que a água recue.',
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
      'quatro bandidos armados bloqueiam a rua, exigindo dinheiro e '
          'pertences. Dois empunham facas, enquanto outros observam '
          'nervosamente os arredores para evitar guardas.',
    ),
    // 2
    EventoUrbanoInfo(
      'Emboscada',
      'seis bandidos saltam das sombras, cercando os personagens com '
          'correntes e espadas curtas. Um deles é um bandido campeão, que '
          'incentiva o grupo com gritos de intimidação.',
    ),
    // 3
    EventoUrbanoInfo(
      'Golpe',
      'três bandidos malvestidos oferecem mercadorias “raras”, tentando '
          'enganar viajantes desavisados. Enquanto um fala, os outros dois '
          'espiam bolsas e bolsas de moedas, prontos para fugir ao menor '
          'sinal de guarda.',
    ),
    // 4
    EventoUrbanoInfo(
      'Sequestro',
      'cinco bandidos arrastam um mercador amordaçado para dentro de uma '
          'carroça fechada. Um bandido campeão lidera a ação, gritando ordens '
          'e ameaçando quem ousar interferir.',
    ),
    // 5
    EventoUrbanoInfo(
      'Extorsão',
      'dois bandidos musculosos cobram “taxa de proteção” em frente a uma '
          'taverna. Batem com porretes nas mãos, intimidando clientes que '
          'tentam entrar ou sair do estabelecimento.',
    ),
    // 6
    EventoUrbanoInfo(
      'Espancamento',
      'dois bandidos atacam um jovem nobre em um beco escuro. Eles chutam '
          'e ameaçam, exigindo joias e anéis. O rapaz grita desesperadamente '
          'por socorro.',
    ),
    // 7
    EventoUrbanoInfo(
      'Assassinato',
      'seis bandidos cercam uma vítima caída. Um bandido campeão a '
          'golpeia enquanto os outros afastam curiosos e limpam rastros. O '
          'sangue escorre pelas pedras, atraindo atenção para a cena brutal.',
    ),
    // 8
    EventoUrbanoInfo(
      'Saques',
      'quatro bandidos aproveitam tumulto no mercado para roubar bancas. '
          'Cada um carrega sacos com moedas, frutas ou tecidos, empurrando e '
          'chutando quem atrapalhar sua fuga.',
    ),
    // 9
    EventoUrbanoInfo(
      'Vingança',
      'oito bandidos armados invadem a rua buscando um alvo específico. '
          'Um bandido campeão os lidera e um bandido líder dá as ordens '
          'finais, apontando friamente o próximo a ser abatido.',
    ),
    // 10
    EventoUrbanoInfo(
      'Armadilha',
      'três bandidos simulam estar feridos no chão. Quando alguém se '
          'aproxima para ajudar, os outros saltam das sombras, exibindo '
          'lâminas enferrujadas e exigindo tudo de valor.',
    ),
    // 11
    EventoUrbanoInfo(
      'Dupla Face',
      'cinco bandidos disfarçados de guardas reais param transeuntes, '
          'cobrando “multas” falsas. O bandido campeão sustenta a farsa, '
          'ameaçando prisão para quem recusar a chantagem.',
    ),
    // 12
    EventoUrbanoInfo(
      'Túneis',
      'quatro bandidos emergem dos esgotos carregando sacos pesados. Eles '
          'cobrem a entrada rapidamente, prontos para desaparecer na '
          'escuridão subterrânea ao menor sinal de perigo.',
    ),
    // 13
    EventoUrbanoInfo(
      'Roubo',
      'sete bandidos invadem uma carruagem, derrubando passageiros e '
          'saqueando bolsas. O bandido campeão grita ordens para acelerar, '
          'incentivando a violência contra quem resiste.',
    ),
    // 14
    EventoUrbanoInfo(
      'Fuga',
      'três bandidos correm desesperados após um roubo frustrado. Guardas '
          'perseguem de perto, e os ladrões arremessam moedas para atrasar a '
          'multidão que tenta capturá-los.',
    ),
    // 15
    EventoUrbanoInfo(
      'Chantagem',
      'dois bandidos encurralam um escriba, ameaçando expor segredos '
          'comprometedores. Eles gesticulam agressivamente, exigindo uma '
          'bolsa de moedas para manter o silêncio.',
    ),
    // 16
    EventoUrbanoInfo(
      'Emboscada',
      'oito bandidos surgem de becos laterais, encurralando a rua '
          'inteira. Um bandido campeão ruge ameaças, enquanto o bandido líder '
          'aponta seu machado, exigindo rendição imediata.',
    ),
    // 17
    EventoUrbanoInfo(
      'Mercado Negro',
      'sete bandidos vendem itens proibidos em uma viela escura. O '
          'bandido campeão negocia preços abusivos, enquanto os demais mantêm '
          'mãos sobre espadas, prontos para reagir a qualquer intruso.',
    ),
    // 18
    EventoUrbanoInfo(
      'Massacre',
      'oito bandidos invadem uma taverna lotada. O bandido campeão '
          'derruba mesas e o bandido líder dá a ordem de matar, espalhando '
          'caos e pavor entre clientes indefesos.',
    ),
    // 19
    EventoUrbanoInfo(
      'Cerco',
      'quatro bandidos mantêm reféns dentro de um armazém. Eles gritam '
          'exigindo várias coisas, ameaçando matar inocentes se não receberem '
          'o que pedem. A tensão domina a rua.',
    ),
    // 20
    EventoUrbanoInfo(
      'Interceptação',
      'seis bandidos bloqueiam uma caravana de mercadores. O bandido '
          'campeão sobe na primeira carroça e exige todo o carregamento sob a '
          'mira de lâminas afiadas.',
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
      'uma neblina espessa cobre apenas uma rua específica, obscurecendo '
          'fachadas e sons. Pessoas que entram somem por instantes, '
          'reaparecendo confusas, como se tivessem andado em círculos.',
    ),
    // 2
    EventoUrbanoInfo(
      'Sussurros',
      'vozes distantes ecoam pelas paredes de pedra. Passantes juram '
          'ouvir seus próprios nomes, mas não veem ninguém por perto. O vento '
          'parece carregar segredos esquecidos.',
    ),
    // 3
    EventoUrbanoInfo(
      'Reflexo',
      'o reflexo de uma janela mostra figuras inexistentes caminhando ao '
          'lado dos personagens. Algumas delas parecem estar presas, batendo '
          'silenciosamente no vidro por socorro.',
    ),
    // 4
    EventoUrbanoInfo(
      'Estátua',
      'uma estátua de santo na praça chora discretas lágrimas de sangue. '
          'Cidadãos ajoelham em oração, outros gritam presságios de desgraça '
          'iminente.',
    ),
    // 5
    EventoUrbanoInfo(
      'Campainha',
      'um sino distante toca sozinho na madrugada, sem ninguém no '
          'campanário. O som ecoa pelas ruas, perturbando moradores que não '
          'conseguem dormir.',
    ),
    // 6
    EventoUrbanoInfo(
      'Sombras',
      'sombras alongam-se sozinhas, movendo-se em direções contrárias às '
          'pessoas. Uma sombra, em especial, parece parar e observar '
          'fixamente quem se atrever a encarar.',
    ),
    // 7
    EventoUrbanoInfo(
      'Pregão',
      'um arauto surge na rua, gritando decretos de um rei morto há cem '
          'anos. Ele desaparece ao virar a esquina, deixando apenas o eco da '
          'própria voz.',
    ),
    // 8
    EventoUrbanoInfo(
      'Perfume',
      'um aroma forte de flores invade a rua, mas não há jardins, '
          'vendedores ou perfumes. O cheiro adocicado logo se torna enjoativo '
          'e nauseante.',
    ),
    // 9
    EventoUrbanoInfo(
      'Mão',
      'uma mão esquelética surge entre pedras da rua, tentando agarrar os '
          'pés de quem passa. Rapidamente se retrai, como se nunca tivesse '
          'existido.',
    ),
    // 10
    EventoUrbanoInfo(
      'Chuva',
      'começa a chover apenas sobre um personagem específico, '
          'acompanhando-o por toda a rua. Quando sai da área, ele percebe que '
          'está seco novamente, como se nada tivesse acontecido.',
    ),
    // 11
    EventoUrbanoInfo(
      'Criança',
      'uma criança descalça corre pela rua, rindo. Ao ser seguida, '
          'atravessa uma porta trancada sem esforço e some completamente.',
    ),
    // 12
    EventoUrbanoInfo(
      'Ecos',
      'os passos dos personagens continuam ecoando mesmo após pararem de '
          'andar. Os ecos soam mais pesados e numerosos do que deveriam.',
    ),
    // 13
    EventoUrbanoInfo(
      'Janela',
      'rostos pálidos observam por janelas de uma casa abandonada. Quando '
          'a porta é aberta, não há móveis, escadas ou sequer um andar '
          'superior.',
    ),
    // 14
    EventoUrbanoInfo(
      'Choro',
      'um choro infantil ecoa por um beco. Ao investigar, só se encontra '
          'uma boneca suja e rasgada, com olhos de vidro que parecem seguir '
          'quem a segura.',
    ),
    // 15
    EventoUrbanoInfo(
      'Sangue',
      'manchas frescas de sangue surgem misteriosamente em pedras da '
          'calçada. Não há corpos, nem pegadas. Pouco depois, as manchas '
          'desaparecem como se nunca tivessem existido.',
    ),
    // 16
    EventoUrbanoInfo(
      'Corvo',
      'um enorme corvo negro pousa sobre uma estátua e começa a falar '
          'frases enigmáticas em voz humana. Logo após, voa, deixando penas '
          'que queimam ao toque.',
    ),
    // 17
    EventoUrbanoInfo(
      'Toque',
      'alguém parece tocar o ombro de um personagem. Ao virar, não há '
          'ninguém. Porém, marcas de dedos surgem como hematomas.',
    ),
    // 18
    EventoUrbanoInfo(
      'Pregador',
      'um velho pregador anuncia a chegada do fim do mundo. Ele fala de '
          'eventos futuros com detalhes assustadoramente específicos e depois '
          'desaparece na multidão.',
    ),
    // 19
    EventoUrbanoInfo(
      'Galo',
      'ao anoitecer, um galo canta repetidas vezes em diferentes pontos '
          'da cidade. Ninguém encontra o animal, e moradores dizem ser um '
          'presságio de morte.',
    ),
    // 20
    EventoUrbanoInfo(
      'Lanterna',
      'uma lanterna vaga sozinha pelo ar, como se carregada por uma mão '
          'invisível. Ela ilumina o caminho à frente, mas sempre leva a '
          'lugares vazios ou becos sem saída.',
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
      'figuras encapuzadas realizam ritual em um lindo jardim privado, '
          'entoando cantos sobre sangue e imortalidade.',
    ),
    // 2
    EventoUrbanoInfo(
      'Suborno',
      'um magistrado aceita uma bolsa de moedas de um mercador. Ambos '
          'entram sorrateiros em uma liteira fechada.',
    ),
    // 3
    EventoUrbanoInfo(
      'Vigia',
      'dois cavaleiros da guarda exigem silêncio na rua enquanto '
          'transportam prisioneiro encapuzado. Reinicie um novo trajeto.',
    ),
    // 4
    EventoUrbanoInfo(
      'Contrabando',
      'criados descarregam [1d4 – 1. caixas de jade | 2. barris de vinho '
          'envenenado | 3. sacos de especiarias ilícitas | 4. baús de armas] '
          'em uma mansão. Guardas privados vigiam e impedem a passagem de '
          'todos. Reinicie um novo trajeto.',
    ),
    // 5
    EventoUrbanoInfo(
      'Sussurros',
      'cortesãs de luxo cochicham sobre documentos roubados que podem '
          'arruinar famílias inteiras.',
    ),
    // 6
    EventoUrbanoInfo(
      'Extorsão',
      'quatro criminosos exigem pagamentos de comerciantes ricos. Um '
          'bandido campeão supervisiona.',
    ),
    // 7
    EventoUrbanoInfo(
      'Corrupção',
      'dois oficiais da guarda recebem [1d4 – 1. sacos de sal | 2. jarros '
          'de azeite | 3. baús de seda | 4. moedas de ouro] como propina para '
          'ignorar crimes.',
    ),
    // 8
    EventoUrbanoInfo(
      'Ameaça',
      'cinco bandidos perseguem um mercador que deve dinheiro. Entre '
          'eles, há um bandido campeão que parece liderar o grupo.',
    ),
    // 9
    EventoUrbanoInfo(
      'Reunião',
      'pessoas vestidas com mantos descem de carruagens e entram em um '
          'enorme e discreto prédio sem janelas. Todos estão mascarados.',
    ),
    // 10
    EventoUrbanoInfo(
      'Fogo',
      'uma loja de [1d4 – 1. tecidos | 2. especiarias | 3. arte | 4. '
          'antiguidades] em chamas, com criados tentando salvar mercadorias. '
          'Reinicie um novo trajeto.',
    ),
    // 11
    EventoUrbanoInfo(
      'Emboscada',
      'seis bandidos armados aguardam escondidos em beco escuro. Um '
          'campeão lidera.',
    ),
    // 12
    EventoUrbanoInfo(
      'Traição',
      'um guarda suborna dois criminosos para eliminar rivais. A cena é '
          'clara a quem observa.',
    ),
    // 13
    EventoUrbanoInfo(
      'Necromante',
      'um mago sussurra fórmulas diante de ossos que se movem sozinhos em '
          'um beco.',
    ),
    // 14
    EventoUrbanoInfo(
      'Assalto',
      'quatro bandidos tentam tomar uma carroça com mercadorias.',
    ),
    // 15
    EventoUrbanoInfo(
      'Falsários',
      'três homens gravam moedas em uma oficina improvisada.',
    ),
    // 16
    EventoUrbanoInfo(
      'Luta',
      'cinco bandidos brigam entre si por território, com presença de um '
          'campeão.',
    ),
    // 17
    EventoUrbanoInfo(
      'Rastro',
      'manchas de sangue levam até uma porta em um beco trancado.',
    ),
    // 18
    EventoUrbanoInfo(
      'Mercado',
      'traficantes oferecem [1d4 – 1. ervas alucinógenas | 2. óleos '
          'enfeitiçados | 3. poções falsificadas | 4. sangue de animais] a '
          'preços altos.',
    ),
    // 19
    EventoUrbanoInfo(
      'Briga',
      'oito bandidos emboscam rivais em praça. Há um campeão e um líder '
          'presentes. Reinicie um novo trajeto.',
    ),
    // 20
    EventoUrbanoInfo(
      'Feitiço',
      'runas aparecem brilhando nas paredes de uma casa abandonada.',
    ),
    // 21
    EventoUrbanoInfo(
      'Sequestro',
      'três homens mascarados arrastam uma jovem moradora de rua para '
          'dentro de uma liteira.',
    ),
    // 22
    EventoUrbanoInfo(
      'Assalto',
      'seis bandidos cercam viajantes. Um campeão participa apontando seu '
          'arco para a cabeça de um dos viajantes.',
    ),
    // 23
    EventoUrbanoInfo(
      'Tráfico',
      'carroças descarregam [1d4 – 1. óleo adulterado | 2. vinho barato | '
          '3. pele roubada | 4. ferro contrabandeado]. Reinicie um novo '
          'trajeto.',
    ),
    // 24
    EventoUrbanoInfo(
      'Extorsão',
      'dois bandidos cobram dívidas de uma família assustada.',
    ),
    // 25
    EventoUrbanoInfo(
      'Incêndio',
      'criminosos ateiam fogo em taverna. O caos se instala! Reinicie um '
          'novo trajeto.',
    ),
    // 26 (p. 68)
    EventoUrbanoInfo(
      'Corpo',
      'um cadáver boia em uma fonte. Há marcas de corda no pescoço e muito '
          'sangue misturado à água.',
    ),
    // 27
    EventoUrbanoInfo(
      'Escravo',
      'uma criança maltrapilha surge correndo e pedindo ajuda. Ela disse '
          'que era mantida como escrava por um mercador.',
    ),
    // 28
    EventoUrbanoInfo(
      'Execução',
      'três criminosos matam um traidor enforcando-o em um poste.',
    ),
    // 29
    EventoUrbanoInfo(
      'Execução',
      'três homens mascarados enforcam silenciosamente um rival em uma '
          'praça vazia e iluminada por tochas.',
    ),
    // 30
    EventoUrbanoInfo(
      'Morte',
      'uma carroça guarda um corpo esquartejado e apodrecido. Moscas '
          'infestam o lugar e o cheiro beira o insuportável. Ninguém sabe '
          'quem é o condutor da carroça.',
    ),
    // 31
    EventoUrbanoInfo(
      'Massacre',
      'doze cadáveres de duas famílias estão jogados num pequeno beco. '
          'Todos foram mortos com crueldade, inclusive as oito crianças.',
    ),
    // 32
    EventoUrbanoInfo(
      'Mercado',
      'uma barraca clandestina vende [1d4 – 1. ossos de cabra | 2. vísceras '
          'de aves | 3. sangue coagulado | 4. cabeças de peixe]. Algumas '
          'pessoas maltrapilhas fazem fila para comprar alimentos.',
    ),
    // 33
    EventoUrbanoInfo(
      'Tributo',
      'moradores entregam moedas a seis bandidos armados. Um campeão lidera '
          'a coleta.',
    ),
    // 34
    EventoUrbanoInfo(
      'Ruína',
      'casas desmoronadas bloqueiam a viela. Crianças fuçam nos escombros à '
          'procura de moedas ou pedaços de ferro para vender. Reinicie um '
          'novo trajeto.',
    ),
    // 35
    EventoUrbanoInfo(
      'Fome',
      'dezenas de pessoas famintas se aglomeram em torno de um caldeirão '
          'vazio, brigando por restos de sopa. Alguns desmaiam no chão, '
          'outros tentam lamber o fundo do tacho.',
    ),
    // 36
    EventoUrbanoInfo(
      'Parto',
      'uma jovem mendiga grita de cócoras em um beco sujo. Ela está '
          'ensanguentada e parece estar parindo um filho.',
    ),
    // 37 (o livro não traz o ponto final; acrescentado)
    EventoUrbanoInfo(
      'Execução',
      'seis bandidos espancam e queimam um traidor vivo na praça. Ninguém '
          'parece se importar.',
    ),
    // 38
    EventoUrbanoInfo(
      'Restos',
      'cães esqueléticos disputam violentamente [1d4 – 1. ossos de cavalo | '
          '2. pedaços de pão mofado | 3. couro velho | 4. ratos mortos] '
          'deixados no chão. Moradores famintos tentam afastá-los para se '
          'alimentarem.',
    ),
    // 39
    EventoUrbanoInfo(
      'Doença',
      'um grupo de doentes tossindo sangue é abandonado no meio da rua, '
          'alguns caídos sobre mantas sujas e fétidas. O ar cheira a febre e '
          'podridão.',
    ),
    // 40
    EventoUrbanoInfo(
      'Desespero',
      'uma mãe implora por moedas para comprar pão, enquanto três crianças '
          'choram agarradas às suas roupas. Ninguém se oferece a ajudar.',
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
