import 'package:alo_visual/models/accessibility_feature.dart';
import 'package:alo_visual/models/place.dart';
import 'package:alo_visual/models/place_category.dart';
import 'package:alo_visual/services/auth_service.dart';
import 'package:alo_visual/services/database_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Testa o banco (CRUD) e a autenticação com um SQLite em memória.
/// Rodar: flutter test
void main() {
  late DatabaseService db;
  late AuthService auth;

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  // Antes de cada teste: banco novo e uma usuária logada.
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    db = DatabaseService(path: inMemoryDatabasePath);
    auth = AuthService(database: db);
    await auth.register('Ana Souza', 'Ana@Email.com', '123456');
  });

  tearDown(() => db.close());

  Place novoLocal(int userId) => Place(
    userId: userId,
    name: 'Clínica Teste',
    category: PlaceCategory.saude,
    address: 'Rua A, 10',
    city: 'Campinas - SP',
    hasLibras: true,
    hasTextService: false,
    hasVisualPanel: true,
    description: 'Retire a senha na recepção.',
    createdAt: DateTime(2026, 11, 18),
  );

  test(
    'cadastro: loga, guarda o e-mail em minúsculas e não guarda a senha',
    () {
      expect(auth.currentUser!.email, 'ana@email.com');
      expect(auth.currentUser!.passwordHash, isNot(contains('123456')));
    },
  );

  test('login: e-mail repetido, senha errada e senha certa', () async {
    expect(
      () => auth.register('Outra', 'ana@email.com', '654321'),
      throwsA(isA<AuthException>()),
    );
    await auth.logout();
    expect(
      () => auth.login('ana@email.com', 'errada'),
      throwsA(isA<AuthException>()),
    );
    await auth.login('ana@email.com', '123456');
    expect(auth.isLoggedIn, isTrue);
  });

  test('sessão continua ao abrir o app de novo', () async {
    final reaberto = AuthService(database: db);
    await reaberto.restoreSession();
    expect(reaberto.currentUser?.name, 'Ana Souza');
  });

  test('banco novo já vem com os 8 locais reais', () async {
    expect(await db.getPlaces(), hasLength(8));
  });

  test('CRUD: criar, ler, atualizar e excluir', () async {
    final userId = auth.currentUser!.id!;
    final id = await db.insertPlace(novoLocal(userId)); // CREATE

    final lido = (await db.getPlace(id))!; // READ
    expect(lido.ownerName, 'Ana Souza');
    expect(lido.features, [
      AccessibilityFeature.libras,
      AccessibilityFeature.painel,
    ]);

    final editado = Place.fromMap({
      ...lido.toMap(),
      'id': id,
      'name': 'Clínica Nova',
    });
    expect(await db.updatePlace(editado), 1); // UPDATE
    expect((await db.getPlace(id))!.name, 'Clínica Nova');

    expect(await db.deletePlace(id, userId), 1); // DELETE
    expect(await db.getPlace(id), isNull);
  });

  test('ninguém exclui o local de outra pessoa', () async {
    final id = await db.insertPlace(novoLocal(auth.currentUser!.id!));
    expect(await db.deletePlace(id, 999), 0);
  });

  test('filtros: recurso, cidade, "meus locais" e busca', () async {
    final userId = auth.currentUser!.id!;
    await db.insertPlace(novoLocal(userId));

    final comTexto = await db.getPlaces(features: {AccessibilityFeature.texto});
    expect(comTexto.every((p) => p.hasTextService), isTrue);
    expect(
      (await db.getPlaces(city: 'Campinas - SP')).single.name,
      'Clínica Teste',
    );
    expect((await db.getPlaces(userId: userId)).single.name, 'Clínica Teste');
    expect(
      (await db.getPlaces(search: 'clínica')).single.name,
      'Clínica Teste',
    );
  });

  test('perfil: mudar dados, trocar senha e excluir conta', () async {
    await auth.updateProfile('Ana S.', 'nova@email.com');
    expect(auth.currentUser!.email, 'nova@email.com');

    expect(
      () => auth.changePassword('errada', 'nova123'),
      throwsA(isA<AuthException>()),
    );
    await auth.changePassword('123456', 'nova123');

    final userId = auth.currentUser!.id!;
    await db.insertPlace(novoLocal(userId));
    await auth.deleteAccount('nova123');
    expect(auth.isLoggedIn, isFalse);
    expect(await db.countPlacesOf(userId), 0); // os locais foram junto
  });
}
