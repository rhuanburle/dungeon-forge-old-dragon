import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:hive/hive.dart';

import '../app/secoes.dart';
import '../models/documento.dart';

class ItemSalvo {
  final String id;
  final Secao secao;
  final String titulo;
  final DateTime criadoEm;
  final Documento documento;

  const ItemSalvo({
    required this.id,
    required this.secao,
    required this.titulo,
    required this.criadoEm,
    required this.documento,
  });

  /// Versão do formato gravado em `v`. Registros sem `v` são da versão 1.
  static const versaoFormato = 1;

  /// O nome novo vale também para o documento, que é o que se exporta.
  ItemSalvo renomeado(String novo) => ItemSalvo(
    id: id,
    secao: secao,
    titulo: novo,
    criadoEm: criadoEm,
    documento: _comTitulo(documento, novo),
  );

  static Documento _comTitulo(Documento d, String titulo) => d.titulo == titulo
      ? d
      : Documento(
          titulo: titulo,
          subtitulo: d.subtitulo,
          blocos: d.blocos,
          mapa: d.mapa,
        );

  /// Cópia de um item importado cujo id já tinha outro conteúdo aqui.
  ItemSalvo copiaDoArquivo(String novoId) {
    final nome = '$titulo (do arquivo)';
    return ItemSalvo(
      id: novoId,
      secao: secao,
      titulo: nome,
      criadoEm: criadoEm,
      documento: _comTitulo(documento, nome),
    );
  }

  ItemSalvo comDocumento(Documento novo) => ItemSalvo(
    id: id,
    secao: secao,
    titulo: titulo,
    criadoEm: criadoEm,
    documento: novo,
  );

  Map<String, dynamic> toJson() => {
    'v': versaoFormato,
    'id': id,
    'secao': secao.name,
    'titulo': titulo,
    'criadoEm': criadoEm.toIso8601String(),
    'documento': documento.toJson(),
  };

  /// Lê o formato da versão 1. Itens renomeados antes de o nome ir para o
  /// documento ganham aqui o título certo.
  ///
  /// Um item de versão mais nova ou de uma seção que este app não conhece
  /// lança [FormatException]: ele fica guardado como está, em vez de virar
  /// uma masmorra e perder o que esta versão não entende.
  factory ItemSalvo.fromJson(Map<String, dynamic> json) {
    final versao = json['v'] ?? 1;
    if (versao is! int || versao > versaoFormato) {
      throw FormatException('Item de uma versão mais nova do app: $versao');
    }
    final secao = Secao.values.where((s) => s.name == json['secao']);
    if (secao.isEmpty) {
      throw FormatException('Seção desconhecida: ${json['secao']}');
    }
    final titulo = json['titulo'] as String;
    return ItemSalvo(
      id: json['id'] as String,
      secao: secao.single,
      titulo: titulo,
      criadoEm: DateTime.parse(json['criadoEm'] as String),
      documento: _comTitulo(
        Documento.fromJson(Map<String, dynamic>.from(json['documento'] as Map)),
        titulo,
      ),
    );
  }
}

/// O que aconteceu com cada item de um arquivo importado.
class ResultadoImportacao {
  /// Novos aqui.
  final int importados;

  /// Mesmo id de um item daqui com outro conteúdo: entraram como cópia.
  final int copias;

  /// Já estavam aqui iguais.
  final int iguais;
  final int ilegiveis;

  /// Registros que esta versão não abre (de uma versão mais nova, ou
  /// estragados) e que voltaram guardados como vieram.
  final int guardadosSemLer;

  const ResultadoImportacao({
    required this.importados,
    required this.copias,
    required this.iguais,
    required this.ilegiveis,
    this.guardadosSemLer = 0,
  });

  /// "2 itens entraram nos Salvos; 1 já estava igual."
  String get resumo {
    final novos = importados + copias;
    final partes = [
      novos == 1
          ? '1 item entrou nos Salvos'
          : '$novos itens entraram nos Salvos',
      if (copias == 1)
        '1 já existia diferente e entrou como cópia "(do arquivo)"'
      else if (copias > 1)
        '$copias já existiam diferentes e entraram como cópia "(do arquivo)"',
      if (iguais == 1)
        '1 já estava igual'
      else if (iguais > 1)
        '$iguais já estavam iguais',
      if (ilegiveis > 0) '$ilegiveis não deu para ler',
      if (guardadosSemLer == 1)
        '1 não abre nesta versão do app e ficou guardado como veio'
      else if (guardadosSemLer > 1)
        '$guardadosSemLer não abrem nesta versão do app e ficaram guardados '
            'como vieram',
    ];
    return '${partes.join('; ')}.';
  }
}

/// Guarda os resultados no navegador (Hive sobre IndexedDB).
class SalvosService {
  SalvosService._();
  static final SalvosService instance = SalvosService._();

  static const _nomeCaixa = 'salvos';
  Box<String>? _caixa;

  /// Muda sempre que a lista muda.
  final ValueNotifier<int> versao = ValueNotifier(0);

  /// Para testes: o relógio que dá a data e o id de um item novo.
  @visibleForTesting
  DateTime Function() relogio = DateTime.now;

  Future<void> abrir() async {
    _caixa = await Hive.openBox<String>(_nomeCaixa);
  }

  /// Falso quando o navegador não deixou abrir o armazenamento (modo
  /// privado, cota cheia): o app segue, só não guarda nada.
  bool get disponivel => _caixa != null;

  /// Para testes: usa uma caixa já aberta.
  @visibleForTesting
  void usarCaixa(Box<String>? caixa) => _caixa = caixa;

  Box<String> get _box {
    final c = _caixa;
    if (c == null) throw StateError('SalvosService não foi aberto');
    return c;
  }

  /// O item gravado em [bruto], ou nulo se esta versão não o abre.
  static ItemSalvo? _ler(String bruto) {
    try {
      return ItemSalvo.fromJson(
        Map<String, dynamic>.from(jsonDecode(bruto) as Map),
      );
    } catch (_) {
      return null;
    }
  }

  /// [bruto] no formato que esta versão grava, para comparar com outro
  /// item sem tropeçar em registros antigos (sem versão, renomeados antes
  /// de o nome ir para o documento).
  static String _normalizado(String bruto) {
    final item = _ler(bruto);
    return item == null ? bruto : jsonEncode(item.toJson());
  }

  /// Os itens que abrem, do mais novo ao mais velho. Os de uma versão mais
  /// nova do app ficam em [deVersaoMaisNova].
  List<ItemSalvo> todos() {
    if (!disponivel) return const [];
    final itens = [for (final bruto in _box.values) ?_ler(bruto)];
    itens.sort((a, b) => b.criadoEm.compareTo(a.criadoEm));
    return itens;
  }

  /// Registros de uma versão mais nova do app (seção que esta não conhece,
  /// formato novo), pela chave. Esta versão não os abre, mas eles ficam
  /// guardados como estão e vão junto no [exportarTudo]. Um registro só
  /// estragado, que nenhuma versão abriria, fica de fora.
  Map<String, String> deVersaoMaisNova() {
    if (!disponivel) return const {};
    final brutos = <String, String>{};
    for (final chave in _box.keys) {
      final bruto = _box.get(chave);
      if (bruto != null && _ler(bruto) == null && _textoDeVersaoNova(bruto)) {
        brutos['$chave'] = bruto;
      }
    }
    return brutos;
  }

  Future<ItemSalvo> salvar(Secao secao, Documento documento) async {
    final agora = relogio();
    // No navegador o relógio anda de milissegundo em milissegundo: dois
    // salvos no mesmo instante ganham ids seguidos.
    var numero = agora.microsecondsSinceEpoch;
    while (_box.containsKey('$numero')) {
      numero++;
    }
    final item = ItemSalvo(
      id: '$numero',
      secao: secao,
      titulo: documento.titulo,
      criadoEm: agora,
      documento: documento,
    );
    await _gravar(item);
    return item;
  }

  Future<void> renomear(ItemSalvo item, String titulo) =>
      _gravar(item.renomeado(titulo));

  Future<void> atualizar(ItemSalvo item, Documento documento) =>
      _gravar(item.comDocumento(documento));

  Future<void> apagar(ItemSalvo item) async {
    await _box.delete(item.id);
    versao.value++;
  }

  /// Todos os salvos num JSON só, para levar a outro navegador ou guardar
  /// uma cópia. Os de uma versão mais nova vão em `brutos`, como estão.
  String exportarTudo() {
    final brutos = deVersaoMaisNova();
    return const JsonEncoder.withIndent('  ').convert({
      'formato': formatoArquivo,
      'v': ItemSalvo.versaoFormato,
      'salvos': [for (final i in todos()) i.toJson()],
      if (brutos.isNotEmpty)
        'brutos': [
          for (final MapEntry(:key, :value) in brutos.entries)
            {'id': key, 'texto': value},
        ],
    });
  }

  static const formatoArquivo = 'dungeon-forge-salvos';

  /// Lê um arquivo de [exportarTudo] e grava os itens. Nada guardado aqui
  /// é sobrescrito: um item igual ao que já existe é pulado, e um com o
  /// mesmo id e conteúdo diferente (editado depois de baixar o arquivo)
  /// entra como cópia "(do arquivo)". Lança [FormatException] se o arquivo
  /// não é deste app.
  Future<ResultadoImportacao> importar(String texto) async {
    final Object? json;
    try {
      json = jsonDecode(texto);
    } on FormatException {
      throw const FormatException('O arquivo não é um JSON.');
    }
    if (json is! Map || json['formato'] != formatoArquivo) {
      throw const FormatException('O arquivo não veio do Dungeon Forge.');
    }
    final versaoArquivo = json['v'];
    if (versaoArquivo is! int || versaoArquivo > ItemSalvo.versaoFormato) {
      throw const FormatException(
        'O arquivo é de uma versão mais nova do app.',
      );
    }
    var importados = 0;
    var copias = 0;
    var iguais = 0;
    var ilegiveis = 0;
    var guardadosSemLer = 0;
    // O que esta versão não abre volta como veio, sem sobrescrever nada
    // daqui: no mesmo id, se está livre, ou numa cópia ao lado, que leva o
    // id da cópia dentro dela (senão, numa versão que a abra, renomear ou
    // apagar a cópia mexeria no original).
    Future<void> guardarComoVeio(String id, String bruto) async {
      final texto = _canonico(bruto);
      if (_brutoGuardado(id, texto)) {
        iguais++;
      } else if (!_box.containsKey(id)) {
        await _box.put(id, texto);
        guardadosSemLer++;
      } else {
        final novo = _idLivre(id);
        await _box.put(novo, _comId(texto, novo));
        guardadosSemLer++;
      }
    }

    Future<void> importarItem(ItemSalvo item) async {
      final texto = jsonEncode(item.toJson());
      final guardado = _box.get(item.id);
      if (guardado == null) {
        await _box.put(item.id, texto);
        importados++;
      } else if (_normalizado(guardado) == texto) {
        iguais++;
      } else if (_copiaGuardada(item)) {
        iguais++;
      } else {
        final copia = item.copiaDoArquivo(_idLivre(item.id));
        await _box.put(copia.id, jsonEncode(copia.toJson()));
        copias++;
      }
    }

    final lista = json['salvos'];
    for (final bruto in lista is List ? lista : const []) {
      final ItemSalvo item;
      try {
        item = ItemSalvo.fromJson(Map<String, dynamic>.from(bruto as Map));
      } catch (_) {
        // De uma versão mais nova (seção nova, formato novo): fica
        // guardado. Estragado de vez: só é contado.
        if (_deVersaoNova(bruto) case final id?) {
          await guardarComoVeio(id, jsonEncode(bruto));
        } else {
          ilegiveis++;
        }
        continue;
      }
      await importarItem(item);
    }
    // O que o navegador de origem não abria. Se esta versão abre, entra
    // como os outros itens.
    final brutos = json['brutos'];
    for (final b in brutos is List ? brutos : const []) {
      if (b is! Map || b['id'] is! String || b['texto'] is! String) {
        ilegiveis++;
        continue;
      }
      final texto = b['texto'] as String;
      if (_ler(texto) case final item?) {
        await importarItem(item);
      } else if (_textoDeVersaoNova(texto)) {
        await guardarComoVeio(b['id'] as String, texto);
      } else {
        ilegiveis++;
      }
    }
    versao.value++;
    return ResultadoImportacao(
      importados: importados,
      copias: copias,
      iguais: iguais,
      ilegiveis: ilegiveis,
      guardadosSemLer: guardadosSemLer,
    );
  }

  /// O id de um item que esta versão não abre por ser de uma versão mais
  /// nova do app (seção que ela não conhece, ou `v` maior); nulo se o item
  /// está só estragado.
  static String? _deVersaoNova(Object? bruto) {
    if (bruto is! Map || bruto['id'] is! String) return null;
    final v = bruto['v'];
    final secao = bruto['secao'];
    final nova =
        (v is int && v > ItemSalvo.versaoFormato) ||
        (secao is String && Secao.values.every((s) => s.name != secao));
    return nova ? bruto['id'] as String : null;
  }

  /// [texto] é um item de uma versão mais nova do app.
  static bool _textoDeVersaoNova(String texto) {
    try {
      return _deVersaoNova(jsonDecode(texto)) != null;
    } catch (_) {
      return false;
    }
  }

  /// [texto] já está guardado em [id] ou numa cópia dele.
  bool _brutoGuardado(String id, String texto) {
    bool igual(String chave, String esperado) {
      final guardado = _box.get(chave);
      return guardado != null && _canonico(guardado) == esperado;
    }

    if (igual(id, texto)) return true;
    for (var n = 1; _box.containsKey(_idDaCopia(id, n)); n++) {
      final copia = _idDaCopia(id, n);
      if (igual(copia, _comId(texto, copia))) return true;
    }
    return false;
  }

  /// O mesmo JSON sem diferença de espaços, para comparar o que chegou pela
  /// lista de itens com o que chegou como texto. Texto que não é JSON fica
  /// como está.
  static String _canonico(String texto) {
    try {
      return jsonEncode(jsonDecode(texto));
    } catch (_) {
      return texto;
    }
  }

  /// [texto] com o id trocado para [id], se for um objeto com id.
  static String _comId(String texto, String id) {
    try {
      final json = jsonDecode(texto);
      if (json is Map && json.containsKey('id')) {
        return jsonEncode({...json, 'id': id});
      }
    } catch (_) {}
    return texto;
  }

  /// Ids das cópias de [base]: "id-arquivo", "id-arquivo2", ...
  static String _idDaCopia(String base, int n) =>
      n == 1 ? '$base-arquivo' : '$base-arquivo$n';

  String _idLivre(String base) {
    var n = 1;
    while (_box.containsKey(_idDaCopia(base, n))) {
      n++;
    }
    return _idDaCopia(base, n);
  }

  /// Esta versão de [item] já entrou como cópia numa importação anterior.
  bool _copiaGuardada(ItemSalvo item) {
    for (var n = 1; _box.containsKey(_idDaCopia(item.id, n)); n++) {
      final id = _idDaCopia(item.id, n);
      final copia = _box.get(id);
      if (copia != null &&
          _normalizado(copia) == jsonEncode(item.copiaDoArquivo(id).toJson())) {
        return true;
      }
    }
    return false;
  }

  Future<void> _gravar(ItemSalvo item) async {
    await _box.put(item.id, jsonEncode(item.toJson()));
    versao.value++;
  }
}
