import 'package:flutter/material.dart';

/// Recursos de acessibilidade que um local pode oferecer.
///
/// Cada recurso vira um selo colorido no card, um filtro na tela inicial
/// e uma opção no formulário. Para criar um recurso novo, acrescente um
/// item aqui, uma coluna na tabela `places` (DatabaseService) e um campo
/// em Place.
enum AccessibilityFeature {
  libras(
    icon: Icons.sign_language,
    label: 'Atendimento em Libras',
    shortLabel: 'Libras',
    hint: 'Intérprete (presencial ou por vídeo) ou equipe que sinaliza',
    column: 'has_libras',
    color: Color(0xFF7C3AED),
  ),
  texto(
    icon: Icons.forum_outlined,
    label: 'Atendimento por texto',
    shortLabel: 'WhatsApp / Texto',
    hint: 'WhatsApp, SMS ou chat, sem precisar ligar',
    column: 'has_text_service',
    color: Color(0xFF0F8A5F),
  ),
  painel(
    icon: Icons.tv_outlined,
    label: 'Painel visual',
    shortLabel: 'Painel visual',
    hint: 'Senha luminosa ou chamada na tela',
    column: 'has_visual_panel',
    color: Color(0xFFD9480F),
  );

  const AccessibilityFeature({
    required this.icon,
    required this.label,
    required this.shortLabel,
    required this.hint,
    required this.column,
    required this.color,
  });

  final IconData icon;

  /// Nome completo, usado no formulário e nos detalhes.
  final String label;

  /// Nome curto, usado nos selos e nos filtros.
  final String shortLabel;

  /// Explicação curta do que conta como esse recurso.
  final String hint;

  /// Nome da coluna correspondente na tabela `places`.
  final String column;

  final Color color;
}
