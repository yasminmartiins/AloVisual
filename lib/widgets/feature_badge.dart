import 'package:flutter/material.dart';

import '../models/accessibility_feature.dart';

/// Selo colorido de um recurso de acessibilidade, ex.: "🤟 Libras".
class FeatureBadge extends StatelessWidget {
  const FeatureBadge(this.feature, {super.key, this.large = false});

  final AccessibilityFeature feature;

  /// Versão maior, usada na tela de detalhes, com o nome completo.
  final bool large;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: feature.label,
      excludeSemantics: true,
      child: Container(
        padding: EdgeInsets.symmetric(
            horizontal: large ? 14 : 10, vertical: large ? 10 : 5),
        decoration: BoxDecoration(
          color: feature.color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: feature.color.withValues(alpha: 0.6)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(feature.emoji, style: TextStyle(fontSize: large ? 20 : 14)),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                large ? feature.label : feature.shortLabel,
                style: TextStyle(
                  color: feature.color,
                  fontWeight: FontWeight.w700,
                  fontSize: large ? 15 : 13,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
