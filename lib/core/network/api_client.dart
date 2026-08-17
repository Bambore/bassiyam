import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../config/api_config.dart';
import 'api_exception.dart';

/// Page renvoyée par les endpoints paginés du backend (`PageResponse<T>`).
class PageResponse<T> {
  final List<T> contenu;
  final int page;
  final int taille;
  final int totalElements;
  final int totalPages;
  final bool premiere;
  final bool derniere;

  const PageResponse({
    required this.contenu,
    required this.page,
    required this.taille,
    required this.totalElements,
    required this.totalPages,
    required this.premiere,
    required this.derniere,
  });

  factory PageResponse.fromJson(
    Map<String, dynamic> json,
    T Function(Map<String, dynamic>) fromJson,
  ) {
    final contenu = (json['content'] as List<dynamic>? ?? const [])
        .map((e) => fromJson(e as Map<String, dynamic>))
        .toList();

    return PageResponse<T>(
      contenu: contenu,
      page: json['page'] as int? ?? 0,
      taille: json['size'] as int? ?? contenu.length,
      totalElements: json['totalElements'] as int? ?? contenu.length,
      totalPages: json['totalPages'] as int? ?? 1,
      premiere: json['first'] as bool? ?? true,
      derniere: json['last'] as bool? ?? true,
    );
  }

  bool get estVide => contenu.isEmpty;
}

/// Client HTTP de l'application.
///
/// Centralise l'URL de base, le jeton d'accès, le décodage de l'enveloppe
/// `ApiResponse` du backend (`{ success, data, message }`) et la conversion des
/// erreurs en [ApiException].
class ApiClient {
  static final ApiClient _instance = ApiClient._internal();
  factory ApiClient() => _instance;
  ApiClient._internal();

  final http.Client _client = http.Client();

  /// Clé du jeton d'accès dans les préférences locales.
  static const String cleJeton = 'accessToken';

  // ── Requêtes ──────────────────────────────────────────────────────────────

  /// Récupère une ressource unique.
  ///
  /// [chemin] est relatif à la racine de l'API, ex. `/articles/12`.
  Future<dynamic> get(String chemin, {Map<String, dynamic>? parametres}) {
    return _envoyer('GET', chemin, parametres: parametres);
  }

  /// Récupère une page d'éléments et la convertit avec [fromJson].
  Future<PageResponse<T>> getPage<T>(
    String chemin,
    T Function(Map<String, dynamic>) fromJson, {
    int page = 0,
    int taille = ApiConfig.taillePage,
    Map<String, dynamic>? parametres,
  }) async {
    final donnees = await get(chemin, parametres: {
      'page': page,
      'size': taille,
      ...?parametres,
    });
    return PageResponse<T>.fromJson(donnees as Map<String, dynamic>, fromJson);
  }

  /// Récupère une liste non paginée et la convertit avec [fromJson].
  Future<List<T>> getListe<T>(
    String chemin,
    T Function(Map<String, dynamic>) fromJson, {
    Map<String, dynamic>? parametres,
  }) async {
    final donnees = await get(chemin, parametres: parametres);
    return (donnees as List<dynamic>? ?? const [])
        .map((e) => fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<dynamic> post(String chemin, {Object? corps, Map<String, dynamic>? parametres}) {
    return _envoyer('POST', chemin, corps: corps, parametres: parametres);
  }

  Future<dynamic> put(String chemin, {Object? corps}) {
    return _envoyer('PUT', chemin, corps: corps);
  }

  Future<dynamic> patch(String chemin, {Object? corps}) {
    return _envoyer('PATCH', chemin, corps: corps);
  }

  Future<dynamic> delete(String chemin, {Object? corps}) {
    return _envoyer('DELETE', chemin, corps: corps);
  }

  // ── Jeton ─────────────────────────────────────────────────────────────────

  /// Indique si un jeton est présent — l'application distingue le mode invité
  /// du mode connecté sur cette seule base.
  Future<bool> estConnecte() async {
    final prefs = await SharedPreferences.getInstance();
    final jeton = prefs.getString(cleJeton);
    return jeton != null && jeton.isNotEmpty;
  }

  Future<void> enregistrerJeton(String jeton) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(cleJeton, jeton);
  }

  Future<void> effacerJeton() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(cleJeton);
  }

  // ── Interne ───────────────────────────────────────────────────────────────

  Future<dynamic> _envoyer(
    String methode,
    String chemin, {
    Object? corps,
    Map<String, dynamic>? parametres,
  }) async {
    final uri = _construireUri(chemin, parametres);
    final entetes = await _entetes();
    final charge = corps == null ? null : jsonEncode(corps);

    try {
      final reponse = await switch (methode) {
        'GET' => _client.get(uri, headers: entetes),
        'POST' => _client.post(uri, headers: entetes, body: charge),
        'PUT' => _client.put(uri, headers: entetes, body: charge),
        'PATCH' => _client.patch(uri, headers: entetes, body: charge),
        'DELETE' => _client.delete(uri, headers: entetes, body: charge),
        _ => throw ArgumentError('Méthode HTTP non supportée : $methode'),
      }
          .timeout(ApiConfig.timeout);

      return _traiter(reponse);
    } on ApiException {
      rethrow;
    } on SocketException {
      throw const ApiException('Serveur injoignable. Vérifiez votre connexion.');
    } on http.ClientException {
      throw const ApiException('La connexion au serveur a échoué.');
    } catch (_) {
      throw const ApiException('Une erreur inattendue est survenue.');
    }
  }

  Uri _construireUri(String chemin, Map<String, dynamic>? parametres) {
    final uri = Uri.parse('${ApiConfig.baseUrl}$chemin');
    if (parametres == null || parametres.isEmpty) {
      return uri;
    }
    return uri.replace(
      queryParameters: parametres.map((cle, valeur) => MapEntry(cle, '$valeur')),
    );
  }

  Future<Map<String, String>> _entetes() async {
    final prefs = await SharedPreferences.getInstance();
    final jeton = prefs.getString(cleJeton);
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (jeton != null && jeton.isNotEmpty) 'Authorization': 'Bearer $jeton',
    };
  }

  /// Déballe l'enveloppe `ApiResponse` ou lève une [ApiException] détaillée.
  dynamic _traiter(http.Response reponse) {
    final corps = reponse.body.isEmpty
        ? null
        : jsonDecode(utf8.decode(reponse.bodyBytes));

    if (reponse.statusCode >= 200 && reponse.statusCode < 300) {
      if (corps is Map<String, dynamic> && corps.containsKey('success')) {
        return corps['data'];
      }
      return corps;
    }

    // Réponse d'erreur normalisée : { code, message, timestamp }
    final message = corps is Map<String, dynamic>
        ? (corps['message'] as String? ?? _messageParDefaut(reponse.statusCode))
        : _messageParDefaut(reponse.statusCode);
    final code = corps is Map<String, dynamic> ? corps['code'] as String? : null;

    throw ApiException(message, statusCode: reponse.statusCode, code: code);
  }

  String _messageParDefaut(int statut) => switch (statut) {
        401 => 'Votre session a expiré, veuillez vous reconnecter.',
        403 => "Vous n'avez pas les droits nécessaires.",
        404 => 'Ressource introuvable.',
        409 => 'Cette opération est en conflit avec l\'état actuel.',
        >= 500 => 'Le serveur rencontre un problème, réessayez plus tard.',
        _ => 'La requête a échoué (code $statut).',
      };
}
