import 'package:flutter/material.dart';

import '../services/glosa_service.dart';
import '../theme/app_theme.dart';
import '../utils/responsive.dart';
import 'app_logo.dart';
import 'waves.dart';
import 'libras_description.dart';

/// Moldura das telas de login e cadastro.
///
/// - Notebook: tela dividida. À esquerda, a vitrine da marca (com um
///   exemplo real do "Ver em Libras"); à direita, o formulário.
/// - Celular: cabeçalho em degradê e o formulário num cartão por cima.
class AuthLayout extends StatelessWidget {
  const AuthLayout({
    super.key,
    required this.title,
    required this.subtitle,
    required this.child,
  });

  final String title;
  final String subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final form = _FormArea(title: title, subtitle: subtitle, child: child);

    if (context.screenSize == ScreenSize.expanded) {
      return Scaffold(
        body: Row(
          children: [
            const Expanded(flex: 11, child: _BrandShowcase()),
            Expanded(
              flex: 9,
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 48,
                    vertical: 32,
                  ),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 420),
                    child: form,
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    }

    // Celular e tablet
    return Scaffold(
      body: SingleChildScrollView(
        child: Stack(
          children: [
            Container(
              width: double.infinity,
              height: 300,
              decoration: const BoxDecoration(
                gradient: AppColors.brandGradient,
                borderRadius: BorderRadius.vertical(
                  bottom: Radius.circular(36),
                ),
              ),
              child: Stack(
                children: [
                  Positioned(right: 0, top: 0, child: const Waves(width: 260)),
                  SafeArea(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const AppLogo(size: 40, light: true),
                          const SizedBox(height: 20),
                          Text(
                            'Atendimento que\nse vê.',
                            style: Theme.of(context).textTheme.headlineMedium
                                ?.copyWith(color: Colors.white),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            SafeArea(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 480),
                  child: Container(
                    margin: const EdgeInsets.fromLTRB(16, 190, 16, 24),
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(28),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.indigoDark.withValues(alpha: 0.12),
                          blurRadius: 32,
                          offset: const Offset(0, 12),
                        ),
                      ],
                    ),
                    child: form,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FormArea extends StatelessWidget {
  const _FormArea({
    required this.title,
    required this.subtitle,
    required this.child,
  });

  final String title;
  final String subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (context.isExpanded) ...[
          const Align(
            alignment: Alignment.centerLeft,
            child: AppLogo(size: 36),
          ),
          const SizedBox(height: 40),
        ],
        Text(title, style: theme.textTheme.headlineSmall),
        const SizedBox(height: 6),
        Text(
          subtitle,
          style: theme.textTheme.bodyLarge?.copyWith(color: AppColors.muted),
        ),
        const SizedBox(height: 24),
        child,
      ],
    );
  }
}

/// Painel da marca no notebook: frase de impacto, os três recursos e uma
/// demonstração do "Ver em Libras" gerada pelo próprio GlosaService.
class _BrandShowcase extends StatelessWidget {
  const _BrandShowcase();

  static const _example =
      'Não é necessário ligar; basta enviar uma mensagem no WhatsApp '
      'da recepção e aguardar a chamada no painel.';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      margin: const EdgeInsets.all(16),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        gradient: AppColors.brandGradient,
        borderRadius: BorderRadius.circular(32),
      ),
      child: Stack(
        children: [
          Positioned(right: 0, top: 0, child: const Waves(width: 420)),
          // Rola se a janela for baixa; se sobrar espaço, centraliza.
          LayoutBuilder(
            builder: (context, constraints) => SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: IntrinsicHeight(child: _content(theme)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _content(ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.all(48),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const AppLogo(size: 44, light: true),
          const Spacer(),
          Text(
            'Atendimento\nque se vê.',
            style: theme.textTheme.displaySmall?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w700,
              height: 1.05,
              letterSpacing: -1,
            ),
          ),
          const SizedBox(height: 16),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: Text(
              'Encontre hospitais, bancos, museus e serviços públicos com '
              'intérprete de Libras, atendimento por mensagem e painel visual.',
              style: theme.textTheme.titleMedium?.copyWith(
                color: Colors.white.withValues(alpha: 0.85),
                fontWeight: FontWeight.w400,
                height: 1.5,
              ),
            ),
          ),
          const SizedBox(height: 32),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: Colors.white24),
                  ),
                  child: Text(
                    '“$_example”',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      height: 1.5,
                    ),
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 8, horizontal: 20),
                  child: Icon(Icons.south, color: AppColors.amber),
                ),
                GlosaPanel(lines: GlosaService.convert(_example), dense: true),
              ],
            ),
          ),
          const Spacer(),
        ],
      ),
    );
  }
}
