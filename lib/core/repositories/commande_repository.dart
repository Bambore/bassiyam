import '../config/api_config.dart';
import '../models/commande.dart';
import '../network/api_client.dart';

/// Commandes du marché et modalités de règlement.
class CommandeRepository {
  CommandeRepository({ApiClient? client}) : _client = client ?? ApiClient();

  final ApiClient _client;

  /// Commandes de l'utilisateur connecté — écran « Mes commandes ».
  Future<PageResponse<Commande>> mesCommandes({
    int page = 0,
    int taille = ApiConfig.taillePage,
  }) {
    return _client.getPage('/commandes/mes', Commande.fromJson, page: page, taille: taille);
  }

  Future<Commande> parId(int id) async {
    final donnees = await _client.get('/commandes/mes/$id');
    return Commande.fromJson(donnees as Map<String, dynamic>);
  }

  /// Passe une commande au comptant — bouton « Tout payer ».
  Future<Commande> commanderComptant({
    required int articleId,
    int quantite = 1,
    String? adresseLivraison,
    String? telephoneLivraison,
  }) {
    return _commander(
      articleId: articleId,
      quantite: quantite,
      modePaiement: 'COMPTANT',
      adresseLivraison: adresseLivraison,
      telephoneLivraison: telephoneLivraison,
    );
  }

  /// Passe une commande échelonnée — bouton « Petit à petit ».
  ///
  /// [nombreEcheances] pilote la génération de l'échéancier mensuel.
  Future<Commande> commanderEchelonne({
    required int articleId,
    int quantite = 1,
    int nombreEcheances = 3,
    String? adresseLivraison,
    String? telephoneLivraison,
  }) {
    return _commander(
      articleId: articleId,
      quantite: quantite,
      modePaiement: 'ECHELONNE',
      nombreEcheances: nombreEcheances,
      adresseLivraison: adresseLivraison,
      telephoneLivraison: telephoneLivraison,
    );
  }

  Future<void> annuler(int id) => _client.post('/commandes/$id/annuler');

  Future<Commande> _commander({
    required int articleId,
    required int quantite,
    required String modePaiement,
    int? nombreEcheances,
    String? adresseLivraison,
    String? telephoneLivraison,
  }) async {
    final donnees = await _client.post('/commandes', corps: {
      'lignes': [
        {'articleId': articleId, 'quantite': quantite}
      ],
      'modePaiement': modePaiement,
      if (nombreEcheances != null) 'nombreEcheances': nombreEcheances,
      if (adresseLivraison != null) 'adresseLivraison': adresseLivraison,
      if (telephoneLivraison != null) 'telephoneLivraison': telephoneLivraison,
    });
    return Commande.fromJson(donnees as Map<String, dynamic>);
  }
}
