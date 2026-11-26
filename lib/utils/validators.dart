/// Validações dos formulários.
///
/// Cada função recebe o que foi digitado e devolve a mensagem de erro,
/// ou null quando está tudo certo (é o que o `validator:` do campo espera).
class Validators {
  static bool _empty(String? v) => v == null || v.trim().isEmpty;

  /// Campo obrigatório com um mínimo de letras. [campo] entra na frase:
  /// "Preencha o nome."
  static String? required(String? v, String campo, {int min = 1}) {
    if (_empty(v)) return 'Preencha $campo.';
    if (v!.trim().length < min) return 'Escreva pelo menos $min caracteres.';
    return null;
  }

  static String? email(String? v) {
    if (_empty(v)) return 'Preencha o e-mail.';
    if (!RegExp(r'^[\w.+-]+@[\w-]+(\.[\w-]+)+$').hasMatch(v!.trim())) {
      return 'Digite um e-mail válido, como nome@exemplo.com.';
    }
    return null;
  }

  static String? password(String? v) {
    if (v == null || v.isEmpty) return 'Preencha a senha.';
    if (v.length < 6) return 'A senha precisa ter pelo menos 6 caracteres.';
    return null;
  }

  static String? confirmPassword(String? v, String password) =>
      v == password ? null : 'As senhas não são iguais.';

  /// Número inteiro maior que zero (ex.: capacidade de pessoas).
  static String? positiveNumber(String? v, String campo) {
    if (_empty(v)) return 'Preencha $campo.';
    final numero = int.tryParse(v!.trim());
    final valido = numero != null && numero > 0;
    return valido ? null : 'Digite um número maior que zero.';
  }

  // ---- Campos opcionais: vazio pode; preenchido precisa estar certo ----

  static String? optionalEmail(String? v) => _empty(v) ? null : email(v);

  /// Telefone com DDD: 10 ou 11 números (0800 também vale).
  static String? optionalPhone(String? v) {
    if (_empty(v)) return null;
    final digits = v!.replaceAll(RegExp(r'\D'), '');
    return digits.length == 10 || digits.length == 11
        ? null
        : 'Digite com DDD, como (11) 91234-5678.';
  }

  static String? optionalWebsite(String? v) =>
      _empty(v) || (v!.contains('.') && !v.contains(' '))
      ? null
      : 'Digite um site válido, como www.exemplo.com.br.';
}
