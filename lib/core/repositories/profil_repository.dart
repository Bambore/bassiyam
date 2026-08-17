import '../config/api_config.dart';
import '../models/cadeau.dart';
import '../models/profil.dart';
import '../network/api_client.dart';

/// Profil, préférences et avantages de l'utilisateur connecté.
class ProfilRepository {
  ProfilRepository({ApiClient? client}) : _client = client ?? ApiClient();

  final ApiClient _client;

  /// Profil du porteur du jeton ; il est provisionné au premier appel.
  Future<Profil> monProfil() async {
    final donnees = await _client.get('/profil');
    return Profil.fromJson(donnees as Map<String, dynamic>);
  }

  /// Met à jour les champs fournis ; les autres restent inchangés.
  Future<Profil> mettreAJour({
    String? nomComplet,
    String? email,
    String? telephone,
    String? ville,
    String? photoUrl,
    String? langue,
    bool? themeSombre,
    bool? biometrieActivee,
    bool? notificationsActivees,
  }) async {
    final donnees = await _client.put('/profil', corps: {
      if (nomComplet != null) 'nomComplet': nomComplet,
      if (email != null && email.isNotEmpty) 'email': email,
      if (telephone != null && telephone.isNotEmpty) 'telephone': telephone,
      if (ville != null) 'ville': ville,
      if (photoUrl != null) 'photoUrl': photoUrl,
      if (langue != null) 'langue': langue,
      if (themeSombre != null) 'themeSombre': themeSombre,
      if (biometrieActivee != null) 'biometrieActivee': biometrieActivee,
      if (notificationsActivees != null) 'notificationsActivees': notificationsActivees,
    });
    return Profil.fromJson(donnees as Map<String, dynamic>);
  }

  /// Suppression de compte demandée depuis l'écran Profil.
  Future<void> supprimerMonCompte() => _client.delete('/profil');

  /// Compteurs affichés sur l'accueil.
  Future<TableauDeBord> tableauDeBord() async {
    final donnees = await _client.get('/profil/tableau-de-bord');
    return TableauDeBord.fromJson(donnees as Map<String, dynamic>);
  }

  /// Cadeaux de l'utilisateur — écran « Mes Cadeaux ».
  Future<PageResponse<Cadeau>> mesCadeaux({
    int page = 0,
    int taille = ApiConfig.taillePage,
  }) {
    return _client.getPage('/cadeaux/mes', Cadeau.fromJson, page: page, taille: taille);
  }

  Future<void> utiliserCadeau(int id) => _client.post('/cadeaux/$id/utiliser');
}
