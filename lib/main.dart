import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'app/rotas.dart';
import 'services/exportacao.dart';
import 'services/salvos_service.dart';
import 'services/sessao_service.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  usePathUrlStrategy();
  // Sem armazenamento (modo privado, cota cheia) o app abre do mesmo jeito;
  // os Salvos avisam que não dá para guardar. Cada caixa tenta abrir por
  // conta própria: uma que falha não leva a outra junto.
  if (await _tentar('Armazenamento', Hive.initFlutter)) {
    await _tentar('Salvos', SalvosService.instance.abrir);
    await _tentar('Sessão', SessaoService.instance.abrir);
  }
  runApp(const DungeonForgeApp());
  // A parte do PDF desce logo, mas sem disputar a rede com a primeira tela.
  unawaited(
    Future<void>.delayed(const Duration(seconds: 3), Exportacao.preparar),
  );
}

Future<bool> _tentar(String nome, Future<void> Function() abrir) async {
  try {
    await abrir();
    return true;
  } catch (erro) {
    debugPrint('$nome indisponível: $erro');
    return false;
  }
}

/// Datas, dicas e rótulos dos widgets do Material em português.
const idiomaDoApp = Locale('pt', 'BR');

class DungeonForgeApp extends StatefulWidget {
  const DungeonForgeApp({super.key});

  @override
  State<DungeonForgeApp> createState() => _DungeonForgeAppState();
}

class _DungeonForgeAppState extends State<DungeonForgeApp> {
  final _rotas = RotasSecao();

  @override
  void dispose() {
    _rotas.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      title: 'Dungeon Forge',
      theme: AppTheme.light,
      locale: idiomaDoApp,
      supportedLocales: const [idiomaDoApp],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      routerDelegate: _rotas,
      routeInformationParser: const LeitorDeSecao(),
    );
  }
}
