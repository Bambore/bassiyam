import '../utils/formatters.dart';

/// Ligne d'une commande.
class LigneCommande {
  final int id;
  final int articleId;
  final String libelleArticle;
  final String? imageArticle;
  final int quantite;
  final double prixUnitaire;
  final double montantLigne;

  const LigneCommande({
    required this.id,
    required this.articleId,
    required this.libelleArticle,
    this.imageArticle,
    required this.quantite,
    required this.prixUnitaire,
    required this.montantLigne,
  });

  factory LigneCommande.fromJson(Map<String, dynamic> json) => LigneCommande(
        id: Json.entier(json['id']),
        articleId: Json.entier(json['articleId']),
        libelleArticle: json['libelleArticle'] as String? ?? '',
        imageArticle: json['imageArticle'] as String?,
        quantite: Json.entier(json['quantite'], defaut: 1),
        prixUnitaire: Json.decimal(json['prixUnitaire']),
        montantLigne: Json.decimal(json['montantLigne']),
      );
}

/// Échéance d'un paiement « Petit à petit ».
class Echeance {
  final int id;
  final int numeroEcheance;
  final double montant;
  final DateTime? dateEcheance;
  final String statut;

  const Echeance({
    required this.id,
    required this.numeroEcheance,
    required this.montant,
    this.dateEcheance,
    required this.statut,
  });

  factory Echeance.fromJson(Map<String, dynamic> json) => Echeance(
        id: Json.entier(json['id']),
        numeroEcheance: Json.entier(json['numeroEcheance']),
        montant: Json.decimal(json['montant']),
        dateEcheance: Json.dateHeure(json['dateEcheance']),
        statut: json['statut'] as String? ?? 'A_PAYER',
      );

  bool get estPayee => statut == 'PAYEE';
}

/// Commande passée depuis le marché.
class Commande {
  final int id;
  final String reference;
  final String? boutiqueNom;
  final double montantTotal;
  final double montantRegle;
  final double resteAPayer;
  final String modePaiement;
  final int? nombreEcheances;
  final String statut;
  final DateTime? dateCommande;
  final List<LigneCommande> lignes;
  final List<Echeance> echeances;

  const Commande({
    required this.id,
    required this.reference,
    this.boutiqueNom,
    required this.montantTotal,
    required this.montantRegle,
    required this.resteAPayer,
    required this.modePaiement,
    this.nombreEcheances,
    required this.statut,
    this.dateCommande,
    required this.lignes,
    required this.echeances,
  });

  factory Commande.fromJson(Map<String, dynamic> json) => Commande(
        id: Json.entier(json['id']),
        reference: json['reference'] as String? ?? '',
        boutiqueNom: json['boutiqueNom'] as String?,
        montantTotal: Json.decimal(json['montantTotal']),
        montantRegle: Json.decimal(json['montantRegle']),
        resteAPayer: Json.decimal(json['resteAPayer']),
        modePaiement: json['modePaiement'] as String? ?? 'COMPTANT',
        nombreEcheances: Json.entierNullable(json['nombreEcheances']),
        statut: json['statut'] as String? ?? 'EN_ATTENTE',
        dateCommande: Json.dateHeure(json['dateCommande']),
        lignes: (json['lignes'] as List<dynamic>? ?? const [])
            .map((e) => LigneCommande.fromJson(e as Map<String, dynamic>))
            .toList(),
        echeances: (json['echeances'] as List<dynamic>? ?? const [])
            .map((e) => Echeance.fromJson(e as Map<String, dynamic>))
            .toList(),
      );

  String get montantFormate => Formatters.fcfa(montantTotal);

  bool get estEchelonnee => modePaiement == 'ECHELONNE';
}
