import 'package:flutter/material.dart';

/// Recursos de acessibilidade que um local pode oferecer.
///
/// Cada recurso vira um selo (badge) colorido no card e um filtro na
/// tela inicial. Para criar um recurso novo, acrescente um item aqui,
/// uma coluna na tabela `places` (DatabaseService) e um campo em Place.
enum AccessibilityFeature {
  libras(
    emoji: '🤟',
    label: 'Intérprete de Libras',
    shortLabel: 'Libras',
    column: 'has_libras',
    color: Color(0xFF6A1B9A),
  ),
  texto(
    emoji: '💬',
    label: 'Atendimento por WhatsApp / Texto',
    shortLabel: 'WhatsApp / Texto',
    column: 'has_text_service',
    color: Color(0xFF1B7F3B),
  ),
  painel(
    emoji: '👀',
    label: 'Painel visual / Senha luminosa',
    shortLabel: 'Painel visual',
    column: 'has_visual_panel',
    color: Color(0xFFB45309),
  );

  const AccessibilityFeature({
    required this.emoji,
    required this.label,
    required this.shortLabel,
    required this.column,
    required this.color,
  });

  final String emoji;

  /// Nome completo, usado no formulário e nos detalhes.
  final String label;

  /// Nome curto, usado nos selos e nos filtros.
  final String shortLabel;

  /// Nome da coluna correspondente na tabela `places`.
  final String column;

  final Color color;
}
