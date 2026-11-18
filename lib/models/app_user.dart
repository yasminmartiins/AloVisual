/// Usuário do app (tabela `users`).
///
/// A senha nunca é guardada: só o [passwordHash] (SHA-256) e o [salt]
/// aleatório usado para gerar esse hash.
class AppUser {
  final int? id;
  final String name;
  final String email;
  final String passwordHash;
  final String salt;

  const AppUser({
    this.id,
    required this.name,
    required this.email,
    required this.passwordHash,
    required this.salt,
  });

  /// Primeiro nome, para a saudação ("Olá, Yasmin").
  String get firstName => name.split(' ').first;

  /// Iniciais (até 2 letras), para o círculo do avatar ("YM").
  String get initials => name
      .split(' ')
      .where((parte) => parte.isNotEmpty)
      .take(2)
      .map((parte) => parte[0].toUpperCase())
      .join();

  /// Objeto -> linha do banco.
  Map<String, Object?> toMap() => {
    'name': name,
    'email': email,
    'password_hash': passwordHash,
    'salt': salt,
  };

  /// Linha do banco -> objeto.
  factory AppUser.fromMap(Map<String, Object?> map) => AppUser(
    id: map['id'] as int,
    name: map['name'] as String,
    email: map['email'] as String,
    passwordHash: map['password_hash'] as String,
    salt: map['salt'] as String,
  );
}
