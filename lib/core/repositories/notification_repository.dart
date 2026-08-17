import '../config/api_config.dart';
import '../models/notification_item.dart';
import '../network/api_client.dart';

/// Centre de notifications de l'utilisateur connecté.
class NotificationRepository {
  NotificationRepository({ApiClient? client}) : _client = client ?? ApiClient();

  final ApiClient _client;

  /// Notifications visibles, éventuellement filtrées par type.
  ///
  /// [types] correspond aux onglets du mobile : `PAIEMENT` pour « Paiements »,
  /// `ALERTE`, `SYSTEME` et `PROMO` pour « Système ».
  Future<PageResponse<NotificationItem>> mesNotifications({
    List<String>? types,
    int page = 0,
    int taille = ApiConfig.taillePage,
  }) {
    return _client.getPage(
      '/notifications/mes',
      NotificationItem.fromJson,
      page: page,
      taille: taille,
      parametres: (types == null || types.isEmpty) ? null : {'types': types.join(',')},
    );
  }

  Future<int> compterNonLues() async {
    final donnees = await _client.get('/notifications/non-lues/compteur');
    return (donnees as num?)?.toInt() ?? 0;
  }

  Future<void> marquerLue(int id) => _client.patch('/notifications/$id/lue');

  Future<void> marquerToutesLues() => _client.post('/notifications/toutes-lues');

  Future<void> supprimer(int id) => _client.delete('/notifications/mes/$id');

  Future<void> supprimerToutes() => _client.delete('/notifications/mes');
}
