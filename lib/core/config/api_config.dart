/// Configuration d'accès à l'API Doni-Doni.
///
/// L'URL est surchargeable au build sans toucher au code :
/// `flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8081/api`
/// (`10.0.2.2` est l'hôte de la machine vu depuis l'émulateur Android).
class ApiConfig {
  const ApiConfig._();

  /// Racine de l'API, sans barre oblique finale.
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://206.189.4.226:8181/api',
  );

  /// Délai au-delà duquel une requête est abandonnée.
  static const Duration timeout = Duration(seconds: 20);

  /// Taille de page demandée par défaut aux listes paginées.
  static const int taillePage = 20;
}
