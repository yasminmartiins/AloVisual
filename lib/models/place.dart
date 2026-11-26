import 'dart:typed_data';

import 'accessibility_feature.dart';
import 'place_category.dart';

/// Local cadastrado (tabela `places`).
///
/// Cada local pertence a quem o cadastrou ([userId]); só essa pessoa
/// pode editar ou excluir. Para acrescentar um campo novo, siga o mesmo
/// caminho dos campos abaixo: atributo, construtor, toMap, fromMap e a
/// coluna no banco (database_service.dart).
class Place {
  final int? id; // null enquanto o local ainda não foi salvo
  final int userId;
  final String name;
  final PlaceCategory category;
  final String address; // rua, número e bairro
  final String city; // ex.: "São Paulo - SP"

  /// Capacidade máxima de pessoas. Obrigatória no formulário; fica null
  /// só nos locais reais que já vêm no banco (não temos esse dado deles).
  final int? capacity;

  // Opcionais (podem ficar vazios)
  final String? website;
  final String? whatsapp;
  final String? phone;
  final String? email;
  final String? openingHours;
  final String? imageAsset; // foto que vem com o app (assets/images/places)
  final Uint8List? photo; // foto enviada pelo usuário
  final String? photoCredit; // autor e licença da foto

  // Recursos de acessibilidade
  final bool hasLibras;
  final bool hasTextService;
  final bool hasVisualPanel;

  /// Como funciona o atendimento. É o texto do botão "Ver em Libras".
  final String description;

  final DateTime createdAt;

  /// Nome de quem cadastrou. Não é coluna de `places`: vem do JOIN com
  /// a tabela `users` (ver DatabaseService.getPlaces).
  final String? ownerName;

  const Place({
    this.id,
    required this.userId,
    required this.name,
    required this.category,
    required this.address,
    required this.city,
    this.capacity,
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
    this.ownerName,
  });

  /// true se o local tem esse recurso.
  bool has(AccessibilityFeature feature) => switch (feature) {
    AccessibilityFeature.libras => hasLibras,
    AccessibilityFeature.texto => hasTextService,
    AccessibilityFeature.painel => hasVisualPanel,
  };

  /// Só os recursos que o local tem.
  List<AccessibilityFeature> get features =>
      AccessibilityFeature.values.where(has).toList();

  /// Objeto -> linha do banco. SQLite não tem booleano: usamos 1 ou 0.
  Map<String, Object?> toMap() => {
    'user_id': userId,
    'name': name,
    'category': category.name,
    'address': address,
    'city': city,
    'capacity': capacity,
    'website': website,
    'whatsapp': whatsapp,
    'phone': phone,
    'email': email,
    'opening_hours': openingHours,
    'image_asset': imageAsset,
    'photo': photo,
    'photo_credit': photoCredit,
    'has_libras': hasLibras ? 1 : 0,
    'has_text_service': hasTextService ? 1 : 0,
    'has_visual_panel': hasVisualPanel ? 1 : 0,
    'description': description,
    'created_at': createdAt.toIso8601String(),
  };

  /// Linha do banco -> objeto.
  factory Place.fromMap(Map<String, Object?> map) => Place(
    id: map['id'] as int,
    userId: map['user_id'] as int,
    name: map['name'] as String,
    category: PlaceCategory.fromName(map['category'] as String),
    address: map['address'] as String,
    city: map['city'] as String,
    capacity: map['capacity'] as int?,
    website: map['website'] as String?,
    whatsapp: map['whatsapp'] as String?,
    phone: map['phone'] as String?,
    email: map['email'] as String?,
    openingHours: map['opening_hours'] as String?,
    imageAsset: map['image_asset'] as String?,
    // O banco devolve a foto como lista de bytes.
    photo: map['photo'] == null
        ? null
        : Uint8List.fromList(map['photo'] as List<int>),
    photoCredit: map['photo_credit'] as String?,
    hasLibras: map['has_libras'] == 1,
    hasTextService: map['has_text_service'] == 1,
    hasVisualPanel: map['has_visual_panel'] == 1,
    description: map['description'] as String,
    createdAt: DateTime.parse(map['created_at'] as String),
    ownerName: map['owner_name'] as String?,
  );
}
