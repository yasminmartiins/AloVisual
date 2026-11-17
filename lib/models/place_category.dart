import 'package:flutter/material.dart';

/// Categorias de estabelecimento. No banco fica salvo o [name] do enum
/// (por exemplo "saude"), e na tela aparece o [label].
enum PlaceCategory {
  saude('Hospital / Saúde', Icons.local_hospital_outlined),
  banco('Banco', Icons.account_balance_outlined),
  comercio('Loja / Comércio', Icons.storefront_outlined),
  servicoPublico('Repartição pública', Icons.apartment_outlined),
  educacao('Educação', Icons.school_outlined),
  outro('Outro', Icons.place_outlined);

  const PlaceCategory(this.label, this.icon);

  final String label;
  final IconData icon;

  /// Converte o texto salvo no banco de volta para o enum.
  /// Se o valor for desconhecido, cai em [PlaceCategory.outro].
  static PlaceCategory fromName(String? name) => PlaceCategory.values
      .firstWhere((c) => c.name == name, orElse: () => PlaceCategory.outro);
}
