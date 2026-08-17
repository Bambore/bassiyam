import 'package:intl/intl.dart';

/// Mise en forme des valeurs affichées par l'application.
class Formatters {
  const Formatters._();

  static final NumberFormat _montant = NumberFormat.decimalPattern('fr_FR');

  /// Formate un montant en francs CFA, ex. `750 000 CFA`.
  static String fcfa(num? valeur) {
    if (valeur == null) return '—';
    return '${_montant.format(valeur)} CFA';
  }

  /// Formate une cotisation mensuelle, ex. `85 000 CFA / mois`.
  static String fcfaParMois(num? valeur) => '${fcfa(valeur)} / mois';

  /// Formate une date au format court, ex. `17/08/2026`.
  static String date(DateTime? valeur) {
    if (valeur == null) return '—';
    return DateFormat('dd/MM/yyyy').format(valeur.toLocal());
  }

  /// Ancienneté relative d'un évènement, ex. `Il y a 2 heures`.
  ///
  /// [enFrancais] bascule les libellés entre français et anglais, l'application
  /// étant bilingue.
  static String depuis(DateTime? valeur, {required bool enFrancais}) {
    if (valeur == null) return '';
    final ecart = DateTime.now().difference(valeur.toLocal());

    if (ecart.inMinutes < 1) {
      return enFrancais ? "À l'instant" : 'Just now';
    }
    if (ecart.inMinutes < 60) {
      final n = ecart.inMinutes;
      return enFrancais ? 'Il y a $n minute${n > 1 ? 's' : ''}' : '$n minute${n > 1 ? 's' : ''} ago';
    }
    if (ecart.inHours < 24) {
      final n = ecart.inHours;
      return enFrancais ? 'Il y a $n heure${n > 1 ? 's' : ''}' : '$n hour${n > 1 ? 's' : ''} ago';
    }
    if (ecart.inDays == 1) {
      return enFrancais ? 'Hier' : 'Yesterday';
    }
    if (ecart.inDays < 30) {
      final n = ecart.inDays;
      return enFrancais ? 'Il y a $n jours' : '$n days ago';
    }
    return date(valeur);
  }
}

/// Utilitaires de lecture défensive des charges JSON.
class Json {
  const Json._();

  static int entier(dynamic valeur, {int defaut = 0}) {
    if (valeur is int) return valeur;
    if (valeur is num) return valeur.toInt();
    if (valeur is String) return int.tryParse(valeur) ?? defaut;
    return defaut;
  }

  static int? entierNullable(dynamic valeur) {
    if (valeur == null) return null;
    return entier(valeur);
  }

  static double decimal(dynamic valeur, {double defaut = 0}) {
    if (valeur is num) return valeur.toDouble();
    if (valeur is String) return double.tryParse(valeur) ?? defaut;
    return defaut;
  }

  static double? decimalNullable(dynamic valeur) {
    if (valeur == null) return null;
    return decimal(valeur);
  }

  static bool booleen(dynamic valeur, {bool defaut = false}) {
    if (valeur is bool) return valeur;
    if (valeur is String) return valeur.toLowerCase() == 'true';
    return defaut;
  }

  static DateTime? dateHeure(dynamic valeur) {
    if (valeur is String && valeur.isNotEmpty) {
      return DateTime.tryParse(valeur);
    }
    return null;
  }

  static List<String> listeTexte(dynamic valeur) {
    if (valeur is List) {
      return valeur.map((e) => '$e').toList();
    }
    return const [];
  }
}
