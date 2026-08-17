/// Erreur remontée par l'API ou par la couche réseau.
///
/// Le backend renvoie un corps normalisé `{ code, message, timestamp }` :
/// [message] est directement affichable à l'utilisateur.
class ApiException implements Exception {
  /// Message lisible, issu du backend quand il en fournit un.
  final String message;

  /// Code HTTP, ou `null` si la requête n'a pas abouti (réseau coupé).
  final int? statusCode;

  /// Code applicatif du backend (ex. `MET_001`).
  final String? code;

  const ApiException(this.message, {this.statusCode, this.code});

  /// L'utilisateur n'est pas authentifié ou sa session a expiré.
  bool get estNonAutorise => statusCode == 401;

  /// L'utilisateur est connecté mais n'a pas les droits requis.
  bool get estInterdit => statusCode == 403;

  /// Aucune réponse du serveur : coupure réseau ou serveur injoignable.
  bool get estReseau => statusCode == null;

  @override
  String toString() => 'ApiException($statusCode, $code): $message';
}
