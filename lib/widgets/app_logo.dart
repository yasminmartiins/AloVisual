import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../theme/app_theme.dart';

/// Logo do app: símbolo em SVG (balão com um olho) + o nome "AlôVisual".
/// [light] = texto claro, para usar sobre fundo escuro.
class AppLogo extends StatelessWidget {
  const AppLogo({super.key, this.size = 40, this.light = false});

  final double size;
  final bool light;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SvgPicture.asset('assets/svg/logo.svg', width: size, height: size),
        SizedBox(width: size * 0.3),
        Text.rich(
          TextSpan(
            children: [
              TextSpan(
                text: 'Alô',
                style: TextStyle(color: light ? Colors.white : AppColors.ink),
              ),
              TextSpan(
                text: 'Visual',
                style: TextStyle(
                  color: light ? AppColors.amber : AppColors.indigo,
                ),
              ),
            ],
          ),
          style: TextStyle(fontSize: size * 0.55, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }
}

/// Cabeçalho em degradê com ondas decorativas (usado no login, na tela
/// inicial e no perfil).
class GradientHeader extends StatelessWidget {
  const GradientHeader({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      clipBehavior: Clip.antiAlias,
      decoration: const BoxDecoration(
        gradient: AppColors.gradient,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(32)),
      ),
      child: Stack(
        children: [
          // Ondas (assets/svg/waves.svg), só enfeite, bem transparentes.
          Positioned(
            right: 0,
            top: 0,
            child: Opacity(
              opacity: 0.25,
              child: SvgPicture.asset('assets/svg/waves.svg', width: 300),
            ),
          ),
          SafeArea(bottom: false, child: child),
        ],
      ),
    );
  }
}
