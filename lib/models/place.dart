import 'accessibility_feature.dart';
import 'place_category.dart';

/// Estabelecimento cadastrado (hospital, banco, museu, repartição...).
///
/// Cada local pertence ao usuário que o cadastrou ([userId]); só esse
/// usuário pode editar ou excluir o registro.
class Place {
  final int? id;
  final int userId;
  final String name;
  final PlaceCategory category;

  /// Rua, número e bairro.
  final String address;

  /// Cidade e estado, ex.: "São Paulo - SP".
  final String city;

  /// Site oficial (opcional).
  final String? website;

  final bool hasLibras;
  final bool hasTextService;
  final bool hasVisualPanel;

  /// Texto em português explicando como funciona o atendimento.
  /// É este texto que o botão "Ver em Libras" converte para Glosa.
  final String description;

  final DateTime createdAt;
  final DateTime updatedAt;

  /// Nome de quem cadastrou. Não é coluna da tabela `places`: vem de um
  /// JOIN com a tabela `users` na hora da consulta.
  final String? ownerName;

  const Place({
    this.id,
    required this.userId,
    required this.name,
    required this.category,
    required this.address,
    required this.city,
    this.website,
    required this.hasLibras,
    required this.hasTextService,
    required this.hasVisualPanel,
    required this.description,
    required this.createdAt,
    required this.updatedAt,
    this.ownerName,
  });

  /// Lista dos recursos que o local oferece, na ordem do enum.
  List<AccessibilityFeature> get features => [
    for (final feature in AccessibilityFeature.values)
      if (has(feature)) feature,
  ];

  bool has(AccessibilityFeature feature) => switch (feature) {
    AccessibilityFeature.libras => hasLibras,
    AccessibilityFeature.texto => hasTextService,
    AccessibilityFeature.painel => hasVisualPanel,
  };

  bool isOwnedBy(int? userId) => userId != null && this.userId == userId;

  Place copyWith({
    int? id,
    int? userId,
    String? name,
    PlaceCategory? category,
    String? address,
    String? city,
    String? website,
    bool? hasLibras,
    bool? hasTextService,
    bool? hasVisualPanel,
    String? description,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? ownerName,
  }) => Place(
    id: id ?? this.id,
    userId: userId ?? this.userId,
    name: name ?? this.name,
    category: category ?? this.category,
    address: address ?? this.address,
    city: city ?? this.city,
    website: website ?? this.website,
    hasLibras: hasLibras ?? this.hasLibras,
    hasTextService: hasTextService ?? this.hasTextService,
    hasVisualPanel: hasVisualPanel ?? this.hasVisualPanel,
    description: description ?? this.description,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    ownerName: ownerName ?? this.ownerName,
  );

  /// SQLite não tem tipo booleano: gravamos 1 (sim) ou 0 (não).
  Map<String, Object?> toMap() => {
    'id': id,
    'user_id': userId,
    'name': name,
    'category': category.name,
    'address': address,
    'city': city,
    'website': website,
    AccessibilityFeature.libras.column: hasLibras ? 1 : 0,
    AccessibilityFeature.texto.column: hasTextService ? 1 : 0,
    AccessibilityFeature.painel.column: hasVisualPanel ? 1 : 0,
    'description': description,
    'created_at': createdAt.toIso8601String(),
    'updated_at': updatedAt.toIso8601String(),
  };

  factory Place.fromMap(Map<String, Object?> map) => Place(
    id: map['id'] as int?,
    userId: map['user_id'] as int,
    name: map['name'] as String,
    category: PlaceCategory.fromName(map['category'] as String?),
    address: map['address'] as String,
    city: map['city'] as String,
    website: map['website'] as String?,
    hasLibras: map[AccessibilityFeature.libras.column] == 1,
    hasTextService: map[AccessibilityFeature.texto.column] == 1,
    hasVisualPanel: map[AccessibilityFeature.painel.column] == 1,
    description: map['description'] as String,
    createdAt: DateTime.parse(map['created_at'] as String),
    updatedAt: DateTime.parse(map['updated_at'] as String),
    ownerName: map['owner_name'] as String?,
  );
}
