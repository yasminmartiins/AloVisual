import 'package:alo_visual/services/auth_service.dart';
import 'package:alo_visual/services/database_service.dart';
import 'package:alo_visual/utils/links.dart';
import 'package:alo_visual/utils/validators.dart';
import 'package:alo_visual/widgets/libras_description.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  late DatabaseService db;
  late AuthService auth;

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    db = DatabaseService(path: inMemoryDatabasePath);
    auth = AuthService(database: db);
    await auth.register(
      name: 'Ana',
      email: 'ana@email.com',
      password: '123456',
    );
  });

  tearDown(() => db.close());

  group('Perfil', () {
    test('muda nome e e-mail', () async {
      await auth.updateProfile(name: 'Ana Souza', email: 'ANA.S@email.com');
      expect(auth.currentUser!.name, 'Ana Souza');
      expect(auth.currentUser!.email, 'ana.s@email.com');
    });

    test('não aceita e-mail de outra conta', () async {
      final other = AuthService(database: db);
      await other.register(
        name: 'Bia',
        email: 'bia@email.com',
        password: '123456',
      );
      expect(
        () => auth.updateProfile(name: 'Ana', email: 'bia@email.com'),
        throwsA(isA<AuthException>()),
      );
    });

    test('troca a senha só com a senha atual certa', () async {
      expect(
        () => auth.changePassword(
          currentPassword: 'errada',
          newPassword: 'nova123',
        ),
        throwsA(isA<AuthException>()),
      );
      await auth.changePassword(
        currentPassword: '123456',
        newPassword: 'nova123',
      );
      await auth.logout();
      await auth.login(email: 'ana@email.com', password: 'nova123');
      expect(auth.isLoggedIn, isTrue);
    });

    test('excluir conta apaga os locais dela e sai', () async {
      final id = auth.currentUser!.id!;
      final before = (await db.getPlaces()).length;
      await db.insertPlace(
        (await db.getPlaces()).first.copyWith(userId: id, name: 'Meu'),
      );
      expect(await db.countPlacesByUser(id), 1);

      await auth.deleteAccount(password: '123456');
      expect(auth.isLoggedIn, isFalse);
      expect(await db.findUserById(id), isNull);
      expect((await db.getPlaces()).length, before);
    });
  });

  group('Links e validações', () {
    test('link do WhatsApp com DDI 55 e mensagem', () {
      final uri = Links.whatsapp('(41) 99255-8206', message: 'Olá');
      expect(uri.toString(), 'https://wa.me/5541992558206?text=Ol%C3%A1');
    });

    test('formata telefones', () {
      expect(Links.formatPhone('41992558206'), '(41) 99255-8206');
      expect(Links.formatPhone('1133241000'), '(11) 3324-1000');
      expect(Links.formatPhone('08007262492'), '0800 726 2492');
    });

    test('telefone e e-mail opcionais', () {
      expect(Validators.optionalPhone(''), isNull);
      expect(Validators.optionalPhone('(11) 91234-5678'), isNull);
      expect(Validators.optionalPhone('1234'), isNotNull);
      expect(Validators.optionalEmail(''), isNull);
      expect(Validators.optionalEmail('nao-e-email'), isNotNull);
    });
  });

  testWidgets(
    'sem o VLibras (fora do navegador), avisa e oferece palavras-chave',
    (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: LibrasDescription(text: 'Envie uma mensagem no WhatsApp.'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Ver em Libras'));
      await tester.pumpAndSettle();
      expect(find.text('O avatar não abriu'), findsOneWidget);

      await tester.tap(find.widgetWithText(OutlinedButton, 'Palavras-chave'));
      await tester.pumpAndSettle();
      expect(find.text('PALAVRAS-CHAVE'), findsOneWidget);
      expect(find.text('WHATSAPP MENSAGEM ENVIAR'), findsOneWidget);
    },
  );
}
