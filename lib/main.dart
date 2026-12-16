import 'package:flutter/material.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'app/secoes.dart';
import 'presentation/features/main/main_page.dart';
import 'services/salvos_service.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  usePathUrlStrategy();
  await Hive.initFlutter();
  await SalvosService.instance.abrir();
  runApp(const DungeonForgeApp());
}

class DungeonForgeApp extends StatelessWidget {
  const DungeonForgeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Dungeon Forge',
      theme: AppTheme.light,
      onGenerateRoute: (settings) => PageRouteBuilder(
        settings: settings,
        pageBuilder: (_, _, _) =>
            MainPage(inicial: Secao.porCaminho(settings.name)),
      ),
    );
  }
}
