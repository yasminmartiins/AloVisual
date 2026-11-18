// Escolhe a implementação certa: na web usa o VLibras; nas outras
// plataformas, uma versão que só avisa que o avatar não está disponível.
import 'libras_avatar_stub.dart'
    if (dart.library.js_interop) 'libras_avatar_web.dart'
    as impl;

/// Avatar 3D que faz os sinais em Libras.
///
/// Usa o VLibras, tradutor oficial do Governo Federal: o texto em
/// português vai para o serviço do VLibras e o avatar (Ícaro, Hosana ou
/// Guga) sinaliza na tela. O script é carregado em web/index.html.
///
/// Precisa de internet. Sem ela (ou fora do navegador), o app mostra as
/// palavras-chave geradas pelo GlosaService.
class LibrasAvatarService {
  LibrasAvatarService._();

  /// true quando o VLibras foi carregado nesta plataforma.
  static bool get isAvailable => impl.isAvailable();

  /// Abre o avatar e traduz o [text]. Devolve false se não conseguiu.
  static Future<bool> play(String text) async {
    if (text.trim().isEmpty || !isAvailable) return false;
    try {
      return await impl.play(text.trim());
    } catch (_) {
      return false;
    }
  }
}
