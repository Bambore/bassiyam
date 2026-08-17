import '../utils/formatters.dart';

/// Profil de l'utilisateur connecté.
class Profil {
  final int id;
  final String? nomComplet;
  final String? email;
  final String? telephone;
  final String? ville;
  final String? photoUrl;
  final String langue;
  final bool themeSombre;
  final bool biometrieActivee;
  final bool notificationsActivees;

  const Profil({
    required this.id,
    this.nomComplet,
    this.email,
    this.telephone,
    this.ville,
    this.photoUrl,
    required this.langue,
    required this.themeSombre,
    required this.biometrieActivee,
    required this.notificationsActivees,
  });

  factory Profil.fromJson(Map<String, dynamic> json) => Profil(
        id: Json.entier(json['id']),
        nomComplet: json['nomComplet'] as String?,
        email: json['email'] as String?,
        telephone: json['telephone'] as String?,
        ville: json['ville'] as String?,
        photoUrl: json['photoUrl'] as String?,
        langue: json['langue'] as String? ?? 'FR',
        themeSombre: Json.booleen(json['themeSombre']),
        biometrieActivee: Json.booleen(json['biometrieActivee']),
        notificationsActivees: Json.booleen(json['notificationsActivees'], defaut: true),
      );
}

/// Compteurs de l'écran d'accueil.
class TableauDeBord {
  final int nombreCommandes;
  final int nombreTontines;
  final int nombreGroupages;
  final int nombreCadeauxDisponibles;
  final int nombreNotificationsNonLues;
  final int nombreFavoris;

  const TableauDeBord({
    required this.nombreCommandes,
    required this.nombreTontines,
    required this.nombreGroupages,
    required this.nombreCadeauxDisponibles,
    required this.nombreNotificationsNonLues,
    required this.nombreFavoris,
  });

  factory TableauDeBord.fromJson(Map<String, dynamic> json) => TableauDeBord(
        nombreCommandes: Json.entier(json['nombreCommandes']),
        nombreTontines: Json.entier(json['nombreTontines']),
        nombreGroupages: Json.entier(json['nombreGroupages']),
        nombreCadeauxDisponibles: Json.entier(json['nombreCadeauxDisponibles']),
        nombreNotificationsNonLues: Json.entier(json['nombreNotificationsNonLues']),
        nombreFavoris: Json.entier(json['nombreFavoris']),
      );

  static const vide = TableauDeBord(
    nombreCommandes: 0,
    nombreTontines: 0,
    nombreGroupages: 0,
    nombreCadeauxDisponibles: 0,
    nombreNotificationsNonLues: 0,
    nombreFavoris: 0,
  );
}
