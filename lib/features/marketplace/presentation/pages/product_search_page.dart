import 'dart:async';

import 'package:flutter/material.dart';
import 'package:dondoni/l10n/app_localizations.dart';

import 'package:dondoni/core/models/article.dart';
import 'package:dondoni/core/network/api_client.dart';
import 'package:dondoni/core/repositories/catalogue_repository.dart';
import 'package:dondoni/core/widgets/vue_async.dart';

import 'product_detail_page.dart';

/// Recherche d'articles côté serveur.
///
/// La saisie est débattue pour ne pas envoyer une requête à chaque frappe.
class ProductSearchPage extends StatefulWidget {
  final bool isGuest;

  const ProductSearchPage({super.key, this.isGuest = false});

  @override
  State<ProductSearchPage> createState() => _ProductSearchPageState();
}

class _ProductSearchPageState extends State<ProductSearchPage> {
  static const Duration _delaiSaisie = Duration(milliseconds: 350);

  final TextEditingController _controleur = TextEditingController();
  final CatalogueRepository _catalogue = CatalogueRepository();

  Timer? _minuteur;
  late Future<PageResponse<Article>> _resultats;

  @override
  void initState() {
    super.initState();
    _resultats = _catalogue.articles();
    _controleur.addListener(_surSaisie);
  }

  @override
  void dispose() {
    _minuteur?.cancel();
    _controleur.removeListener(_surSaisie);
    _controleur.dispose();
    super.dispose();
  }

  void _surSaisie() {
    _minuteur?.cancel();
    _minuteur = Timer(_delaiSaisie, _lancerRecherche);
  }

  void _lancerRecherche() {
    final terme = _controleur.text.trim();
    setState(() {
      _resultats = terme.isEmpty
          ? _catalogue.articles()
          : _catalogue.rechercherArticles(terme);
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

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new_rounded, color: onSurface),
          onPressed: () => Navigator.pop(context),
        ),
        title: Container(
          height: 44,
          decoration: BoxDecoration(
            color: theme.cardColor,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: onSurface.withValues(alpha: 0.08)),
          ),
          child: TextField(
            controller: _controleur,
            style: TextStyle(color: onSurface, fontSize: 14),
            autofocus: true,
            textInputAction: TextInputAction.search,
            onSubmitted: (_) => _lancerRecherche(),
            decoration: InputDecoration(
              hintText: isFrench ? 'Rechercher un produit...' : 'Search product...',
              hintStyle: TextStyle(color: onSurface.withValues(alpha: 0.4), fontSize: 14),
              prefixIcon: Icon(Icons.search, color: onSurface.withValues(alpha: 0.4), size: 20),
              suffixIcon: _controleur.text.isNotEmpty
                  ? IconButton(
                      icon: Icon(Icons.clear, color: onSurface.withValues(alpha: 0.4), size: 18),
                      onPressed: () => _controleur.clear(),
                    )
                  : null,
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(vertical: 12),
            ),
          ),
        ),
      ),
      body: VueAsync<PageResponse<Article>>(
        future: _resultats,
        onRetry: _lancerRecherche,
        estVide: (page) => page.estVide,
        messageVide: isFrench ? 'Aucun produit trouvé' : 'No products found',
        builder: (context, page) => SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                isFrench
                    ? 'Résultats de recherche (${page.totalElements})'
                    : 'Search results (${page.totalElements})',
                style: TextStyle(color: onSurface, fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              GridView.builder(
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
            ],
          ),
        ),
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
                bottom: 8,
                left: 8,
                right: 8,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.65),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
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
                                color: Color(0xFFEF2B2D),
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
