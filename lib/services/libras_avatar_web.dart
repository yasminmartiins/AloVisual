// Versão web: conversa com a ponte `window.aloVisualLibras`, criada em
// web/index.html, que controla o widget do VLibras.
import 'dart:js_interop';

@JS('aloVisualLibras')
external _Bridge? get _bridge;

extension type _Bridge(JSObject _) implements JSObject {
  external JSBoolean available();
  external JSPromise<JSBoolean> play(JSString text);
}

bool isAvailable() => _bridge?.available().toDart ?? false;

Future<bool> play(String text) async {
  final bridge = _bridge;
  if (bridge == null) return false;
  final ok = await bridge.play(text.toJS).toDart;
  return ok.toDart;
}
