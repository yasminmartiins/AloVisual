import 'package:flutter/material.dart';

/// Temas das linhas do quadro "Ver em Libras". Cada um tem um rótulo
/// curto (palavra-chave) e um ícone.
enum GlosaTopic {
  libras('LIBRAS', Icons.sign_language),
  chamar('CHAMAR', Icons.forum_outlined),
  ligacao('LIGAÇÃO', Icons.call_outlined),
  esperar('ESPERAR', Icons.visibility_outlined),
  agendar('AGENDAR', Icons.event_outlined),
  horario('HORÁRIO', Icons.schedule),
  documento('DOCUMENTO', Icons.badge_outlined),
  fila('FILA', Icons.groups_outlined),
  local('LOCAL', Icons.place_outlined),
  info('INFO', Icons.arrow_forward);

  const GlosaTopic(this.label, this.icon);

  final String label;
  final IconData icon;
}

/// Uma linha do quadro "Ver em Libras", por exemplo:
///
///     CHAMAR: WHATSAPP RECEPÇÃO MENSAGEM ENVIAR
///
/// [topic] = chamar, [content] = WHATSAPP RECEPÇÃO ...
/// [negated] indica que o trecho tinha negação ("não", "sem", "nunca");
/// na tela ele aparece em vermelho, com um ícone de proibido.
class GlosaLine {
  final GlosaTopic topic;
  final String content;
  final bool negated;

  const GlosaLine({
    required this.topic,
    required this.content,
    this.negated = false,
  });

  String get label => topic.label;

  @override
  String toString() {
    final prefix = negated ? '(não) ' : '';
    return content.isEmpty ? '$prefix$label' : '$prefix$label: $content';
  }

  @override
  bool operator ==(Object other) =>
      other is GlosaLine &&
      other.topic == topic &&
      other.content == content &&
      other.negated == negated;

  @override
  int get hashCode => Object.hash(topic, content, negated);
}
