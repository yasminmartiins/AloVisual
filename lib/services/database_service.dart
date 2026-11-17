import 'dart:math';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../models/accessibility_feature.dart';
import '../models/app_user.dart';
import '../models/place.dart';
import '../models/place_category.dart';

/// Acesso à base de dados SQLite.
///
/// Concentra todo o SQL do app: criação das tabelas e o CRUD de
/// usuários e locais. As telas nunca escrevem SQL; elas chamam os
/// métodos desta classe.
///
/// No Android o arquivo fica na pasta de bancos do app. No navegador
/// (Chrome) o sqflite usa SQLite compilado para WebAssembly e guarda os
/// dados no IndexedDB do navegador (veja main.dart).
class DatabaseService {
  /// Instância única usada pelo app. Os testes criam a sua própria,
  /// com banco em memória.
  static DatabaseService instance = DatabaseService();

  DatabaseService({String? path}) : _customPath = path;

  static const _fileName = 'alo_visual.db';
  static const _version = 1;

  final String? _customPath;
  Database? _db;

  Future<Database> get database async => _db ??= await _open();

  Future<Database> _open() async {
    final path = _customPath ??
        (kIsWeb ? _fileName : p.join(await getDatabasesPath(), _fileName));

    return openDatabase(
      path,
      version: _version,
      // Liga as chaves estrangeiras: apagar um usuário apaga os locais dele.
      onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
      onCreate: (db, version) async {
        await _createTables(db);
        await _insertSampleData(db);
      },
      // Roda quando _version aumenta, em quem já tem o banco criado.
      // Exemplo, se a versão 2 acrescentar o telefone do local:
      //   if (oldVersion < 2) {
      //     await db.execute('ALTER TABLE places ADD COLUMN phone TEXT');
      //   }
      onUpgrade: (db, oldVersion, newVersion) async {},
    );
  }

  Future<void> close() async {
    await _db?.close();
    _db = null;
  }

  // ---------------------------------------------------------------------
  // Criação das tabelas
  // ---------------------------------------------------------------------

  Future<void> _createTables(Database db) async {
    await db.execute('''
      CREATE TABLE users (
        id            INTEGER PRIMARY KEY AUTOINCREMENT,
        name          TEXT    NOT NULL,
        email         TEXT    NOT NULL UNIQUE,
        password_hash TEXT    NOT NULL,
        salt          TEXT    NOT NULL,
        created_at    TEXT    NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE places (
        id               INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id          INTEGER NOT NULL REFERENCES users (id) ON DELETE CASCADE,
        name             TEXT    NOT NULL,
        category         TEXT    NOT NULL,
        address          TEXT    NOT NULL,
        has_libras       INTEGER NOT NULL DEFAULT 0,
        has_text_service INTEGER NOT NULL DEFAULT 0,
        has_visual_panel INTEGER NOT NULL DEFAULT 0,
        description      TEXT    NOT NULL,
        created_at       TEXT    NOT NULL,
        updated_at       TEXT    NOT NULL
      )
    ''');

    await db.execute('CREATE INDEX idx_places_user ON places (user_id)');
  }

  /// Alguns locais de exemplo, para a tela inicial não abrir vazia.
  /// Pertencem a um usuário "Equipe AlôVisual" que não tem senha válida
  /// (ninguém consegue entrar com ele), então ninguém pode editá-los.
  Future<void> _insertSampleData(Database db) async {
    final now = DateTime.now();
    final teamId = await db.insert('users', {
      'name': 'Equipe AlôVisual',
      'email': 'equipe@alovisual.app',
      'password_hash': 'conta-sem-acesso',
      'salt': Random.secure().nextInt(1000000000).toString(),
      'created_at': now.toIso8601String(),
    });

    final samples = [
      Place(
        userId: teamId,
        name: 'Hospital Municipal Central',
        category: PlaceCategory.saude,
        address: 'Av. Brasil, 1500 - Centro',
        hasLibras: true,
        hasTextService: true,
        hasVisualPanel: true,
        description: 'Para ser atendido nesta unidade, não é necessário '
            'ligar; basta enviar uma mensagem no WhatsApp da recepção e '
            'aguardar a chamada no painel.',
        createdAt: now,
        updatedAt: now,
      ),
      Place(
        userId: teamId,
        name: 'Central de Atendimento ao Cidadão',
        category: PlaceCategory.servicoPublico,
        address: 'Rua XV de Novembro, 300 - Centro',
        hasLibras: true,
        hasTextService: false,
        hasVisualPanel: true,
        description: 'O intérprete de Libras atende de segunda a sexta, '
            'das 8h às 14h. Retire a senha na entrada e acompanhe a '
            'chamada no painel luminoso.',
        createdAt: now,
        updatedAt: now,
      ),
      Place(
        userId: teamId,
        name: 'Agência Bancária Jardim',
        category: PlaceCategory.banco,
        address: 'Rua das Palmeiras, 45 - Jardim América',
        hasLibras: false,
        hasTextService: true,
        hasVisualPanel: false,
        description: 'Não é preciso falar com o atendente. Envie uma '
            'mensagem de texto pelo aplicativo do banco e leve um '
            'documento com foto.',
        createdAt: now,
        updatedAt: now,
      ),
    ];

    for (final place in samples) {
      await db.insert('places', place.toMap()..remove('id'));
    }
  }

  // ---------------------------------------------------------------------
  // Usuários
  // ---------------------------------------------------------------------

  /// Insere o usuário e devolve o id gerado.
  /// Lança [DatabaseException] se o e-mail já existir (coluna UNIQUE).
  Future<int> insertUser(AppUser user) async {
    final db = await database;
    return db.insert('users', user.toMap()..remove('id'));
  }

  Future<AppUser?> findUserByEmail(String email) async {
    final db = await database;
    final rows = await db.query(
      'users',
      where: 'email = ?',
      whereArgs: [email],
      limit: 1,
    );
    return rows.isEmpty ? null : AppUser.fromMap(rows.first);
  }

  Future<AppUser?> findUserById(int id) async {
    final db = await database;
    final rows =
        await db.query('users', where: 'id = ?', whereArgs: [id], limit: 1);
    return rows.isEmpty ? null : AppUser.fromMap(rows.first);
  }

  // ---------------------------------------------------------------------
  // Locais (CRUD)
  // ---------------------------------------------------------------------

  /// CREATE: insere um local e devolve o id gerado.
  Future<int> insertPlace(Place place) async {
    final db = await database;
    return db.insert('places', place.toMap()..remove('id'));
  }

  /// READ: lista os locais, já com o nome de quem cadastrou.
  ///
  /// - [features]: só traz locais que tenham TODOS os recursos marcados.
  /// - [onlyUserId]: só traz os locais cadastrados por esse usuário.
  /// - [search]: procura no nome e no endereço.
  Future<List<Place>> getPlaces({
    Set<AccessibilityFeature> features = const {},
    int? onlyUserId,
    String search = '',
  }) async {
    final db = await database;
    final where = <String>[];
    final args = <Object?>[];

    for (final feature in features) {
      where.add('p.${feature.column} = 1');
    }
    if (onlyUserId != null) {
      where.add('p.user_id = ?');
      args.add(onlyUserId);
    }
    final term = search.trim();
    if (term.isNotEmpty) {
      where.add('(p.name LIKE ? OR p.address LIKE ?)');
      args.addAll(['%$term%', '%$term%']);
    }

    final rows = await db.rawQuery('''
      SELECT p.*, u.name AS owner_name
      FROM places p
      JOIN users u ON u.id = p.user_id
      ${where.isEmpty ? '' : 'WHERE ${where.join(' AND ')}'}
      ORDER BY p.name COLLATE NOCASE
    ''', args);

    return rows.map(Place.fromMap).toList();
  }

  /// READ: busca um local pelo id (ou null se não existir mais).
  Future<Place?> getPlaceById(int id) async {
    final db = await database;
    final rows = await db.rawQuery('''
      SELECT p.*, u.name AS owner_name
      FROM places p
      JOIN users u ON u.id = p.user_id
      WHERE p.id = ?
    ''', [id]);
    return rows.isEmpty ? null : Place.fromMap(rows.first);
  }

  /// UPDATE: atualiza o local. O `user_id` no WHERE garante que só o dono
  /// consegue alterar. Devolve quantas linhas mudaram (0 = não permitido).
  Future<int> updatePlace(Place place) async {
    final db = await database;
    final values = place.toMap()
      ..remove('id')
      ..remove('user_id')
      ..remove('created_at');
    return db.update(
      'places',
      values,
      where: 'id = ? AND user_id = ?',
      whereArgs: [place.id, place.userId],
    );
  }

  /// DELETE: exclui o local, também só se pertencer ao usuário.
  Future<int> deletePlace({required int placeId, required int userId}) async {
    final db = await database;
    return db.delete(
      'places',
      where: 'id = ? AND user_id = ?',
      whereArgs: [placeId, userId],
    );
  }
}
