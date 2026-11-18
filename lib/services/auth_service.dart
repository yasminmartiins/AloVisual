import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/app_user.dart';
import 'database_service.dart';

/// Erro com uma mensagem pronta para mostrar na tela.
class AuthException implements Exception {
  final String message;
  const AuthException(this.message);
}

/// Cadastro, login, logout, sessão e perfil.
///
/// Os usuários ficam na tabela `users`. A senha nunca é salva: guardamos
/// o hash SHA-256 de (salt + senha). O "salt" é um texto aleatório
/// diferente para cada usuário.
///
/// A sessão (quem está logado) fica no SharedPreferences, para a pessoa
/// continuar logada quando fechar e abrir o app.
class AuthService {
  /// Instância usada pelo app inteiro (os testes criam a sua).
  static AuthService instance = AuthService();

  AuthService({DatabaseService? database})
    : _db = database ?? DatabaseService.instance;

  final DatabaseService _db;
  AppUser? currentUser;

  bool get isLoggedIn => currentUser != null;

  /// Ao abrir o app: se alguém estava logado, recupera esse usuário.
  Future<void> restoreSession() async {
    final prefs = await SharedPreferences.getInstance();
    final id = prefs.getInt('user_id');
    if (id != null) currentUser = await _db.findUserById(id);
  }

  /// Cria a conta e já deixa o usuário logado.
  Future<void> register(String name, String email, String password) async {
    email = email.trim().toLowerCase();
    if (await _db.findUserByEmail(email) != null) {
      throw const AuthException('Este e-mail já está cadastrado.');
    }
    final salt = _newSalt();
    final id = await _db.insertUser(
      AppUser(
        name: name.trim(),
        email: email,
        passwordHash: hashPassword(password, salt),
        salt: salt,
      ),
    );
    await _startSession(id);
  }

  /// Confere e-mail e senha. A mensagem é a mesma nos dois casos para não
  /// revelar quais e-mails existem.
  Future<void> login(String email, String password) async {
    final user = await _db.findUserByEmail(email.trim().toLowerCase());
    if (user == null ||
        hashPassword(password, user.salt) != user.passwordHash) {
      throw const AuthException('E-mail ou senha incorretos.');
    }
    await _startSession(user.id!);
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('user_id');
    currentUser = null;
  }

  // ---------------------------------------------------------------- Perfil

  /// Muda nome e e-mail do usuário logado.
  Future<void> updateProfile(String name, String email) async {
    email = email.trim().toLowerCase();
    final other = await _db.findUserByEmail(email);
    if (other != null && other.id != currentUser!.id) {
      throw const AuthException('Este e-mail já está cadastrado.');
    }
    await _db.updateUser(currentUser!.id!, {
      'name': name.trim(),
      'email': email,
    });
    currentUser = await _db.findUserById(currentUser!.id!);
  }

  /// Troca a senha, conferindo antes a senha atual.
  Future<void> changePassword(
    String currentPassword,
    String newPassword,
  ) async {
    _checkPassword(currentPassword, 'A senha atual está incorreta.');
    final salt = _newSalt();
    await _db.updateUser(currentUser!.id!, {
      'password_hash': hashPassword(newPassword, salt),
      'salt': salt,
    });
    currentUser = await _db.findUserById(currentUser!.id!);
  }

  /// Exclui a conta (e os locais dela) depois de conferir a senha.
  Future<void> deleteAccount(String password) async {
    _checkPassword(password, 'Senha incorreta.');
    await _db.deleteUser(currentUser!.id!);
    await logout();
  }

  // ------------------------------------------------------ Funções de apoio

  Future<void> _startSession(int userId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('user_id', userId);
    currentUser = await _db.findUserById(userId);
  }

  void _checkPassword(String password, String errorMessage) {
    final user = currentUser!;
    if (hashPassword(password, user.salt) != user.passwordHash) {
      throw AuthException(errorMessage);
    }
  }

  /// 16 bytes aleatórios em texto (Base64).
  static String _newSalt() {
    final random = Random.secure();
    return base64Encode(List.generate(16, (_) => random.nextInt(256)));
  }

  /// SHA-256 de (salt + senha), em hexadecimal (64 caracteres).
  static String hashPassword(String password, String salt) =>
      sha256.convert(utf8.encode(salt + password)).toString();
}
