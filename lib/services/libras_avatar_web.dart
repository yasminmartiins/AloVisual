// Versão para o navegador: chama a função `aloVisualLibras.play`, criada
// em web/index.html, que abre o avatar do VLibras e traduz o texto.
import 'dart:js_interop';

@JS('aloVisualLibras.play')
external JSPromise<JSBoolean> _play(JSString texto);

Future<bool> play(String texto) async =>
    (await _play(texto.toJS).toDart).toDart;
