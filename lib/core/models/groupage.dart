import '../utils/formatters.dart';
import 'participant.dart';

/// Achat groupé à l'international.
class Groupage {
  final int id;
  final String titre;
  final String? description;
  final String? imagePrincipale;
  final List<String> images;
  final double montant;
  final int? paysId;
  final String? paysNom;
  final String? paysEmojiDrapeau;
  final int? articleId;
  final int nombreParticipantsCible;
  final int nombreParticipants;
  final int placesRestantes;
  final String statut;
  final DateTime? dateCloturePrevue;
  final List<Participant> participants;

  const Groupage({
    required this.id,
    required this.titre,
    this.description,
    this.imagePrincipale,
    required this.images,
    required this.montant,
    this.paysId,
    this.paysNom,
    this.paysEmojiDrapeau,
    this.articleId,
    required this.nombreParticipantsCible,
    required this.nombreParticipants,
    required this.placesRestantes,
    required this.statut,
    this.dateCloturePrevue,
    required this.participants,
  });

  factory Groupage.fromJson(Map<String, dynamic> json) => Groupage(
        id: Json.entier(json['id']),
        titre: json['titre'] as String? ?? '',
        description: json['description'] as String?,
        imagePrincipale: json['imagePrincipale'] as String?,
        images: Json.listeTexte(json['images']),
        montant: Json.decimal(json['montant']),
        paysId: Json.entierNullable(json['paysId']),
        paysNom: json['paysNom'] as String?,
        paysEmojiDrapeau: json['paysEmojiDrapeau'] as String?,
        articleId: Json.entierNullable(json['articleId']),
        nombreParticipantsCible: Json.entier(json['nombreParticipantsCible']),
        nombreParticipants: Json.entier(json['nombreParticipants']),
        placesRestantes: Json.entier(json['placesRestantes']),
        statut: json['statut'] as String? ?? 'OUVERT',
        dateCloturePrevue: Json.dateHeure(json['dateCloturePrevue']),
        participants: (json['participants'] as List<dynamic>? ?? const [])
            .map((e) => Participant.fromJson(e as Map<String, dynamic>))
            .toList(),
      );

  String get montantFormate => Formatters.fcfa(montant);

  /// Libellé du badge pays, ex. `Chine 🇨🇳`.
  String get destination {
    if (paysNom == null || paysNom!.isEmpty) return '—';
    final drapeau = paysEmojiDrapeau;
    return drapeau == null || drapeau.isEmpty ? paysNom! : '${paysNom!} $drapeau';
  }

  /// Progression de remplissage, entre 0 et 1.
  double get progression =>
      nombreParticipantsCible == 0 ? 0 : (nombreParticipants / nombreParticipantsCible).clamp(0, 1);

  bool get estComplet => placesRestantes <= 0;

  bool get accepteAdhesion => statut == 'OUVERT' && !estComplet;

  /// Galerie affichée par la page de détail.
  List<String> get galerie {
    final toutes = <String>[
      if (imagePrincipale != null && imagePrincipale!.isNotEmpty) imagePrincipale!,
      ...images,
    ];
    return toutes.toSet().toList();
  }
}
