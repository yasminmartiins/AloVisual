import 'package:flutter/material.dart';

import '../models/accessibility_feature.dart';
import '../theme/app_theme.dart';
import 'app_logo.dart';

/// Moldura das telas de login e cadastro.
/// - Notebook: painel da marca à esquerda e o formulário à direita.
/// - Celular: cabeçalho em degradê em cima e o formulário embaixo.
class AuthLayout extends StatelessWidget {
  const AuthLayout({super.key, required this.title, required this.child});

  final String title;
  final Widget child; // o formulário

  @override
  Widget build(BuildContext context) {
    final form = Padding(
      padding: const EdgeInsets.all(24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              title,
              style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 24),
            child,
          ],
        ),
      ),
    );

    if (context.isWide) {
      return Scaffold(
        body: Row(
          children: [
            const Expanded(child: _BrandPanel()),
            Expanded(
              child: Center(child: SingleChildScrollView(child: form)),
            ),
          ],
        ),
      );
    }

    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            const GradientHeader(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppLogo(light: true),
                    SizedBox(height: 20),
                    Text(
                      'Atendimento que se vê.',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            form,
          ],
        ),
      ),
    );
  }
}

/// Painel da marca (notebook): frase, explicação e os três recursos.
class _BrandPanel extends StatelessWidget {
  const _BrandPanel();

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(48),
      decoration: BoxDecoration(
        gradient: AppColors.gradient,
        borderRadius: BorderRadius.circular(32),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const AppLogo(size: 44, light: true),
          const SizedBox(height: 40),
          const Text(
            'Atendimento\nque se vê.',
            style: TextStyle(
              color: Colors.white,
              fontSize: 44,
              fontWeight: FontWeight.bold,
              height: 1.1,
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Encontre hospitais, bancos, museus e serviços públicos com '
            'atendimento acessível para pessoas surdas.',
            style: TextStyle(color: Colors.white70, fontSize: 18, height: 1.5),
          ),
          const SizedBox(height: 32),
          for (final feature in AccessibilityFeature.values)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                children: [
                  Icon(feature.icon, color: AppColors.amber),
                  const SizedBox(width: 12),
                  Text(
                    feature.label,
                    style: const TextStyle(color: Colors.white, fontSize: 16),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
