// Import condicional: no navegador usa libras_avatar_web.dart (VLibras);
// no Android e nos testes usa libras_avatar_stub.dart (sem avatar).
import 'libras_avatar_stub.dart'
    if (dart.library.js_interop) 'libras_avatar_web.dart'
    as plataforma;

/// Avatar 3D que faz os sinais em Libras (VLibras, do Governo Federal).
///
/// O script do VLibras é carregado em web/index.html. O texto em
/// português vai para o VLibras e o avatar sinaliza no canto da tela.
/// Precisa de internet; sem ela, a tela oferece as palavras-chave.
class LibrasAvatarService {
  /// Mostra o [texto] em Libras. Devolve false se não conseguiu.
  static Future<bool> play(String texto) async {
    try {
      return await plataforma.play(texto);
    } catch (_) {
      return false; // sem internet ou o VLibras não carregou
    }
  }
}
