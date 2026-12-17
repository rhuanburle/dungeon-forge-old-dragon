import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:hive/hive.dart';

/// Guarda no navegador a sessão em andamento de cada seção (Solo Dragon,
/// diário dos Ermos, masmorra com as edições do Mestre), para ela voltar
/// depois de recarregar a página ou de o celular descartar a aba.
///
/// Cada seção grava um JSON com a chave dela. Sem armazenamento (modo
/// privado, testes), ler devolve nulo e gravar não faz nada.
class SessaoService {
  SessaoService._();
  static final SessaoService instance = SessaoService._();

  static const _nomeCaixa = 'sessao';

  /// Versão do formato; uma sessão de outra versão é descartada.
  static const versaoFormato = 1;

  Box<String>? _caixa;

  Future<void> abrir() async {
    _caixa = await Hive.openBox<String>(_nomeCaixa);
  }

  /// Para testes: usa uma caixa já aberta, ou nenhuma.
  @visibleForTesting
  void usarCaixa(Box<String>? caixa) => _caixa = caixa;

  /// A sessão guardada em [chave], ou nulo se não há uma que dê para ler.
  Map<String, dynamic>? ler(String chave) {
    final bruto = _caixa?.get(chave);
    if (bruto == null) return null;
    try {
      final json = jsonDecode(bruto) as Map<String, dynamic>;
      if (json['v'] != versaoFormato) return null;
      return json;
    } catch (erro) {
      debugPrint('Sessão $chave ilegível: $erro');
      return null;
    }
  }

  /// Grava a sessão de [chave]. Falhar aqui não pode travar a mesa: o erro
  /// só vai para o console.
  void gravar(String chave, Map<String, dynamic> json) {
    final caixa = _caixa;
    if (caixa == null) return;
    try {
      caixa
          .put(chave, jsonEncode({'v': versaoFormato, ...json}))
          .catchError((Object erro) => debugPrint('Sessão $chave: $erro'));
    } catch (erro) {
      debugPrint('Sessão $chave: $erro');
    }
  }

  void apagar(String chave) => _caixa?.delete(chave);
}
