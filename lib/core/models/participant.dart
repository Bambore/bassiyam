import '../utils/formatters.dart';

/// Participant d'un groupage ou d'une tontine.
class Participant {
  final int participationId;
  final int utilisateurId;
  final String? nomAffichage;
  final DateTime? dateAdhesion;
  final String statut;
  final double? montantVerse;
  final int? rangTirage;

  const Participant({
    required this.participationId,
    required this.utilisateurId,
    this.nomAffichage,
    this.dateAdhesion,
    required this.statut,
    this.montantVerse,
    this.rangTirage,
  });

  factory Participant.fromJson(Map<String, dynamic> json) => Participant(
        participationId: Json.entier(json['participationId']),
        utilisateurId: Json.entier(json['utilisateurId']),
        nomAffichage: json['nomAffichage'] as String?,
        dateAdhesion: Json.dateHeure(json['dateAdhesion']),
        statut: json['statut'] as String? ?? 'EN_ATTENTE',
        montantVerse: Json.decimalNullable(json['montantVerse']),
        rangTirage: Json.entierNullable(json['rangTirage']),
      );

  /// Nom affiché dans la liste des participants.
  String get libelle => (nomAffichage == null || nomAffichage!.isEmpty)
      ? 'Participant #$utilisateurId'
      : nomAffichage!;
}
