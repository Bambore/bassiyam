import '../utils/formatters.dart';

/// Article vendu sur le marché.
class Article {
  final int id;
  final String nom;
  final String? description;
  final double prix;
  final int? categorieId;
  final String? categorieNom;
  final int? boutiqueId;
  final String? boutiqueNom;
  final String? boutiqueTelephone;
  final String? imagePrincipale;
  final List<String> images;
  final int stock;
  final bool disponible;
  final bool paiementEchelonneAutorise;

  const Article({
    required this.id,
    required this.nom,
    this.description,
    required this.prix,
    this.categorieId,
    this.categorieNom,
    this.boutiqueId,
    this.boutiqueNom,
    this.boutiqueTelephone,
    this.imagePrincipale,
    required this.images,
    required this.stock,
    required this.disponible,
    required this.paiementEchelonneAutorise,
  });

  factory Article.fromJson(Map<String, dynamic> json) => Article(
        id: Json.entier(json['id']),
        nom: json['nom'] as String? ?? '',
        description: json['description'] as String?,
        prix: Json.decimal(json['prix']),
        categorieId: Json.entierNullable(json['categorieId']),
        categorieNom: json['categorieNom'] as String?,
        boutiqueId: Json.entierNullable(json['boutiqueId']),
        boutiqueNom: json['boutiqueNom'] as String?,
        boutiqueTelephone: json['boutiqueTelephone'] as String?,
        imagePrincipale: json['imagePrincipale'] as String?,
        images: Json.listeTexte(json['images']),
        stock: Json.entier(json['stock']),
        disponible: Json.booleen(json['disponible'], defaut: true),
        paiementEchelonneAutorise: Json.booleen(json['paiementEchelonneAutorise'], defaut: true),
      );

  String get prixFormate => Formatters.fcfa(prix);

  /// Galerie complète : image principale en tête, puis les visuels secondaires.
  List<String> get galerie {
    final toutes = <String>[
      if (imagePrincipale != null && imagePrincipale!.isNotEmpty) imagePrincipale!,
      ...images,
    ];
    return toutes.toSet().toList();
  }
}
