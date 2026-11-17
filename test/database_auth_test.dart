import 'package:alo_visual/models/accessibility_feature.dart';
import 'package:alo_visual/models/place.dart';
import 'package:alo_visual/models/place_category.dart';
import 'package:alo_visual/services/auth_service.dart';
import 'package:alo_visual/services/database_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Testa o banco e a autenticação com um SQLite em memória, sem abrir o app.
void main() {
  late DatabaseService db;
  late AuthService auth;

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    db = DatabaseService(path: inMemoryDatabasePath);
    auth = AuthService(database: db);
  });

  tearDown(() => db.close());

  Place newPlace(int userId, {String name = 'Clínica Teste'}) => Place(
    userId: userId,
    name: name,
    category: PlaceCategory.saude,
    address: 'Rua A, 10',
    city: 'Campinas - SP',
    hasLibras: true,
    hasTextService: false,
    hasVisualPanel: true,
    description: 'Retire a senha na recepção.',
    createdAt: DateTime(2026, 11, 17),
    updatedAt: DateTime(2026, 11, 17),
  );

  group('Autenticação', () {
    test(
      'cadastro cria a conta, já loga e não guarda a senha em texto',
      () async {
        final user = await auth.register(
          name: 'Ana Souza',
          email: ' Ana@Email.com ',
          password: 'segredo1',
        );

        expect(auth.isLoggedIn, isTrue);
        expect(user.email, 'ana@email.com');
        expect(user.passwordHash, isNot(contains('segredo1')));
        expect(user.passwordHash, hasLength(64)); // SHA-256 em hexadecimal
      },
    );

    test('e-mail repetido é recusado', () async {
      await auth.register(
        name: 'Ana',
        email: 'ana@email.com',
        password: '123456',
      );
      expect(
        () => auth.register(
          name: 'Outra',
          email: 'ANA@email.com',
          password: '654321',
        ),
        throwsA(
          isA<AuthException>().having(
            (e) => e.message,
            'message',
            'Este e-mail já está cadastrado.',
          ),
        ),
      );
    });

    test('login com senha errada falha e com a certa funciona', () async {
      await auth.register(
        name: 'Ana',
        email: 'ana@email.com',
        password: '123456',
      );
      await auth.logout();
      expect(auth.isLoggedIn, isFalse);

      expect(
        () => auth.login(email: 'ana@email.com', password: 'errada'),
        throwsA(isA<AuthException>()),
      );
      expect(
        () => auth.login(email: 'naoexiste@email.com', password: '123456'),
        throwsA(isA<AuthException>()),
      );

      await auth.login(email: 'ana@email.com', password: '123456');
      expect(auth.currentUser?.name, 'Ana');
    });

    test('sessão é restaurada ao abrir o app de novo', () async {
      await auth.register(
        name: 'Ana',
        email: 'ana@email.com',
        password: '123456',
      );
      final reopened = AuthService(database: db);
      await reopened.restoreSession();
      expect(reopened.currentUser?.email, 'ana@email.com');
    });
  });

  group('CRUD de locais', () {
    test('banco novo já vem com os locais reais, sem dono editável', () async {
      final places = await db.getPlaces();
      expect(places, isNotEmpty);
      expect(places.every((p) => p.ownerName == 'Equipe AlôVisual'), isTrue);
      expect(places.every((p) => p.features.isNotEmpty), isTrue);
    });

    test('criar, ler, atualizar e excluir', () async {
      final user = await auth.register(
        name: 'Ana',
        email: 'ana@email.com',
        password: '123456',
      );

      // CREATE
      final id = await db.insertPlace(newPlace(user.id!));

      // READ
      var place = await db.getPlaceById(id);
      expect(place!.name, 'Clínica Teste');
      expect(place.ownerName, 'Ana');
      expect(place.features, [
        AccessibilityFeature.libras,
        AccessibilityFeature.painel,
      ]);

      // UPDATE
      final changed = await db.updatePlace(
        place.copyWith(name: 'Clínica Nova', hasTextService: true),
      );
      expect(changed, 1);
      place = await db.getPlaceById(id);
      expect(place!.name, 'Clínica Nova');
      expect(place.hasTextService, isTrue);

      // DELETE
      expect(await db.deletePlace(placeId: id, userId: user.id!), 1);
      expect(await db.getPlaceById(id), isNull);
    });

    test('ninguém altera ou exclui o local de outra pessoa', () async {
      final dona = await auth.register(
        name: 'Dona',
        email: 'dona@email.com',
        password: '123456',
      );
      final outra = await auth.register(
        name: 'Outra',
        email: 'outra@email.com',
        password: '123456',
      );
      final id = await db.insertPlace(newPlace(dona.id!));
      final place = (await db.getPlaceById(id))!;

      expect(
        await db.updatePlace(place.copyWith(userId: outra.id, name: 'X')),
        0,
      );
      expect(await db.deletePlace(placeId: id, userId: outra.id!), 0);
      expect((await db.getPlaceById(id))!.name, 'Clínica Teste');
    });

    test('filtros por recurso, por dono e por busca', () async {
      final user = await auth.register(
        name: 'Ana',
        email: 'ana@email.com',
        password: '123456',
      );
      await db.insertPlace(newPlace(user.id!, name: 'Minha Clínica'));

      final withText = await db.getPlaces(
        features: {AccessibilityFeature.texto},
      );
      expect(withText.every((p) => p.hasTextService), isTrue);
      final stats = await db.getStats();
      expect(withText, hasLength(stats.count(AccessibilityFeature.texto)));

      final both = await db.getPlaces(
        features: {AccessibilityFeature.libras, AccessibilityFeature.painel},
      );
      expect(both.every((p) => p.hasLibras && p.hasVisualPanel), isTrue);

      final mine = await db.getPlaces(onlyUserId: user.id);
      expect(mine.map((p) => p.name), ['Minha Clínica']);

      final search = await db.getPlaces(search: 'Minha');
      expect(search.map((p) => p.name), ['Minha Clínica']);

      final byCity = await db.getPlaces(city: 'Campinas - SP');
      expect(byCity.map((p) => p.name), contains('Minha Clínica'));
      expect(await db.getCities(), contains('Campinas - SP'));
    });
  });
}
