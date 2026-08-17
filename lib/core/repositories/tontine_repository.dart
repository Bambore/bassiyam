import '../config/api_config.dart';
import '../models/participant.dart';
import '../models/tontine.dart';
import '../network/api_client.dart';

/// Tontines d'acquisition et cotisations associées.
class TontineRepository {
  TontineRepository({ApiClient? client}) : _client = client ?? ApiClient();

  final ApiClient _client;

  /// Tontines d'un statut donné : `EN_ATTENTE`, `EN_COURS` ou `FERMEE`.
  Future<PageResponse<Tontine>> parStatut(
    String statut, {
    int page = 0,
    int taille = ApiConfig.taillePage,
  }) {
    return _client.getPage('/tontines/statut/$statut', Tontine.fromJson, page: page, taille: taille);
  }

  Future<Tontine> parId(int id) async {
    final donnees = await _client.get('/tontines/$id');
    return Tontine.fromJson(donnees as Map<String, dynamic>);
  }

  Future<PageResponse<Tontine>> mesTontines({
    int page = 0,
    int taille = ApiConfig.taillePage,
  }) {
    return _client.getPage('/tontines/mes', Tontine.fromJson, page: page, taille: taille);
  }

  Future<List<Participant>> participants(int id) =>
      _client.getListe('/tontines/$id/participants', Participant.fromJson);

  /// Inscrit l'utilisateur connecté à une tontine encore en attente.
  Future<Participant> participer(int id) async {
    final donnees = await _client.post('/tontines/$id/participer');
    return Participant.fromJson(donnees as Map<String, dynamic>);
  }

  /// Échéancier de cotisations de l'utilisateur pour cette tontine.
  Future<List<Cotisation>> mesCotisations(int id) =>
      _client.getListe('/tontines/$id/mes-cotisations', Cotisation.fromJson);
}
