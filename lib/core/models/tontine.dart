import '../utils/formatters.dart';
import 'participant.dart';

/// Tontine d'acquisition : cotisation mensuelle jusqu'au financement du bien.
class Tontine {
  final int id;
  final String titre;
  final String? description;
  final String? imageUrl;
  final double montantMensuel;
  final int nombreParticipantsCible;
  final int nombreParticipants;
  final int placesRestantes;
  final int? dureeMois;
  final int? articleId;
  final String statut;
  final DateTime? dateDebut;
  final DateTime? dateFin;
  final List<Participant> participants;

  const Tontine({
    required this.id,
    required this.titre,
    this.description,
    this.imageUrl,
    required this.montantMensuel,
    required this.nombreParticipantsCible,
    required this.nombreParticipants,
    required this.placesRestantes,
    this.dureeMois,
    this.articleId,
    required this.statut,
    this.dateDebut,
    this.dateFin,
    required this.participants,
  });

  factory Tontine.fromJson(Map<String, dynamic> json) => Tontine(
        id: Json.entier(json['id']),
        titre: json['titre'] as String? ?? '',
        description: json['description'] as String?,
        imageUrl: json['imageUrl'] as String?,
        montantMensuel: Json.decimal(json['montantMensuel']),
        nombreParticipantsCible: Json.entier(json['nombreParticipantsCible']),
        nombreParticipants: Json.entier(json['nombreParticipants']),
        placesRestantes: Json.entier(json['placesRestantes']),
        dureeMois: Json.entierNullable(json['dureeMois']),
        articleId: Json.entierNullable(json['articleId']),
        statut: json['statut'] as String? ?? 'EN_ATTENTE',
        dateDebut: Json.dateHeure(json['dateDebut']),
        dateFin: Json.dateHeure(json['dateFin']),
        participants: (json['participants'] as List<dynamic>? ?? const [])
            .map((e) => Participant.fromJson(e as Map<String, dynamic>))
            .toList(),
      );

  String get montantFormate => Formatters.fcfaParMois(montantMensuel);

  double get progression =>
      nombreParticipantsCible == 0 ? 0 : (nombreParticipants / nombreParticipantsCible).clamp(0, 1);

  bool get estComplete => placesRestantes <= 0;

  /// L'adhésion n'est possible que tant que le cycle n'a pas démarré.
  bool get accepteAdhesion => statut == 'EN_ATTENTE' && !estComplete;
}

/// Cotisation mensuelle attendue d'un participant.
class Cotisation {
  final int id;
  final int numeroEcheance;
  final double montant;
  final DateTime? dateEcheance;
  final String statut;
  final DateTime? datePaiement;

  const Cotisation({
    required this.id,
    required this.numeroEcheance,
    required this.montant,
    this.dateEcheance,
    required this.statut,
    this.datePaiement,
  });

  factory Cotisation.fromJson(Map<String, dynamic> json) => Cotisation(
        id: Json.entier(json['id']),
        numeroEcheance: Json.entier(json['numeroEcheance']),
        montant: Json.decimal(json['montant']),
        dateEcheance: Json.dateHeure(json['dateEcheance']),
        statut: json['statut'] as String? ?? 'A_PAYER',
        datePaiement: Json.dateHeure(json['datePaiement']),
      );

  bool get estPayee => statut == 'PAYEE';
}
