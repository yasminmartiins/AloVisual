import 'package:flutter/material.dart';

/// Categorias de estabelecimento. No banco fica salvo o [name] do enum
/// (por exemplo "saude"), e na tela aparecem o [label], o [icon] e a [color].
enum PlaceCategory {
  saude('Saúde', Icons.local_hospital_outlined, Color(0xFFC92A2A)),
  banco('Banco', Icons.account_balance_outlined, Color(0xFF1971C2)),
  comercio('Comércio', Icons.storefront_outlined, Color(0xFFD6336C)),
  servicoPublico(
    'Serviço público',
    Icons.account_balance_wallet_outlined,
    Color(0xFF0B7285),
  ),
  educacao('Educação', Icons.school_outlined, Color(0xFFE67700)),
  cultura('Cultura e lazer', Icons.museum_outlined, Color(0xFF5F3DC4)),
  outro('Outro', Icons.place_outlined, Color(0xFF495057));

  const PlaceCategory(this.label, this.icon, this.color);

  final String label;
  final IconData icon;
  final Color color;

  /// Converte o texto salvo no banco de volta para o enum.
  /// Se o valor for desconhecido, cai em [PlaceCategory.outro].
  static PlaceCategory fromName(String? name) => PlaceCategory.values
      .firstWhere((c) => c.name == name, orElse: () => PlaceCategory.outro);
}
