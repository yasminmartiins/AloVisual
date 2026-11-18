import 'package:flutter/material.dart';

import '../models/place.dart';

/// Foto do local.
///
/// Usa a foto enviada pelo usuário, ou a foto que vem com o app. Sem
/// foto, mostra um degradê na cor da categoria com o ícone dela.
class PlaceImage extends StatelessWidget {
  const PlaceImage({super.key, required this.place, this.iconSize = 56});

  final Place place;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    final fallback = _CategoryArt(place: place, iconSize: iconSize);

    if (!place.hasImage) return fallback;

    return Semantics(
      image: true,
      label: 'Foto de ${place.name}',
      child: Stack(
        fit: StackFit.expand,
        children: [
          fallback, // aparece enquanto a foto carrega
          if (place.photo != null)
            Image.memory(
              place.photo!,
              fit: BoxFit.cover,
              gaplessPlayback: true,
              errorBuilder: (_, _, _) => fallback,
            )
          else
            Image.asset(
              place.imageAsset!,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => fallback,
            ),
        ],
      ),
    );
  }
}

class _CategoryArt extends StatelessWidget {
  const _CategoryArt({required this.place, required this.iconSize});

  final Place place;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    final color = place.category.color;
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            color.withValues(alpha: 0.75),
            Color.lerp(color, Colors.black, 0.25)!,
          ],
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            right: -iconSize * 0.4,
            bottom: -iconSize * 0.5,
            child: Icon(
              place.category.icon,
              size: iconSize * 3,
              color: Colors.white.withValues(alpha: 0.12),
            ),
          ),
          Center(
            child: Icon(
              place.category.icon,
              size: iconSize,
              color: Colors.white.withValues(alpha: 0.9),
            ),
          ),
        ],
      ),
    );
  }
}
