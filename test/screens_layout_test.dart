import 'dart:io';

import 'package:alo_visual/screens/home_screen.dart';
import 'package:alo_visual/screens/login_screen.dart';
import 'package:alo_visual/screens/place_detail_screen.dart';
import 'package:alo_visual/screens/place_form_screen.dart';
import 'package:alo_visual/screens/profile_screen.dart';
import 'package:alo_visual/services/auth_service.dart';
import 'package:alo_visual/services/database_service.dart';
import 'package:alo_visual/theme/app_theme.dart';
import 'package:alo_visual/widgets/place_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Abre as telas principais em três tamanhos (celular, tablet e
/// notebook) e confere que nada "estoura" o layout. Um estouro
/// (RenderFlex overflow) faz o teste falhar.
///
/// Para gerar as imagens das telas em docs/telas/ (usadas no README):
///   flutter test test/screens_layout_test.dart --update-goldens
/// (sem --update-goldens nenhuma imagem é comparada: as fontes são
/// desenhadas um pouco diferente em cada computador).
const sizes = {
  'celular': Size(390, 844),
  'tablet': Size(820, 1180),
  'notebook': Size(1440, 900),
};

Future<void> _loadFonts() async {
  Future<void> load(String family, List<String> files) async {
    final loader = FontLoader(family);
    for (final f in files) {
      loader.addFont(
        Future.value(ByteData.sublistView(File(f).readAsBytesSync())),
      );
    }
    await loader.load();
  }

  await load('Atkinson', [
    'assets/fonts/AtkinsonHyperlegible-Regular.ttf',
    'assets/fonts/AtkinsonHyperlegible-Bold.ttf',
  ]);
  final flutterRoot = Platform.environment['FLUTTER_ROOT'];
  if (flutterRoot != null) {
    await load('MaterialIcons', [
      '$flutterRoot/bin/cache/artifacts/material_fonts/materialicons-regular.otf',
    ]);
  }
}

/// Salva a imagem da tela só quando pedido com --update-goldens.
Future<void> saveImage(String name) async {
  if (!autoUpdateGoldenFiles) return;
  await expectLater(
    find.byType(MaterialApp),
    matchesGoldenFile('../docs/telas/$name.png'),
  );
  debugDisableShadows = true; // o flutter_test exige o valor padrão no fim
}

void main() {
  late DatabaseService db;

  setUpAll(() async {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    await _loadFonts();
  });

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    db = DatabaseService(path: inMemoryDatabasePath);
    DatabaseService.instance = db;
    AuthService.instance = AuthService(database: db);
  });

  tearDown(() => db.close());

  Future<void> show(WidgetTester tester, Size size, Widget screen) async {
    // O flutter_test desenha sombras como contornos pretos; nas imagens
    // queremos as sombras reais.
    if (autoUpdateGoldenFiles) {
      debugDisableShadows = false; // saveImage() volta ao padrão no fim
    }
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        home: screen,
      ),
    );
    // Espera o banco (I/O de verdade) e os SVGs carregarem.
    for (var i = 0; i < 4; i++) {
      await tester.runAsync(
        () => Future.delayed(const Duration(milliseconds: 150)),
      );
      await tester.pump(const Duration(milliseconds: 300));
    }
  }

  Future<void> login(WidgetTester tester) => tester.runAsync(
    () => AuthService.instance.register(
      name: 'Yasmin Martins',
      email: 'teste@exemplo.com',
      password: '123456',
    ),
  );

  for (final entry in sizes.entries) {
    final name = entry.key;
    final size = entry.value;

    testWidgets('login – $name', (tester) async {
      await show(tester, size, const LoginScreen());
      expect(find.text('Entrar'), findsWidgets);
      await saveImage('login_$name');
    });

    testWidgets('home – $name', (tester) async {
      await login(tester);
      await show(tester, size, const HomeScreen());
      expect(find.byType(PlaceCard), findsWidgets);
      await saveImage('home_$name');
    });

    testWidgets('detalhes – $name', (tester) async {
      await login(tester);
      await show(tester, size, const PlaceDetailScreen(placeId: 5));
      expect(find.text('WhatsApp'), findsWidgets);
      expect(find.text('Como chegar'), findsOneWidget);
      await saveImage('detalhes_$name');

      // Troca para as palavras-chave.
      await tester.ensureVisible(find.byIcon(Icons.view_agenda_outlined).first);
      await tester.tap(find.byIcon(Icons.view_agenda_outlined).first);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('PALAVRAS-CHAVE'), findsOneWidget);
    });

    testWidgets('perfil – $name', (tester) async {
      await login(tester);
      await show(tester, size, const ProfileScreen());
      expect(find.text('Trocar senha'), findsWidgets);
      await saveImage('perfil_$name');
    });

    testWidgets('formulário – $name', (tester) async {
      await login(tester);
      await show(tester, size, const PlaceFormScreen());
      await saveImage('formulario_$name');
    });
  }
}
