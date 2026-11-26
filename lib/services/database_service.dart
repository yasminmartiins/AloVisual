import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../data/real_places.dart';
import '../models/accessibility_feature.dart';
import '../models/app_user.dart';
import '../models/place.dart';

/// Todo o acesso ao banco SQLite fica aqui: criar as tabelas e o CRUD de
/// usuários e locais. As telas nunca escrevem SQL; chamam estes métodos.
///
/// No Android o banco é um arquivo do app. No navegador, o SQLite roda em
/// WebAssembly (web/sqlite3.wasm) e os dados ficam no IndexedDB.
class DatabaseService {
  /// Instância usada pelo app inteiro. Os testes trocam por um banco em
  /// memória, passando [path].
  static DatabaseService instance = DatabaseService();

  DatabaseService({this.path});

  final String? path;
  Database? _db;

  /// Abre o banco na primeira vez que alguém precisa dele.
  Future<Database> get database async {
    _db ??= await openDatabase(
      path ??
          (kIsWeb
              ? 'alovisual.db'
              : join(await getDatabasesPath(), 'alovisual.db')),
      version: 1,
      // Liga as chaves estrangeiras: excluir um usuário exclui os locais dele.
      onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
      onCreate: _createTables,
      // Se um dia mudar a estrutura: troque version para 2 e faça aqui, ex.:
      //   if (oldVersion < 2) await db.execute('ALTER TABLE places ADD COLUMN x TEXT');
    );
    return _db!;
  }

  Future<void> close() async {
    await _db?.close();
    _db = null;
  }

  /// Cria as tabelas e grava os locais reais (lib/data/real_places.dart).
  Future<void> _createTables(Database db, int version) async {
    await db.execute('''
      CREATE TABLE users (
        id            INTEGER PRIMARY KEY AUTOINCREMENT,
        name          TEXT NOT NULL,
        email         TEXT NOT NULL UNIQUE,
        password_hash TEXT NOT NULL,
        salt          TEXT NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE places (
        id               INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id          INTEGER NOT NULL REFERENCES users (id) ON DELETE CASCADE,
        name             TEXT NOT NULL,
        category         TEXT NOT NULL,
        address          TEXT NOT NULL,
        city             TEXT NOT NULL,
        website          TEXT,
        whatsapp         TEXT,
        phone            TEXT,
        email            TEXT,
        opening_hours    TEXT,
        capacity         INTEGER,
        image_asset      TEXT,
        photo            BLOB,
        photo_credit     TEXT,
        has_libras       INTEGER NOT NULL,
        has_text_service INTEGER NOT NULL,
        has_visual_panel INTEGER NOT NULL,
        description      TEXT NOT NULL,
        created_at       TEXT NOT NULL
      )
    ''');

    // Dono dos locais reais: uma conta sem senha válida, que ninguém
    // consegue usar. Por isso ninguém pode editar esses locais.
    final teamId = await db.insert('users', {
      'name': 'Equipe AlôVisual',
      'email': 'equipe@alovisual.app',
      'password_hash': 'sem-acesso',
      'salt': 'sem-acesso',
    });
    for (final place in realPlaces(ownerId: teamId, date: DateTime.now())) {
      await db.insert('places', place.toMap());
    }
  }

  // ------------------------------------------------------------- Usuários

  /// Grava um usuário novo e devolve o id. Dá erro se o e-mail já existe.
  Future<int> insertUser(AppUser user) async =>
      (await database).insert('users', user.toMap());

  Future<AppUser?> findUserByEmail(String email) async {
    final rows = await (await database).query(
      'users',
      where: 'email = ?',
      whereArgs: [email],
    );
    return rows.isEmpty ? null : AppUser.fromMap(rows.first);
  }

  Future<AppUser?> findUserById(int id) async {
    final rows = await (await database).query(
      'users',
      where: 'id = ?',
      whereArgs: [id],
    );
    return rows.isEmpty ? null : AppUser.fromMap(rows.first);
  }

  /// Atualiza os dados do usuário (nome, e-mail e/ou senha).
  Future<void> updateUser(int id, Map<String, Object?> values) async =>
      (await database).update(
        'users',
        values,
        where: 'id = ?',
        whereArgs: [id],
      );

  /// Exclui o usuário. Os locais dele somem juntos (ON DELETE CASCADE).
  Future<void> deleteUser(int id) async =>
      (await database).delete('users', where: 'id = ?', whereArgs: [id]);

  // ---------------------------------------------------- Locais (CRUD)

  /// CREATE
  Future<int> insertPlace(Place place) async =>
      (await database).insert('places', place.toMap());

  /// READ (lista). Os filtros são opcionais:
  /// - [features]: só locais com TODOS esses recursos;
  /// - [city]: só dessa cidade;
  /// - [userId]: só os cadastrados por esse usuário;
  /// - [search]: texto no nome, endereço ou cidade.
  Future<List<Place>> getPlaces({
    Set<AccessibilityFeature> features = const {},
    String? city,
    int? userId,
    String search = '',
  }) async {
    final where = <String>[
      '1 = 1',
    ]; // condição "sempre verdadeira" para começar
    final args = <Object?>[];

    for (final feature in features) {
      where.add('p.${feature.column} = 1');
    }
    if (city != null) {
      where.add('p.city = ?');
      args.add(city);
    }
    if (userId != null) {
      where.add('p.user_id = ?');
      args.add(userId);
    }
    if (search.trim().isNotEmpty) {
      where.add('(p.name LIKE ? OR p.address LIKE ? OR p.city LIKE ?)');
      final term = '%${search.trim()}%';
      args.addAll([term, term, term]);
    }

    // JOIN com users para trazer o nome de quem cadastrou.
    final rows = await (await database).rawQuery('''
      SELECT p.*, u.name AS owner_name
      FROM places p JOIN users u ON u.id = p.user_id
      WHERE ${where.join(' AND ')}
      ORDER BY p.name
    ''', args);
    return rows.map(Place.fromMap).toList();
  }

  /// READ (um só). null se o local não existe mais.
  Future<Place?> getPlace(int id) async {
    final rows = await (await database).rawQuery(
      '''
      SELECT p.*, u.name AS owner_name
      FROM places p JOIN users u ON u.id = p.user_id
      WHERE p.id = ?
    ''',
      [id],
    );
    return rows.isEmpty ? null : Place.fromMap(rows.first);
  }

  /// UPDATE. O `user_id` no WHERE garante que só o dono altera.
  /// Devolve quantas linhas mudaram (0 = não é o dono).
  Future<int> updatePlace(Place place) async => (await database).update(
    'places',
    place.toMap(),
    where: 'id = ? AND user_id = ?',
    whereArgs: [place.id, place.userId],
  );

  /// DELETE, também só para o dono. Devolve 0 se não for o dono.
  Future<int> deletePlace(int placeId, int userId) async =>
      (await database).delete(
        'places',
        where: 'id = ? AND user_id = ?',
        whereArgs: [placeId, userId],
      );

  // ------------------------------------------ Números da tela inicial

  /// Cidades que têm locais, em ordem alfabética (para o filtro).
  Future<List<String>> getCities() async {
    final rows = await (await database).rawQuery(
      'SELECT DISTINCT city FROM places ORDER BY city',
    );
    return [for (final row in rows) row['city'] as String];
  }

  /// Totais: {'total': 8, 'cidades': 4, 'has_libras': 8, ...}.
  Future<Map<String, int>> getStats() async {
    final row = (await (await database).rawQuery('''
      SELECT COUNT(*) AS total,
             COUNT(DISTINCT city) AS cidades,
             SUM(has_libras) AS has_libras,
             SUM(has_text_service) AS has_text_service,
             SUM(has_visual_panel) AS has_visual_panel
      FROM places
    ''')).first;
    return row.map((key, value) => MapEntry(key, (value as int?) ?? 0));
  }

  /// Quantos locais o usuário cadastrou (mostrado no perfil).
  Future<int> countPlacesOf(int userId) async {
    final rows = await (await database).rawQuery(
      'SELECT COUNT(*) AS total FROM places WHERE user_id = ?',
      [userId],
    );
    return rows.first['total'] as int;
  }
}
