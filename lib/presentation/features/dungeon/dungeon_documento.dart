import '../../../constants/image_path.dart';
import '../../../models/documento.dart';
import '../../../models/dungeon.dart';
import '../../../models/room.dart';

/// Masmorra em forma de documento, para salvar e exportar.
Documento dungeonParaDocumento(Dungeon d) => Documento(
  titulo: d.type,
  subtitulo: [d.objective, d.location]
      .where((s) => s.trim().isNotEmpty)
      .join(', '),
  blocos: [
    Bloco(
      'A masmorra',
      campos: campos({
        'Construída por': d.builderOrInhabitant,
        'Estado': d.status,
        'Objetivo': d.objective,
        'Localização': d.location,
        'Entrada': d.entry,
        'Salas': '${d.roomsCount}',
        'Ocupante': d.occupant1,
        'Segundo ocupante': d.occupant2,
        'Líder': d.leader,
        'Rumor': d.rumor1,
      }),
    ),
    for (final s in d.rooms) salaParaBloco(s),
  ],
);

Bloco salaParaBloco(Room s) => Bloco(
  'Sala ${s.index}: ${s.type}',
  campos: campos({
    'Ar': s.air,
    'Cheiro': s.smell,
    'Som': s.sound,
    'Detalhe': s.roomCommon,
    'Sala especial': s.roomSpecial,
    'Detalhe especial': s.roomSpecial2,
    'Item': s.item,
    'Item especial': s.specialItem,
    'Monstros': [s.monster1, s.monster2]
        .where((m) => m.trim().isNotEmpty)
        .join(', '),
    'Armadilha': s.trap,
    'Armadilha especial': s.specialTrap,
    'Tesouro': s.treasure,
    'Tesouro especial': s.specialTreasure,
    'Item mágico': s.magicItem,
  }),
);

/// Vinheta que combina com o tipo da sala.
String vinhetaDaSala(Room s) {
  final tipo = s.type.toLowerCase();
  if (tipo.contains('armadilha')) return Ilustracoes.salaArmadilha;
  if (tipo.contains('encontro') || tipo.contains('monstro')) {
    return Ilustracoes.salaCovil;
  }
  final tesouro = '${s.treasure} ${s.specialTreasure} ${s.magicItem}'
      .toLowerCase();
  if (tesouro.trim().isNotEmpty && !tesouro.contains('nenhum')) {
    return Ilustracoes.salaTesouro;
  }
  return Ilustracoes.salaVazia;
}

/// Texto das armadilhas da Tabela 9.2, mostrado como nota.
String? descricaoArmadilha(String nome) =>
    nome.trim().isEmpty ? null : _armadilhas[nome.trim()];

const Map<String, String> _armadilhas = {
    'Alarme':
        'Dispara sinetas escondidas e amarradas com cordões por toda a extensão da sala, alertando a todos num raio de 50 metros e impedindo que todos nesta área sejam surpreendidos pelos personagens.',
    'Bloco que Cai': 'Do teto da masmorra. Causa 1d10 de dano aos atingidos.',
    'Dardos Envenenados':
        '1d6 dardos são expelidos por buracos nas paredes e causam 1d4 pontos de dano cada. Você determina o efeito do veneno.',
    'Desmoronamento':
        'De pedras soltas causou a interrupção do caminho atual. Ou os jogadores decidem remover todas as pedras do caminho (levando 3d6+10 turnos) ou simplesmente dão meia volta e tentam outro caminho para explorar.',
    'Fosso':
        'É um buraco no chão que se abre revelando a armadilha, formada por estacas afiadas causando 2d6 de dano a todos que caírem dentro do fosso. Há 1-2 chances em 1d6 de não haver estacas, e sim uma passagem levando quem caiu a um nível inferior da masmorra.',
    'Guilhotina Oculta':
        'Corta com uma rápida lâmina escondida. Causa 1d8 pontos de dano.',
    'Poço de Água':
        'Suspeita no centro da sala, jorrando inexplicavelmente. Pode ser desde uma fonte inofensiva de água potável a até mesmo água profana, benta ou envenenada.',
    'Porta Secreta':
        'Escondida em algum ponto da sala. Só revele este resultado caso algum personagem descubra a existência da porta. Caso contrário, aja como se a sala estivesse vazia.',
    'Portal Dimensional':
        'Pode levar os personagens para outras salas aleatórias da mesma masmorra, acabando de vez com os planos de mapear corretamente o ambiente.',
    'Spray Ácido':
        'Atinge todos até 6 m da armadilha. Causa 1d4 de dano ácido aos atingidos.',
    'Teto Retrátil':
        'Faz o teto da sala descer até esmagar todos dentro da mesma. Um Desarmar Armadilhas precisa ser realizado por um Ladrão ou todos morrerão em até 1d8 turnos.',
};
