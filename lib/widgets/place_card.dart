import 'package:flutter/material.dart';

import '../models/accessibility_feature.dart';
import '../models/place.dart';
import '../theme/app_theme.dart';
import 'feature_badge.dart';
import 'place_image.dart';

/// Card de um local na tela inicial: foto em cima (com a categoria),
/// nome, cidade e os selos dos recursos. No notebook, o card "sobe" e a
/// foto aproxima um pouco ao passar o mouse.
class PlaceCard extends StatefulWidget {
  const PlaceCard({
    super.key,
    required this.place,
    required this.isMine,
    required this.onTap,
    this.expand = false,
  });

  final Place place;
  final bool isMine;
  final VoidCallback onTap;

  /// true quando o card tem altura fixa (grade): os selos vão para o rodapé.
  final bool expand;

  @override
  State<PlaceCard> createState() => _PlaceCardState();
}

class _PlaceCardState extends State<PlaceCard> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final place = widget.place;
    final category = place.category;
    final theme = Theme.of(context);

    return MouseRegion(
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOut,
        transform: Matrix4.translationValues(0, _hover ? -4 : 0, 0),
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: AppColors.outline),
          boxShadow: [
            BoxShadow(
              color: AppColors.indigoDark.withValues(
                alpha: _hover ? 0.14 : 0.05,
              ),
              blurRadius: _hover ? 28 : 12,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: widget.onTap,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  height: 150,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      AnimatedScale(
                        scale: _hover ? 1.05 : 1,
                        duration: const Duration(milliseconds: 300),
                        child: PlaceImage(place: place, iconSize: 44),
                      ),
                      // Escurece a base da foto para o selo ficar legível.
                      const DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [Colors.transparent, Color(0x66000000)],
                            stops: [0.5, 1],
                          ),
                        ),
                      ),
                      Positioned(
                        left: 12,
                        top: 12,
                        child: _Tag(
                          icon: category.icon,
                          label: category.label,
                          color: category.color,
                        ),
                      ),
                      if (widget.isMine)
                        const Positioned(
                          right: 12,
                          top: 12,
                          child: _Tag(
                            icon: Icons.bookmark,
                            label: 'Seu',
                            color: AppColors.indigoDark,
                            background: AppColors.amber,
                          ),
                        ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 14, 18, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        place.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontSize: 17,
                          height: 1.25,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(
                            Icons.place_outlined,
                            size: 16,
                            color: AppColors.muted,
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              place.city,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: AppColors.muted,
                              ),
                            ),
                          ),
                          if (place.whatsapp != null)
                            const Tooltip(
                              message: 'Tem WhatsApp',
                              child: Icon(
                                Icons.chat,
                                size: 18,
                                color: Color(0xFF25D366),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                if (widget.expand) const Spacer(),
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 0, 18, 18),
                  child: Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      for (final feature in AccessibilityFeature.values)
                        if (place.has(feature)) FeatureBadge(feature),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  const _Tag({
    required this.icon,
    required this.label,
    required this.color,
    this.background = Colors.white,
  });

  final IconData icon;
  final String label;
  final Color color;
  final Color background;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(999),
        boxShadow: const [BoxShadow(color: Color(0x22000000), blurRadius: 6)],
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
              fontWeight: FontWeight.w700,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}
