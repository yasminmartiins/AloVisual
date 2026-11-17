import 'package:flutter/material.dart';

/// Marca do app: ícone de mão em Libras + nome "AlôVisual".
class AppLogo extends StatelessWidget {
  const AppLogo({super.key, this.subtitle});

  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Container(
          width: 76,
          height: 76,
          decoration: BoxDecoration(
            color: theme.colorScheme.primary,
            borderRadius: BorderRadius.circular(22),
          ),
          child: Icon(Icons.sign_language,
              size: 44, color: theme.colorScheme.onPrimary),
        ),
        const SizedBox(height: 12),
        Text('AlôVisual',
            style: theme.textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.w800, color: theme.colorScheme.primary)),
        if (subtitle != null) ...[
          const SizedBox(height: 4),
          Text(subtitle!,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyLarge
                  ?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
        ],
      ],
    );
  }
}
