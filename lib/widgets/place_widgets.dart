import 'package:flutter/material.dart';

import '../models/accessibility_feature.dart';
import '../models/place.dart';
import '../theme/app_theme.dart';

/// Peças visuais de um local: foto, selo de recurso e card.

/// Foto do local: a enviada pelo usuário, a que vem com o app, ou (sem
/// foto) um degradê na cor da categoria com o ícone dela.
class PlaceImage extends StatelessWidget {
  const PlaceImage({super.key, required this.place});

  final Place place;

  @override
  Widget build(BuildContext context) {
    if (place.photo != null) {
      return Image.memory(place.photo!, fit: BoxFit.cover);
    }
    if (place.imageAsset != null) {
      return Image.asset(place.imageAsset!, fit: BoxFit.cover);
    }

    final color = place.category.color;
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [color.withValues(alpha: 0.7), color]),
      ),
      child: Icon(place.category.icon, size: 56, color: Colors.white),
    );
  }
}

/// Selo colorido de um recurso, ex.: [ícone] Libras.
class FeatureBadge extends StatelessWidget {
  const FeatureBadge(this.feature, {super.key});

  final AccessibilityFeature feature;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: feature.color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(feature.icon, size: 17, color: feature.color),
          const SizedBox(width: 6),
          Text(
            feature.shortLabel,
            style: TextStyle(
              color: feature.color,
              fontWeight: FontWeight.bold,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}

/// Card da tela inicial: foto com a categoria, nome, cidade e selos.
class PlaceCard extends StatelessWidget {
  const PlaceCard({
    super.key,
    required this.place,
    required this.isMine,
    required this.onTap,
  });

  final Place place;
  final bool isMine; // mostra a etiqueta "Seu"
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 150,
              width: double.infinity,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  PlaceImage(place: place),
                  Positioned(
                    left: 12,
                    top: 12,
                    child: _Tag(
                      place.category.label,
                      place.category.icon,
                      place.category.color,
                    ),
                  ),
                  if (isMine)
                    const Positioned(
                      right: 12,
                      top: 12,
                      child: _Tag('Seu', Icons.bookmark, AppColors.indigo),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    place.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    place.city,
                    style: const TextStyle(color: AppColors.muted),
                  ),
                ],
              ),
            ),
            const Spacer(), // empurra os selos para o rodapé do card
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [for (final f in place.features) FeatureBadge(f)],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Etiqueta branca sobre a foto (categoria ou "Seu").
class _Tag extends StatelessWidget {
  const _Tag(this.label, this.icon, this.color);

  final String label;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(99),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}
