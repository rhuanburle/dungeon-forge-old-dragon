import '../utils/texto.dart';
import 'receita_mapa.dart';

/// Forma comum de qualquer resultado gerado, para guardar, mostrar e exportar.
///
/// Cada gerador converte o seu resultado num [Documento]; a aba Salvos,
/// a exportação em Markdown e a impressão trabalham só com ele.
class Documento {
  final String titulo;
  final String? subtitulo;
  final List<Bloco> blocos;

  /// Planta da masmorra, refeita a partir da receita.
  final ReceitaMapa? mapa;

  const Documento({
    required this.titulo,
    this.subtitulo,
    required this.blocos,
    this.mapa,
  });

  Map<String, dynamic> toJson() => {
    'titulo': titulo,
    if (subtitulo != null) 'subtitulo': subtitulo,
    'blocos': [for (final b in blocos) b.toJson()],
    if (mapa != null) 'mapa': mapa!.toJson(),
  };

  factory Documento.fromJson(Map<String, dynamic> json) => Documento(
    titulo: json['titulo'] as String,
    subtitulo: json['subtitulo'] as String?,
    blocos: [
      for (final b in (json['blocos'] as List? ?? const []))
        Bloco.fromJson(Map<String, dynamic>.from(b as Map)),
    ],
    mapa: json['mapa'] == null
        ? null
        : ReceitaMapa.fromJson(Map<String, dynamic>.from(json['mapa'] as Map)),
  );

  String toMarkdown() {
    final s = StringBuffer('# $titulo\n');
    if (subtitulo != null && subtitulo!.isNotEmpty) s.write('\n_${subtitulo}_\n');
    for (final b in blocos) {
      s.write('\n## ${b.titulo}\n\n');
      for (final c in b.campos) {
        if (c.valor.trim().isEmpty) continue;
        s.write('- **${c.rotulo}:** ${c.valor.replaceAll('\n', ' ')}\n');
      }
      if (b.campos.isNotEmpty && b.paragrafos.isNotEmpty) s.write('\n');
      for (final p in b.paragrafos) {
        s.write('$p\n\n');
      }
    }
    return s.toString().trimRight();
  }
}

class Bloco {
  final String titulo;
  final List<Campo> campos;
  final List<String> paragrafos;

  const Bloco(this.titulo, {this.campos = const [], this.paragrafos = const []});

  Map<String, dynamic> toJson() => {
    'titulo': titulo,
    'campos': [for (final c in campos) c.toJson()],
    'paragrafos': paragrafos,
  };

  factory Bloco.fromJson(Map<String, dynamic> json) => Bloco(
    json['titulo'] as String,
    campos: [
      for (final c in (json['campos'] as List? ?? const []))
        Campo.fromJson(Map<String, dynamic>.from(c as Map)),
    ],
    paragrafos: [
      for (final p in (json['paragrafos'] as List? ?? const [])) p as String,
    ],
  );
}

class Campo {
  final String rotulo;
  final String valor;

  Campo(this.rotulo, String valor) : valor = ajustarTexto(valor);

  /// Sem ajuste: para o que já foi ajustado (salvo) ou escrito pelo Mestre.
  /// O ajuste não pode rodar duas vezes ("1 meses" vira "1 mes", depois "1 me").
  const Campo.bruto(this.rotulo, this.valor);

  Map<String, dynamic> toJson() => {'rotulo': rotulo, 'valor': valor};

  factory Campo.fromJson(Map<String, dynamic> json) =>
      Campo.bruto(json['rotulo'] as String, json['valor'] as String);
}

/// Campos com valor vazio ficam de fora.
List<Campo> campos(Map<String, String?> mapa) => [
  for (final e in mapa.entries)
    if (e.value != null && e.value!.trim().isNotEmpty) Campo(e.key, e.value!),
];
