import 'accessibility_feature.dart';

/// Totais mostrados no painel da tela inicial.
class PlaceStats {
  final int total;
  final int cities;
  final Map<AccessibilityFeature, int> byFeature;

  const PlaceStats({
    required this.total,
    required this.cities,
    required this.byFeature,
  });

  static const empty = PlaceStats(total: 0, cities: 0, byFeature: {});

  int count(AccessibilityFeature feature) => byFeature[feature] ?? 0;
}
