import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';

import 'routes/app_routes.dart';
import 'services/auth_service.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // No navegador não existe o SQLite do sistema: usamos a versão em
  // WebAssembly (arquivo web/sqlite3.wasm), rodando na própria página e
  // salvando os dados no IndexedDB do navegador. Escolhemos a versão sem
  // "web worker" porque funciona em mais navegadores.
  // No Android o sqflite usa o SQLite nativo e esta linha não roda.
  if (kIsWeb) databaseFactory = databaseFactoryFfiWebNoWebWorker;

  // Se alguém já estava logado, continua logado.
  await AuthService.instance.restoreSession();

  runApp(const AloVisualApp());
}

class AloVisualApp extends StatelessWidget {
  const AloVisualApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AlôVisual',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      initialRoute: '/',
      onGenerateRoute: AppRoutes.onGenerateRoute,
      // Abre só a tela inicial (sem empilhar "/" embaixo dela).
      onGenerateInitialRoutes: (initialRoute) => [
        AppRoutes.onGenerateRoute(RouteSettings(name: initialRoute)),
      ],
    );
  }
}
