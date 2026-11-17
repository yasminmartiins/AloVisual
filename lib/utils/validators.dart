/// Validações dos formulários. Cada função recebe o texto digitado e
/// devolve a mensagem de erro, ou null quando o valor está correto
/// (é o formato que o `validator` do TextFormField espera).
class Validators {
  Validators._();

  static final _emailRegex = RegExp(r'^[\w.+-]+@[\w-]+(\.[\w-]+)+$');

  static String? required(String? value, {String field = 'Este campo'}) {
    if (value == null || value.trim().isEmpty) {
      return '$field é obrigatório.';
    }
    return null;
  }

  static String? name(String? value) {
    final empty = required(value, field: 'O nome');
    if (empty != null) return empty;
    if (value!.trim().length < 3) return 'Digite pelo menos 3 letras.';
    return null;
  }

  static String? email(String? value) {
    final empty = required(value, field: 'O e-mail');
    if (empty != null) return empty;
    if (!_emailRegex.hasMatch(value!.trim())) {
      return 'Digite um e-mail válido, como nome@exemplo.com.';
    }
    return null;
  }

  static String? password(String? value) {
    if (value == null || value.isEmpty) return 'A senha é obrigatória.';
    if (value.length < 6) return 'A senha precisa ter pelo menos 6 caracteres.';
    return null;
  }

  static String? confirmPassword(String? value, String password) {
    if (value == null || value.isEmpty) return 'Repita a senha.';
    if (value != password) return 'As senhas não são iguais.';
    return null;
  }

  static String? minLength(String? value, int min, {required String field}) {
    final empty = required(value, field: field);
    if (empty != null) return empty;
    if (value!.trim().length < min) {
      return '$field precisa ter pelo menos $min caracteres.';
    }
    return null;
  }
}
