import '../utils/formatters.dart';

/// Boutique partenaire de l'écran « Boutiques Partenaires ».
class Boutique {
  final int id;
  final String nom;
  final int? categorieId;
  final String? categorieNom;
  final String? imageUrl;
  final String? description;
  final String? telephone;
  final String? adresse;
  final String? ville;
  final String? horaires;
  final bool active;

  const Boutique({
    required this.id,
    required this.nom,
    this.categorieId,
    this.categorieNom,
    this.imageUrl,
    this.description,
    this.telephone,
    this.adresse,
    this.ville,
    this.horaires,
    required this.active,
  });

  factory Boutique.fromJson(Map<String, dynamic> json) => Boutique(
        id: Json.entier(json['id']),
        nom: json['nom'] as String? ?? '',
        categorieId: Json.entierNullable(json['categorieId']),
        categorieNom: json['categorieNom'] as String?,
        imageUrl: json['imageUrl'] as String?,
        description: json['description'] as String?,
        telephone: json['telephone'] as String?,
        adresse: json['adresse'] as String?,
        ville: json['ville'] as String?,
        horaires: json['horaires'] as String?,
        active: Json.booleen(json['active'], defaut: true),
      );

  /// Adresse complète : rue et ville quand les deux sont renseignées.
  String get adresseComplete {
    final parties = [adresse, ville].where((p) => p != null && p.isNotEmpty).toList();
    return parties.isEmpty ? '—' : parties.join(', ');
  }
}
