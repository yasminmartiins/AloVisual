import 'package:flutter/material.dart';

/// Recursos de acessibilidade que um local pode ter.
///
/// Cada um vira um selo no card, um filtro na tela inicial e uma opção
/// no formulário. Para criar um recurso novo: acrescente aqui, crie a
/// coluna na tabela `places` (database_service.dart) e o campo em Place.
enum AccessibilityFeature {
  // Ordem dos valores: ícone, nome completo, nome curto, explicação,
  // coluna no banco e cor.
  libras(
    Icons.sign_language,
    'Atendimento em Libras',
    'Libras',
    'Intérprete (presencial ou por vídeo) ou equipe que sinaliza',
    'has_libras',
    Color(0xFF7C3AED),
  ),
  texto(
    Icons.forum_outlined,
    'Atendimento por texto',
    'WhatsApp / Texto',
    'WhatsApp, SMS ou chat, sem precisar ligar',
    'has_text_service',
    Color(0xFF0F8A5F),
  ),
  painel(
    Icons.tv_outlined,
    'Painel visual',
    'Painel visual',
    'Senha luminosa ou chamada na tela',
    'has_visual_panel',
    Color(0xFFD9480F),
  );

  const AccessibilityFeature(
    this.icon,
    this.label,
    this.shortLabel,
    this.hint,
    this.column,
    this.color,
  );

  final IconData icon;
  final String label;
  final String shortLabel;
  final String hint;
  final String column;
  final Color color;
}
