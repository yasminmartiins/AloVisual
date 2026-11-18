import 'dart:typed_data';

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

  // Contatos e horário (todos opcionais)
  final String? website;
  final String? whatsapp;
  final String? phone;
  final String? email;
  final String? openingHours;

  /// Foto que já vem com o app (caminho em assets/images/places/).
  final String? imageAsset;

  /// Foto enviada pelo usuário (bytes da imagem, coluna BLOB).
  final Uint8List? photo;

  /// Autor e licença da foto, quando for de terceiros.
  final String? photoCredit;

  final bool hasLibras;
  final bool hasTextService;
  final bool hasVisualPanel;

  /// Texto em português explicando como funciona o atendimento.
  /// É este texto que o avatar do "Ver em Libras" traduz.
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
    this.whatsapp,
    this.phone,
    this.email,
    this.openingHours,
    this.imageAsset,
    this.photo,
    this.photoCredit,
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

  bool get hasImage => photo != null || imageAsset != null;

  bool isOwnedBy(int? userId) => userId != null && this.userId == userId;

  Place copyWith({int? userId, String? name, bool? hasTextService}) => Place(
    id: id,
    userId: userId ?? this.userId,
    name: name ?? this.name,
    category: category,
    address: address,
    city: city,
    website: website,
    whatsapp: whatsapp,
    phone: phone,
    email: email,
    openingHours: openingHours,
    imageAsset: imageAsset,
    photo: photo,
    photoCredit: photoCredit,
    hasLibras: hasLibras,
    hasTextService: hasTextService ?? this.hasTextService,
    hasVisualPanel: hasVisualPanel,
    description: description,
    createdAt: createdAt,
    updatedAt: updatedAt,
    ownerName: ownerName,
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
    'whatsapp': whatsapp,
    'phone': phone,
    'email': email,
    'opening_hours': openingHours,
    'image_asset': imageAsset,
    'photo': photo,
    'photo_credit': photoCredit,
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
    whatsapp: map['whatsapp'] as String?,
    phone: map['phone'] as String?,
    email: map['email'] as String?,
    openingHours: map['opening_hours'] as String?,
    imageAsset: map['image_asset'] as String?,
    photo: _bytes(map['photo']),
    photoCredit: map['photo_credit'] as String?,
    hasLibras: map[AccessibilityFeature.libras.column] == 1,
    hasTextService: map[AccessibilityFeature.texto.column] == 1,
    hasVisualPanel: map[AccessibilityFeature.painel.column] == 1,
    description: map['description'] as String,
    createdAt: DateTime.parse(map['created_at'] as String),
    updatedAt: DateTime.parse(map['updated_at'] as String),
    ownerName: map['owner_name'] as String?,
  );

  /// O SQLite pode devolver a foto como `Uint8List` ou `List<int>`.
  static Uint8List? _bytes(Object? value) => switch (value) {
    Uint8List bytes => bytes,
    List<int> list => Uint8List.fromList(list),
    _ => null,
  };
}
