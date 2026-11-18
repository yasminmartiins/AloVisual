import 'package:flutter/material.dart';

/// Temas das linhas de palavras-chave, cada um com rótulo e ícone.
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

/// Uma linha do quadro de palavras-chave. Ex.:
///   topic = chamar, content = "WHATSAPP RECEPÇÃO MENSAGEM ENVIAR"
/// [negated] = o trecho tinha "não"/"sem"/"nunca" (aparece em vermelho).
class GlosaLine {
  final GlosaTopic topic;
  final String content;
  final bool negated;

  const GlosaLine(this.topic, this.content, {this.negated = false});

  /// Texto da linha, usado nos testes. Ex.: "(não) LIGAÇÃO: NÃO PRECISAR".
  @override
  String toString() => '${negated ? '(não) ' : ''}${topic.label}: $content';
}
