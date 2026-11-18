import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart' show DatabaseException;

import '../models/app_user.dart';
import 'database_service.dart';

/// Erro de autenticação com uma mensagem pronta para mostrar ao usuário.
class AuthException implements Exception {
  final String message;
  const AuthException(this.message);

  @override
  String toString() => message;
}

/// Cadastro, login, logout e sessão do usuário.
///
/// Os usuários ficam na tabela `users` do SQLite. A senha é guardada
/// como hash SHA-256 com "salt" (um valor aleatório por usuário), repetido
/// várias vezes, para que nem quem abrir o banco consiga ler as senhas.
///
/// A sessão (quem está logado) é lembrada no SharedPreferences, para o
/// usuário continuar logado ao fechar e abrir o app.
///
/// É um [ChangeNotifier]: as telas podem ouvir mudanças de login/logout.
class AuthService extends ChangeNotifier {
  static AuthService instance = AuthService();

  AuthService({DatabaseService? database})
    : _database = database ?? DatabaseService.instance;

  final DatabaseService _database;

  static const _sessionKey = 'session_user_id';
  static const _hashRounds = 10000;

  AppUser? _currentUser;

  AppUser? get currentUser => _currentUser;
  bool get isLoggedIn => _currentUser != null;

  /// Chamado ao abrir o app: se havia alguém logado, recupera o usuário.
  Future<void> restoreSession() async {
    final prefs = await SharedPreferences.getInstance();
    final userId = prefs.getInt(_sessionKey);
    if (userId == null) return;

    final user = await _database.findUserById(userId);
    if (user == null) {
      await prefs.remove(_sessionKey); // usuário não existe mais
      return;
    }
    _currentUser = user;
    notifyListeners();
  }

  /// Cria a conta e já deixa o usuário logado.
  Future<AppUser> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final normalizedEmail = normalizeEmail(email);

    if (await _database.findUserByEmail(normalizedEmail) != null) {
      throw const AuthException('Este e-mail já está cadastrado.');
    }

    final salt = generateSalt();
    final user = AppUser(
      name: name.trim(),
      email: normalizedEmail,
      passwordHash: hashPassword(password, salt),
      salt: salt,
      createdAt: DateTime.now(),
    );

    try {
      final id = await _database.insertUser(user);
      final saved = await _database.findUserById(id);
      await _startSession(saved!);
      return saved;
    } on DatabaseException catch (e) {
      if (e.isUniqueConstraintError()) {
        throw const AuthException('Este e-mail já está cadastrado.');
      }
      throw const AuthException(
        'Não foi possível criar a conta. Tente de novo.',
      );
    }
  }

  /// Confere e-mail e senha. A mensagem de erro é a mesma para e-mail
  /// inexistente e senha errada, para não revelar quais e-mails existem.
  Future<AppUser> login({
    required String email,
    required String password,
  }) async {
    final user = await _database.findUserByEmail(normalizeEmail(email));
    if (user == null ||
        hashPassword(password, user.salt) != user.passwordHash) {
      throw const AuthException('E-mail ou senha incorretos.');
    }
    await _startSession(user);
    return user;
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_sessionKey);
    _currentUser = null;
    notifyListeners();
  }

  Future<void> _startSession(AppUser user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_sessionKey, user.id!);
    _currentUser = user;
    notifyListeners();
  }

  // ---------------------------------------------------------------------
  // Perfil
  // ---------------------------------------------------------------------

  /// Muda nome e e-mail do usuário logado.
  Future<void> updateProfile({
    required String name,
    required String email,
  }) async {
    final user = _requireUser();
    final normalizedEmail = normalizeEmail(email);

    final other = await _database.findUserByEmail(normalizedEmail);
    if (other != null && other.id != user.id) {
      throw const AuthException('Este e-mail já está cadastrado.');
    }
    try {
      await _database.updateUserProfile(
        id: user.id!,
        name: name.trim(),
        email: normalizedEmail,
      );
    } on DatabaseException {
      throw const AuthException('Não foi possível salvar. Tente de novo.');
    }
    _currentUser = await _database.findUserById(user.id!);
    notifyListeners();
  }

  /// Troca a senha, conferindo antes a senha atual.
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    final user = _requireUser();
    if (hashPassword(currentPassword, user.salt) != user.passwordHash) {
      throw const AuthException('A senha atual está incorreta.');
    }
    final salt = generateSalt();
    await _database.updateUserPassword(
      id: user.id!,
      passwordHash: hashPassword(newPassword, salt),
      salt: salt,
    );
    _currentUser = await _database.findUserById(user.id!);
    notifyListeners();
  }

  /// Exclui a conta (e os locais dela), depois de conferir a senha.
  Future<void> deleteAccount({required String password}) async {
    final user = _requireUser();
    if (hashPassword(password, user.salt) != user.passwordHash) {
      throw const AuthException('Senha incorreta.');
    }
    await _database.deleteUser(user.id!);
    await logout();
  }

  AppUser _requireUser() {
    final user = _currentUser;
    if (user == null) throw const AuthException('Entre na sua conta de novo.');
    return user;
  }

  // ---------------------------------------------------------------------
  // Funções de apoio (estáticas para poderem ser testadas sozinhas)
  // ---------------------------------------------------------------------

  static String normalizeEmail(String email) => email.trim().toLowerCase();

  /// 16 bytes aleatórios, em Base64.
  static String generateSalt() {
    final random = Random.secure();
    final bytes = List<int>.generate(16, (_) => random.nextInt(256));
    return base64UrlEncode(bytes);
  }

  /// SHA-256 de (salt + senha), repetido [_hashRounds] vezes.
  /// Repetir deixa cada tentativa de adivinhar a senha mais lenta.
  static String hashPassword(String password, String salt) {
    final saltBytes = utf8.encode(salt);
    var digest = sha256.convert([...saltBytes, ...utf8.encode(password)]);
    for (var i = 1; i < _hashRounds; i++) {
      digest = sha256.convert([...digest.bytes, ...saltBytes]);
    }
    return digest.toString();
  }
}
