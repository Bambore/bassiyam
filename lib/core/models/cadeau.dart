import '../utils/formatters.dart';

/// Avantage attribué à l'utilisateur (« Mes Cadeaux »).
class Cadeau {
  final int id;
  final String libelle;
  final String? description;
  final String? imageUrl;
  final String type;
  final double? valeur;
  final String? code;
  final String statut;
  final DateTime? dateExpiration;

  const Cadeau({
    required this.id,
    required this.libelle,
    this.description,
    this.imageUrl,
    required this.type,
    this.valeur,
    this.code,
    required this.statut,
    this.dateExpiration,
  });

  factory Cadeau.fromJson(Map<String, dynamic> json) => Cadeau(
        id: Json.entier(json['id']),
        libelle: json['libelle'] as String? ?? '',
        description: json['description'] as String?,
        imageUrl: json['imageUrl'] as String?,
        type: json['type'] as String? ?? 'BON_ACHAT',
        valeur: Json.decimalNullable(json['valeur']),
        code: json['code'] as String?,
        statut: json['statut'] as String? ?? 'DISPONIBLE',
        dateExpiration: Json.dateHeure(json['dateExpiration']),
      );

  bool get estDisponible => statut == 'DISPONIBLE';

  String get valeurFormatee => valeur == null ? '—' : Formatters.fcfa(valeur);
}
