import '../config/api_config.dart';
import '../models/groupage.dart';
import '../models/participant.dart';
import '../models/sondage.dart';
import '../network/api_client.dart';

/// Groupages et sondages associés.
class GroupageRepository {
  GroupageRepository({ApiClient? client}) : _client = client ?? ApiClient();

  final ApiClient _client;

  /// Groupages ouverts aux adhésions — onglet « Groupages disponibles ».
  Future<PageResponse<Groupage>> disponibles({
    int page = 0,
    int taille = ApiConfig.taillePage,
  }) {
    return _client.getPage('/groupages/statut/OUVERT', Groupage.fromJson, page: page, taille: taille);
  }

  Future<Groupage> parId(int id) async {
    final donnees = await _client.get('/groupages/$id');
    return Groupage.fromJson(donnees as Map<String, dynamic>);
  }

  /// Groupages auxquels l'utilisateur connecté participe.
  Future<PageResponse<Groupage>> mesGroupages({
    int page = 0,
    int taille = ApiConfig.taillePage,
  }) {
    return _client.getPage('/groupages/mes', Groupage.fromJson, page: page, taille: taille);
  }

  Future<List<Participant>> participants(int id) =>
      _client.getListe('/groupages/$id/participants', Participant.fromJson);

  /// Inscrit l'utilisateur connecté au groupage.
  ///
  /// Lève une `ApiException` si le groupage est complet, fermé, ou déjà rejoint.
  Future<Participant> participer(int id) async {
    final donnees = await _client.post('/groupages/$id/participer');
    return Participant.fromJson(donnees as Map<String, dynamic>);
  }

  Future<void> quitter(int id) => _client.delete('/groupages/$id/participer');

  // ── Sondages ──────────────────────────────────────────────────────────────

  /// Sondages ouverts au vote.
  Future<PageResponse<Sondage>> sondagesOuverts({
    int page = 0,
    int taille = ApiConfig.taillePage,
  }) {
    return _client.getPage('/sondages/statut/OUVERT', Sondage.fromJson, page: page, taille: taille);
  }

  Future<List<OptionSondage>> optionsSondage(int sondageId) =>
      _client.getListe('/sondages/$sondageId/options', OptionSondage.fromJson);

  /// Soumet la proposition « produit + destination » de l'utilisateur.
  Future<VoteSondage> voter({
    required int sondageId,
    required int optionId,
    required int paysId,
  }) async {
    final donnees = await _client.post(
      '/sondages/$sondageId/voter',
      corps: {'optionId': optionId, 'paysId': paysId},
    );
    return VoteSondage.fromJson(donnees as Map<String, dynamic>);
  }

  /// Vote déjà soumis par l'utilisateur, ou `null` s'il n'a pas encore voté.
  Future<VoteSondage?> monVote(int sondageId) async {
    final donnees = await _client.get('/sondages/$sondageId/mon-vote');
    if (donnees == null) return null;
    return VoteSondage.fromJson(donnees as Map<String, dynamic>);
  }
}
