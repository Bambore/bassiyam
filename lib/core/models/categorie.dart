import '../utils/formatters.dart';

/// Catégorie illustrée du marché ou de l'annuaire des boutiques.
class Categorie {
  final int id;
  final String nom;
  final String? imageUrl;
  final String type;
  final int ordreAffichage;
  final bool actif;

  const Categorie({
    required this.id,
    required this.nom,
    this.imageUrl,
    required this.type,
    required this.ordreAffichage,
    required this.actif,
  });

  factory Categorie.fromJson(Map<String, dynamic> json) => Categorie(
        id: Json.entier(json['id']),
        nom: json['nom'] as String? ?? '',
        imageUrl: json['imageUrl'] as String?,
        type: json['type'] as String? ?? 'PRODUIT',
        ordreAffichage: Json.entier(json['ordreAffichage']),
        actif: Json.booleen(json['actif'], defaut: true),
      );
}
