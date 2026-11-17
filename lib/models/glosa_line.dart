/// Uma linha do quadro "Ver em Libras", por exemplo:
///
///     💬 CHAMAR: WHATSAPP RECEPÇÃO MENSAGEM ENVIAR
///
/// [icon] = 💬, [label] = CHAMAR, [content] = WHATSAPP RECEPÇÃO ...
class GlosaLine {
  final String icon;
  final String label;
  final String content;

  const GlosaLine({
    required this.icon,
    required this.label,
    required this.content,
  });

  @override
  String toString() =>
      content.isEmpty ? '$icon $label' : '$icon $label: $content';

  @override
  bool operator ==(Object other) =>
      other is GlosaLine &&
      other.icon == icon &&
      other.label == label &&
      other.content == content;

  @override
  int get hashCode => Object.hash(icon, label, content);
}
