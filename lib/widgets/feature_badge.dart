import 'package:flutter/material.dart';

import '../models/accessibility_feature.dart';

/// Selo de um recurso de acessibilidade: ícone + nome, na cor do recurso.
class FeatureBadge extends StatelessWidget {
  const FeatureBadge(this.feature, {super.key, this.compact = false});

  final AccessibilityFeature feature;

  /// Versão só com o ícone (com dica ao passar o mouse).
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final badge = Container(
      padding: EdgeInsets.symmetric(horizontal: compact ? 7 : 10, vertical: 6),
      decoration: BoxDecoration(
        color: feature.color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(feature.icon, size: 17, color: feature.color),
          if (!compact) ...[
            const SizedBox(width: 6),
            Text(
              feature.shortLabel,
              style: TextStyle(
                color: feature.color,
                fontWeight: FontWeight.w700,
                fontSize: 13,
              ),
            ),
          ],
        ],
      ),
    );

    return Semantics(
      label: feature.label,
      excludeSemantics: true,
      child: compact ? Tooltip(message: feature.label, child: badge) : badge,
    );
  }
}
