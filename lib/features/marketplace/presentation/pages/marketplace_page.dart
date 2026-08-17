import 'package:flutter/material.dart';
import 'package:dondoni/l10n/app_localizations.dart';

import 'package:dondoni/core/models/article.dart';
import 'package:dondoni/core/models/categorie.dart';
import 'package:dondoni/core/network/api_client.dart';
import 'package:dondoni/core/repositories/catalogue_repository.dart';
import 'package:dondoni/core/widgets/vue_async.dart';

import 'product_detail_page.dart';

/// Écran « Marché » : catalogue des articles des boutiques partenaires.
///
/// Les catégories et les articles proviennent du backend ; la lecture est
/// publique, l'écran fonctionne donc aussi en mode invité.
class MarketplacePage extends StatefulWidget {
  final bool isGuest;

  const MarketplacePage({super.key, this.isGuest = false});

  @override
  State<MarketplacePage> createState() => _MarketplacePageState();
}

class _MarketplacePageState extends State<MarketplacePage> {
  final CatalogueRepository _catalogue = CatalogueRepository();

  late Future<List<Categorie>> _categories;
  late Future<PageResponse<Article>> _articles;

  /// `null` correspond à l'onglet « Tout ».
  Categorie? _categorieSelectionnee;

  @override
  void initState() {
    super.initState();
    _categories = _catalogue.categoriesProduits();
    _articles = _catalogue.articles();
  }

  void _chargerArticles() {
    setState(() {
      _articles = _catalogue.articles(categorieId: _categorieSelectionnee?.id);
    });
  }

  void _selectionner(Categorie? categorie) {
    setState(() {
      _categorieSelectionnee = categorie;
      _articles = _catalogue.articles(categorieId: categorie?.id);
    });
  }

  void _ouvrirFiche(Article article) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ProductDetailPage(article: article, isGuest: widget.isGuest),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final onSurface = theme.colorScheme.onSurface;
    final isFrench = Localizations.localeOf(context).languageCode == 'fr';

    return RefreshIndicator(
      onRefresh: () async {
        setState(() {
          _categories = _catalogue.categoriesProduits();
          _articles = _catalogue.articles(categorieId: _categorieSelectionnee?.id);
        });
        await _articles;
      },
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.only(bottom: 100.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Text(
                localizations.marketplaceTitle,
                style: TextStyle(color: onSurface, fontSize: 24, fontWeight: FontWeight.bold),
              ),
            ),

            _construireCategories(isFrench),
            const SizedBox(height: 24),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              child: Text(
                _categorieSelectionnee?.nom ?? (isFrench ? 'Produits à la une' : 'Featured products'),
                style: TextStyle(color: onSurface, fontSize: 20, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 16),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: VueAsync<PageResponse<Article>>(
                future: _articles,
                onRetry: _chargerArticles,
                estVide: (page) => page.estVide,
                messageVide: isFrench
                    ? 'Aucun article dans cette catégorie.'
                    : 'No product in this category.',
                builder: (context, page) => GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 0.98,
                  ),
                  itemCount: page.contenu.length,
                  itemBuilder: (context, index) =>
                      _construireCarte(page.contenu[index], localizations),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _construireCategories(bool isFrench) {
    return SizedBox(
      height: 140,
      child: VueAsync<List<Categorie>>(
        future: _categories,
        onRetry: () => setState(() => _categories = _catalogue.categoriesProduits()),
        builder: (context, categories) {
          // La première vignette réinitialise le filtre.
          final entrees = <Categorie?>[null, ...categories];

          return ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            scrollDirection: Axis.horizontal,
            itemCount: entrees.length,
            itemBuilder: (context, index) {
              final categorie = entrees[index];
              final estSelectionnee = categorie?.id == _categorieSelectionnee?.id;
              final libelle = categorie?.nom ?? (isFrench ? 'Tout' : 'All');

              return GestureDetector(
                onTap: () => _selectionner(categorie),
                child: Container(
                  width: 180,
                  margin: const EdgeInsets.symmetric(horizontal: 6.0),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    border: estSelectionnee
                        ? Border.all(color: Theme.of(context).colorScheme.primary, width: 3)
                        : null,
                    image: DecorationImage(
                      image: ImageReseau.provider(categorie?.imageUrl),
                      fit: BoxFit.cover,
                    ),
                  ),
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(6),
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.black.withValues(alpha: 0.1),
                          Colors.black.withValues(alpha: 0.7),
                        ],
                      ),
                    ),
                    alignment: Alignment.bottomCenter,
                    padding: const EdgeInsets.all(12.0),
                    child: Text(
                      libelle,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _construireCarte(Article article, AppLocalizations localizations) {
    final primaryColor = Theme.of(context).colorScheme.primary;

    return GestureDetector(
      onTap: () => _ouvrirFiche(article),
      child: Container(
        height: 180,
        decoration: BoxDecoration(
          color: const Color(0xFF161719),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Stack(
            children: [
              Positioned.fill(child: ImageReseau(url: article.imagePrincipale)),
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.black.withValues(alpha: 0.2),
                        Colors.black.withValues(alpha: 0.85),
                      ],
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        article.nom,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              article.prixFormate,
                              style: const TextStyle(
                                color: Color(0xFFFFD23F),
                                fontWeight: FontWeight.bold,
                                fontSize: 11,
                              ),
                            ),
                          ),
                          const SizedBox(width: 4),
                          ElevatedButton(
                            onPressed: () => _ouvrirFiche(article),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: primaryColor,
                              minimumSize: const Size(60, 26),
                              padding: const EdgeInsets.symmetric(horizontal: 10),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                            ),
                            child: Text(
                              localizations.buyProduct,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
