import '../config/api_config.dart';
import '../models/article.dart';
import '../models/boutique.dart';
import '../models/categorie.dart';
import '../models/pays.dart';
import '../network/api_client.dart';

/// Accès au catalogue : catégories, boutiques partenaires, articles et
/// destinations d'approvisionnement.
///
/// Toutes ces lectures sont publiques : elles fonctionnent en mode invité.
class CatalogueRepository {
  CatalogueRepository({ApiClient? client}) : _client = client ?? ApiClient();

  final ApiClient _client;

  // ── Catégories ────────────────────────────────────────────────────────────

  /// Catégories d'articles, dans l'ordre d'affichage du carrousel.
  Future<List<Categorie>> categoriesProduits() =>
      _client.getListe('/categories/type/PRODUIT', Categorie.fromJson);

  /// Catégories de boutiques partenaires.
  Future<List<Categorie>> categoriesBoutiques() =>
      _client.getListe('/categories/type/BOUTIQUE', Categorie.fromJson);

  // ── Boutiques ─────────────────────────────────────────────────────────────

  Future<PageResponse<Boutique>> boutiques({
    int page = 0,
    int taille = ApiConfig.taillePage,
    int? categorieId,
  }) {
    final chemin = categorieId == null ? '/boutiques' : '/boutiques/categorie/$categorieId';
    return _client.getPage(chemin, Boutique.fromJson, page: page, taille: taille);
  }

  // ── Articles ──────────────────────────────────────────────────────────────

  Future<PageResponse<Article>> articles({
    int page = 0,
    int taille = ApiConfig.taillePage,
    int? categorieId,
  }) {
    final chemin = categorieId == null ? '/articles' : '/articles/categorie/$categorieId';
    return _client.getPage(chemin, Article.fromJson, page: page, taille: taille);
  }

  /// Recherche plein texte de l'écran « Rechercher un produit ».
  Future<PageResponse<Article>> rechercherArticles(
    String terme, {
    int page = 0,
    int taille = ApiConfig.taillePage,
  }) {
    return _client.getPage(
      '/articles/recherche',
      Article.fromJson,
      page: page,
      taille: taille,
      parametres: {'terme': terme},
    );
  }

  /// Fiche produit détaillée ; comptabilise la consultation côté serveur.
  Future<Article> article(int id) async {
    final donnees = await _client.get('/articles/$id/fiche');
    return Article.fromJson(donnees as Map<String, dynamic>);
  }

  // ── Destinations ──────────────────────────────────────────────────────────

  /// Destinations sélectionnables dans le formulaire de sondage.
  Future<List<Pays>> destinations() => _client.getListe('/pays/actifs', Pays.fromJson);
}
