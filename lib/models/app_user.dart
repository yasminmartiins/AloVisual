/// Usuário do aplicativo, como fica salvo na tabela `users`.
///
/// A senha nunca é guardada: guardamos só o [passwordHash] (resultado
/// do SHA-256) e o [salt] aleatório usado para gerar esse hash.
class AppUser {
  final int? id;
  final String name;
  final String email;
  final String passwordHash;
  final String salt;
  final DateTime createdAt;

  const AppUser({
    this.id,
    required this.name,
    required this.email,
    required this.passwordHash,
    required this.salt,
    required this.createdAt,
  });

  /// Primeiro nome, usado na saudação da tela inicial.
  String get firstName => name.trim().split(RegExp(r'\s+')).first;

  /// Converte o objeto em um Map para gravar no SQLite.
  Map<String, Object?> toMap() => {
        'id': id,
        'name': name,
        'email': email,
        'password_hash': passwordHash,
        'salt': salt,
        'created_at': createdAt.toIso8601String(),
      };

  /// Cria o objeto a partir de uma linha lida do SQLite.
  factory AppUser.fromMap(Map<String, Object?> map) => AppUser(
        id: map['id'] as int?,
        name: map['name'] as String,
        email: map['email'] as String,
        passwordHash: map['password_hash'] as String,
        salt: map['salt'] as String,
        createdAt: DateTime.parse(map['created_at'] as String),
      );
}
