import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';

import 'routes.dart';
import 'services/auth_service.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // No navegador o SQLite roda em WebAssembly (arquivo web/sqlite3.wasm).
  // No Android esta linha não roda: o sqflite usa o SQLite do aparelho.
  if (kIsWeb) databaseFactory = databaseFactoryFfiWebNoWebWorker;

  // Se alguém já estava logado, continua logado.
  await AuthService.instance.restoreSession();

  runApp(
    MaterialApp(
      title: 'AlôVisual',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      // Todas as telas passam por Routes.generate (lib/routes.dart).
      onGenerateRoute: Routes.generate,
      onGenerateInitialRoutes: (name) => [
        Routes.generate(RouteSettings(name: name)),
      ],
    ),
  );
}
