import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../theme/app_theme.dart';

/// Marca do app: o símbolo (balão de conversa com um olho, em SVG)
/// e o nome "AlôVisual".
class AppLogo extends StatelessWidget {
  const AppLogo({
    super.key,
    this.size = 40,
    this.light = false,
    this.showName = true,
  });

  /// Tamanho do símbolo em pixels.
  final double size;

  /// true = texto branco (para fundos escuros).
  final bool light;

  final bool showName;

  @override
  Widget build(BuildContext context) {
    final symbol = SvgPicture.asset(
      'assets/svg/logo.svg',
      width: size,
      height: size,
      semanticsLabel: 'AlôVisual',
    );
    if (!showName) return symbol;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        symbol,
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
          style: TextStyle(
            fontSize: size * 0.55,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.5,
          ),
        ),
      ],
    );
  }
}
