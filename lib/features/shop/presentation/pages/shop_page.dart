import 'package:flutter/material.dart';
import 'package:dondoni/l10n/app_localizations.dart';

import 'package:dondoni/core/models/boutique.dart';
import 'package:dondoni/core/models/categorie.dart';
import 'package:dondoni/core/network/api_client.dart';
import 'package:dondoni/core/repositories/catalogue_repository.dart';
import 'package:dondoni/core/widgets/vue_async.dart';

/// Écran « Boutiques Partenaires » : annuaire alimenté par le backend.
class ShopPage extends StatefulWidget {
  const ShopPage({super.key});

  @override
  State<ShopPage> createState() => _ShopPageState();
}

class _ShopPageState extends State<ShopPage> {
  final CatalogueRepository _catalogue = CatalogueRepository();

  late Future<List<Categorie>> _categories;
  late Future<PageResponse<Boutique>> _boutiques;

  /// `null` correspond à l'onglet « Tout ».
  Categorie? _categorieSelectionnee;

  @override
  void initState() {
    super.initState();
    _categories = _catalogue.categoriesBoutiques();
    _boutiques = _catalogue.boutiques();
  }

  void _selectionner(Categorie? categorie) {
    setState(() {
      _categorieSelectionnee = categorie;
      _boutiques = _catalogue.boutiques(categorieId: categorie?.id);
    });
  }

  void _rechargerBoutiques() {
    setState(() {
      _boutiques = _catalogue.boutiques(categorieId: _categorieSelectionnee?.id);
    });
  }

  // ── Fiche boutique ────────────────────────────────────────────────────────

  void _afficherFiche(Boutique boutique, AppLocalizations localizations) {
    final theme = Theme.of(context);
    final onSurface = theme.colorScheme.onSurface;
    final primaryColor = theme.colorScheme.primary;
    final isFrench = Localizations.localeOf(context).languageCode == 'fr';

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: theme.cardColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        title: Text(
          boutique.nom,
          style: TextStyle(color: onSurface, fontWeight: FontWeight.bold, fontSize: 20),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (boutique.categorieNom != null)
              Text(
                boutique.categorieNom!,
                style: TextStyle(color: primaryColor, fontWeight: FontWeight.bold, fontSize: 14),
              ),
            const SizedBox(height: 16),
            _ligneInfo(Icons.phone, localizations.shopPhone(boutique.telephone ?? '—'), primaryColor, onSurface),
            const SizedBox(height: 12),
            _ligneInfo(Icons.location_on, localizations.shopAddress(boutique.adresseComplete), primaryColor, onSurface),
            const SizedBox(height: 12),
            _ligneInfo(Icons.access_time, localizations.shopHours(boutique.horaires ?? '—'), primaryColor, onSurface),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              isFrench ? 'Fermer' : 'Close',
              style: TextStyle(
                color: onSurface.withValues(alpha: 0.5),
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          ElevatedButton.icon(
            onPressed: boutique.telephone == null
                ? null
                : () {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          isFrench
                              ? 'Appel de ${boutique.nom} : ${boutique.telephone}'
                              : 'Calling ${boutique.nom}: ${boutique.telephone}',
                        ),
                      ),
                    );
                  },
            icon: const Icon(Icons.phone, color: Colors.white, size: 16),
            label: Text(isFrench ? 'Appeler' : 'Call'),
            style: ElevatedButton.styleFrom(
              backgroundColor: primaryColor,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              minimumSize: const Size(100, 36),
            ),
          ),
        ],
      ),
    );
  }

  Widget _ligneInfo(IconData icone, String texte, Color couleurIcone, Color onSurface) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icone, size: 18, color: couleurIcone),
        const SizedBox(width: 8),
        Expanded(
          child: Text(texte, style: TextStyle(color: onSurface.withValues(alpha: 0.8))),
        ),
      ],
    );
  }

  // ── Rendu ─────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final onSurface = theme.colorScheme.onSurface;
    final isFrench = Localizations.localeOf(context).languageCode == 'fr';

    return RefreshIndicator(
      onRefresh: () async {
        setState(() {
          _categories = _catalogue.categoriesBoutiques();
          _boutiques = _catalogue.boutiques(categorieId: _categorieSelectionnee?.id);
        });
        await _boutiques;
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
                localizations.shopTitle,
                style: TextStyle(color: onSurface, fontSize: 24, fontWeight: FontWeight.bold),
              ),
            ),

            _construireCategories(isFrench),
            const SizedBox(height: 24),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              child: Text(
                _categorieSelectionnee?.nom ?? (isFrench ? 'Boutiques à la une' : 'Featured shops'),
                style: TextStyle(color: onSurface, fontSize: 20, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 16),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: VueAsync<PageResponse<Boutique>>(
                future: _boutiques,
                onRetry: _rechargerBoutiques,
                estVide: (page) => page.estVide,
                messageVide: isFrench
                    ? 'Aucune boutique dans cette catégorie.'
                    : 'No shop in this category.',
                builder: (context, page) => GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 1.05,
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
        onRetry: () => setState(() => _categories = _catalogue.categoriesBoutiques()),
        builder: (context, categories) {
          final entrees = <Categorie?>[null, ...categories];

          return ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            scrollDirection: Axis.horizontal,
            itemCount: entrees.length,
            itemBuilder: (context, index) {
              final categorie = entrees[index];
              final estSelectionnee = categorie?.id == _categorieSelectionnee?.id;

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
                      categorie?.nom ?? (isFrench ? 'Tout' : 'All'),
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

  Widget _construireCarte(Boutique boutique, AppLocalizations localizations) {
    final primaryColor = Theme.of(context).colorScheme.primary;

    return GestureDetector(
      onTap: () => _afficherFiche(boutique, localizations),
      child: Container(
        height: 170,
        decoration: BoxDecoration(
          color: const Color(0xFF161719),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Stack(
            children: [
              Positioned.fill(child: ImageReseau(url: boutique.imageUrl)),
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: Container(
                  padding: const EdgeInsets.all(12),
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
                        boutique.nom,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(Icons.storefront, size: 12, color: primaryColor),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              boutique.categorieNom ?? boutique.ville ?? '',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.7),
                                fontSize: 11,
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
