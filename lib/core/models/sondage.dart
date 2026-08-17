import '../utils/formatters.dart';

/// Produit proposé au vote dans un sondage.
class OptionSondage {
  final int id;
  final String libelle;
  final String? imageUrl;
  final int? articleId;
  final int ordreAffichage;

  const OptionSondage({
    required this.id,
    required this.libelle,
    this.imageUrl,
    this.articleId,
    required this.ordreAffichage,
  });

  factory OptionSondage.fromJson(Map<String, dynamic> json) => OptionSondage(
        id: Json.entier(json['id']),
        libelle: json['libelle'] as String? ?? '',
        imageUrl: json['imageUrl'] as String?,
        articleId: Json.entierNullable(json['articleId']),
        ordreAffichage: Json.entier(json['ordreAffichage']),
      );
}

/// Sondage « Quel groupage lancer ? ».
class Sondage {
  final int id;
  final String titre;
  final String? description;
  final String statut;
  final bool ouvert;
  final int nombreVotes;
  final List<OptionSondage> options;

  const Sondage({
    required this.id,
    required this.titre,
    this.description,
    required this.statut,
    required this.ouvert,
    required this.nombreVotes,
    required this.options,
  });

  factory Sondage.fromJson(Map<String, dynamic> json) => Sondage(
        id: Json.entier(json['id']),
        titre: json['titre'] as String? ?? '',
        description: json['description'] as String?,
        statut: json['statut'] as String? ?? 'OUVERT',
        ouvert: Json.booleen(json['ouvert'], defaut: true),
        nombreVotes: Json.entier(json['nombreVotes']),
        options: (json['options'] as List<dynamic>? ?? const [])
            .map((e) => OptionSondage.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}

/// Vote soumis par l'utilisateur courant.
class VoteSondage {
  final int id;
  final int optionId;
  final String optionLibelle;
  final int paysId;
  final String paysNom;

  const VoteSondage({
    required this.id,
    required this.optionId,
    required this.optionLibelle,
    required this.paysId,
    required this.paysNom,
  });

  factory VoteSondage.fromJson(Map<String, dynamic> json) => VoteSondage(
        id: Json.entier(json['id']),
        optionId: Json.entier(json['optionId']),
        optionLibelle: json['optionLibelle'] as String? ?? '',
        paysId: Json.entier(json['paysId']),
        paysNom: json['paysNom'] as String? ?? '',
      );
}
