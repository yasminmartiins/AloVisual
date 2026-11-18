/// Validações dos formulários. Cada função recebe o texto digitado e
/// devolve a mensagem de erro, ou null quando o valor está correto
/// (é o formato que o `validator` do TextFormField espera).
class Validators {
  Validators._();

  static final _emailRegex = RegExp(r'^[\w.+-]+@[\w-]+(\.[\w-]+)+$');

  static bool _isEmpty(String? value) => value == null || value.trim().isEmpty;

  static String? name(String? value) =>
      minLength(value, 3, field: 'o seu nome');

  static String? email(String? value) {
    if (_isEmpty(value)) return 'Preencha o e-mail.';
    if (!_emailRegex.hasMatch(value!.trim())) {
      return 'Digite um e-mail válido, como nome@exemplo.com.';
    }
    return null;
  }

  static String? password(String? value) {
    if (value == null || value.isEmpty) return 'Preencha a senha.';
    if (value.length < 6) return 'A senha precisa ter pelo menos 6 caracteres.';
    return null;
  }

  static String? confirmPassword(String? value, String password) {
    if (value == null || value.isEmpty) return 'Repita a senha.';
    if (value != password) return 'As senhas não são iguais.';
    return null;
  }

  /// Site é opcional; se for preenchido, precisa parecer um endereço web.
  static String? optionalWebsite(String? value) {
    if (_isEmpty(value)) return null;
    final site = value!.trim();
    if (site.contains(' ') || !site.contains('.')) {
      return 'Digite um site válido, como www.exemplo.com.br.';
    }
    return null;
  }

  /// Telefone/WhatsApp opcional: se preenchido, precisa ter DDD + número
  /// (10 ou 11 dígitos; o 55 do Brasil é aceito na frente).
  static String? optionalPhone(String? value) {
    if (_isEmpty(value)) return null;
    final digits = onlyDigits(value!);
    final local = digits.startsWith('55') && digits.length > 11
        ? digits.substring(2)
        : digits;
    if (local.length < 10 || local.length > 11) {
      return 'Digite com DDD, como (11) 91234-5678.';
    }
    return null;
  }

  static String? optionalEmail(String? value) =>
      _isEmpty(value) ? null : email(value);

  static String onlyDigits(String value) => value.replaceAll(RegExp(r'\D'), '');

  /// Campo obrigatório com tamanho mínimo.
  /// [field] vai no meio da frase: "Preencha [field]." (ex.: "o endereço").
  static String? minLength(String? value, int min, {required String field}) {
    if (_isEmpty(value)) return 'Preencha $field.';
    if (value!.trim().length < min) {
      return 'Escreva pelo menos $min caracteres.';
    }
    return null;
  }
}
