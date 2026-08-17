import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:dondoni/l10n/app_localizations.dart';
import 'package:dondoni/features/auth/presentation/pages/sign_in_page.dart';
import 'package:dondoni/features/groupage/presentation/pages/groupage_page.dart';
import 'package:dondoni/features/tontine/presentation/pages/tontine_page.dart';
import 'package:dondoni/features/marketplace/presentation/pages/marketplace_page.dart';
import 'package:dondoni/features/marketplace/presentation/pages/product_search_page.dart';
import 'package:dondoni/features/profile/presentation/pages/profile_page.dart';
import 'package:dondoni/features/notifications/presentation/pages/notifications_page.dart';
import 'package:dondoni/features/marketplace/presentation/pages/product_detail_page.dart';
import 'package:dondoni/features/groupage/presentation/pages/groupage_detail_page.dart';

import 'package:dondoni/core/models/article.dart';
import 'package:dondoni/core/models/categorie.dart';
import 'package:dondoni/core/models/groupage.dart';
import 'package:dondoni/core/network/api_client.dart';
import 'package:dondoni/core/network/api_exception.dart';
import 'package:dondoni/core/repositories/catalogue_repository.dart';
import 'package:dondoni/core/repositories/groupage_repository.dart';
import 'package:dondoni/core/repositories/profil_repository.dart';
import 'package:dondoni/core/widgets/vue_async.dart';

class HomePage extends StatefulWidget {
  final bool isGuest;
  const HomePage({super.key, this.isGuest = false});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final CatalogueRepository _catalogue = CatalogueRepository();
  final GroupageRepository _groupages = GroupageRepository();
  final ProfilRepository _profils = ProfilRepository();

  int _currentIndex = 0;
  String _profileName = '';

  late Future<List<Categorie>> _categories;
  late Future<PageResponse<Article>> _articlesEnAvant;
  late Future<PageResponse<Groupage>> _groupagesEnAvant;

  @override
  void initState() {
    super.initState();
    _categories = _catalogue.categoriesProduits();
    _articlesEnAvant = _catalogue.articles(taille: 4);
    _groupagesEnAvant = _groupages.disponibles(taille: 4);
    _loadProfileName();
  }

  /// Nom affiché dans l'entête : cache local d'abord, profil serveur ensuite.
  Future<void> _loadProfileName() async {
    final prefs = await SharedPreferences.getInstance();
    if (mounted) {
      setState(() => _profileName = prefs.getString('profile_name') ?? '');
    }

    if (widget.isGuest) return;
    try {
      final profil = await _profils.monProfil();
      if (!mounted) return;
      setState(() => _profileName = profil.nomComplet ?? _profileName);
      await prefs.setString('profile_name', profil.nomComplet ?? '');
    } on ApiException {
      // Le nom en cache reste affiché.
    }
  }

  bool _checkGuestAction(BuildContext context) {
    if (widget.isGuest) {
      final localizations = AppLocalizations.of(context)!;
      final theme = Theme.of(context);
      showDialog(
        context: context,
        builder: (context) {
          return AlertDialog(
            backgroundColor: theme.cardColor,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            title: Text(
              localizations.loginRequiredTitle,
              style: TextStyle(
                color: theme.colorScheme.onSurface,
                fontWeight: FontWeight.bold,
              ),
            ),
            content: Text(
              localizations.loginRequiredMessage,
              style: TextStyle(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(
                  localizations.cancel,
                  style: TextStyle(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              TextButton(
                onPressed: () {
                  Navigator.pop(context); // Dismiss dialog
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const SignInPage(),
                    ),
                  );
                },
                child: Text(
                  localizations.signIn,
                  style: TextStyle(
                    color: theme.colorScheme.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          );
        },
      );
      return true;
    }
    return false;
  }

  Widget _buildBody(BuildContext context, AppLocalizations localizations) {
    switch (_currentIndex) {
      case 0:
        return SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: 100.0),
          child: _buildHomeContent(context, localizations),
        );
      case 1:
        return GroupagePage(isGuest: widget.isGuest);
      case 2:
        return MarketplacePage(isGuest: widget.isGuest);
      case 3:
        return const ProfilePage();
      default:
        return SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: 100.0),
          child: _buildHomeContent(context, localizations),
        );
    }
  }

  Widget _buildHomeContent(BuildContext context, AppLocalizations localizations) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 16),
        _buildHeader(context, localizations),
        const SizedBox(height: 24),
        _buildQuickActionsSection(context, localizations),
        const SizedBox(height: 24),
        _buildSectionHeader(localizations.categories),
        const SizedBox(height: 12),
        _buildCategoriesList(),
        const SizedBox(height: 24),
        _buildSectionHeader(localizations.topCollection),
        const SizedBox(height: 16),
        _grilleArticles(),
        const SizedBox(height: 24),
        _buildSectionHeader(localizations.topAuctions),
        const SizedBox(height: 16),
        _grilleGroupages(),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;

    return Scaffold(
      body: Stack(
        children: [
          SizedBox.expand(
            child: SafeArea(
              bottom: false,
              child: _buildBody(context, localizations),
            ),
          ),
          Positioned(
            bottom: 24,
            left: 0,
            right: 0,
            child: _buildFloatingBottomBar(context, localizations),
          ),
        ],
      ),
    );
  }

  // User Profile, Greetings and notification bell
  Widget _buildHeader(BuildContext context, AppLocalizations localizations) {
    final onSurface = Theme.of(context).colorScheme.onSurface;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20.0),
      child: Row(
        children: [
          // Avatar photo frame
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: onSurface.withValues(alpha: 0.1),
              border: Border.all(color: onSurface.withValues(alpha: 0.2), width: 1.5),
            ),
            child: Icon(Icons.person, color: onSurface),
          ),
          const SizedBox(width: 12),
          // Greetings
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.isGuest
                      ? (Localizations.localeOf(context).languageCode == 'fr'
                          ? 'Veuillez vous connecter !!'
                          : 'Please sign in !')
                      : (Localizations.localeOf(context).languageCode == 'fr'
                          ? 'Salut $_profileName'
                          : 'Hii $_profileName'),
                  style: TextStyle(
                    color: onSurface,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                Text(
                  localizations.homeTimeGreeting,
                  style: TextStyle(
                    color: onSurface.withValues(alpha: 0.55),
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          // Notifications Bell icon
          IconButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const NotificationsPage()),
              );
            },
            icon: const Icon(
              Icons.notifications_none_outlined,
              color: Color(0xFFFFD23F), // Matching exact yellow color
              size: 26,
            ),
          ),
        ],
      ),
    );
  }

  // Title headings with a "See all" action link
  Widget _buildSectionHeader(String title) {
    final onSurface = Theme.of(context).colorScheme.onSurface;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: TextStyle(
              color: onSurface,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            AppLocalizations.of(context)!.seeAll,
            style: TextStyle(
              color: onSurface.withValues(alpha: 0.55),
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  // Catégories du marché, chargées depuis le backend
  Widget _buildCategoriesList() {
    return SizedBox(
      height: 140,
      child: VueAsync<List<Categorie>>(
        future: _categories,
        onRetry: () => setState(() => _categories = _catalogue.categoriesProduits()),
        builder: (context, categories) => ListView.builder(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          scrollDirection: Axis.horizontal,
          itemCount: categories.length,
          itemBuilder: (context, index) {
            final categorie = categories[index];
            return GestureDetector(
              // Le marché applique ensuite son propre filtre par catégorie.
              onTap: () => setState(() => _currentIndex = 2),
              child: Container(
                width: 180,
                margin: const EdgeInsets.symmetric(horizontal: 6.0),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  image: DecorationImage(
                    image: ImageReseau.provider(categorie.imageUrl),
                    fit: BoxFit.cover,
                  ),
                ),
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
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
                    categorie.nom,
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
        ),
      ),
    );
  }

  /// « Top collection » : les articles les plus récents du marché.
  Widget _grilleArticles() {
    final isFrench = Localizations.localeOf(context).languageCode == 'fr';

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: VueAsync<PageResponse<Article>>(
        future: _articlesEnAvant,
        onRetry: () => setState(() => _articlesEnAvant = _catalogue.articles(taille: 4)),
        estVide: (page) => page.estVide,
        messageVide: isFrench ? 'Le catalogue est vide.' : 'The catalogue is empty.',
        builder: (context, page) {
          final articles = page.contenu.take(2).toList();
          return Row(
            children: [
              for (var i = 0; i < articles.length; i++) ...[
                if (i > 0) const SizedBox(width: 12),
                Expanded(
                  child: _carteVisuelle(
                    imageUrl: articles[i].imagePrincipale,
                    titre: articles[i].nom,
                    sousTitre: articles[i].boutiqueNom ?? '',
                    prix: articles[i].prixFormate,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => ProductDetailPage(
                          article: articles[i],
                          isGuest: widget.isGuest,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
              // Conserve la grille à deux colonnes même avec un seul article.
              if (articles.length == 1) ...[
                const SizedBox(width: 12),
                const Expanded(child: SizedBox()),
              ],
            ],
          );
        },
      ),
    );
  }

  /// « Top enchères » : les groupages ouverts aux adhésions.
  Widget _grilleGroupages() {
    final isFrench = Localizations.localeOf(context).languageCode == 'fr';

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: VueAsync<PageResponse<Groupage>>(
        future: _groupagesEnAvant,
        onRetry: () => setState(() => _groupagesEnAvant = _groupages.disponibles(taille: 4)),
        estVide: (page) => page.estVide,
        messageVide: isFrench ? 'Aucun groupage ouvert.' : 'No open group buy.',
        builder: (context, page) {
          final items = page.contenu.take(2).toList();
          return Row(
            children: [
              for (var i = 0; i < items.length; i++) ...[
                if (i > 0) const SizedBox(width: 12),
                Expanded(
                  child: _carteVisuelle(
                    imageUrl: items[i].imagePrincipale,
                    titre: items[i].titre,
                    sousTitre:
                        '${items[i].nombreParticipants}/${items[i].nombreParticipantsCible}',
                    prix: items[i].montantFormate,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => GroupageDetailPage(
                          groupageId: items[i].id,
                          isGuest: widget.isGuest,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
              if (items.length == 1) ...[
                const SizedBox(width: 12),
                const Expanded(child: SizedBox()),
              ],
            ],
          );
        },
      ),
    );
  }

  /// Carte visuelle partagée par les deux sections de l'accueil.
  Widget _carteVisuelle({
    required String? imageUrl,
    required String titre,
    required String sousTitre,
    required String prix,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 240,
        decoration: BoxDecoration(
          color: const Color(0xFF161719),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Stack(
            children: [
              Positioned.fill(child: ImageReseau(url: imageUrl)),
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
                        titre,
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
                          Expanded(
                            child: Text(
                              sousTitre,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.7),
                                fontSize: 11,
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFD23F),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              prix,
                              style: const TextStyle(
                                color: Colors.black,
                                fontWeight: FontWeight.bold,
                                fontSize: 10,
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

  // Floating Bottom Navigation Bar (Mockup 2 layout: White pill with Home selected red, plus search circle)
  Widget _buildFloatingBottomBar(BuildContext context, AppLocalizations localizations) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // Main White Pill Container
        Container(
          height: 60,
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(30),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.4),
                blurRadius: 16,
                offset: const Offset(0, 6),
              )
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildNavItem(
                context,
                Icons.home_filled,
                localizations.navHome,
                isActive: _currentIndex == 0,
                onTap: () {
                  _loadProfileName();
                  setState(() => _currentIndex = 0);
                },
              ),
              _buildNavItem(
                context,
                Icons.groups_outlined,
                localizations.navShop,
                isActive: _currentIndex == 1,
                onTap: () => setState(() => _currentIndex = 1),
              ),
              _buildNavItem(
                context,
                Icons.shopping_bag_outlined,
                localizations.navMarketplace,
                isActive: _currentIndex == 2,
                onTap: () => setState(() => _currentIndex = 2),
              ),
              _buildNavItem(
                context,
                Icons.person_outline,
                localizations.navProfile,
                isActive: _currentIndex == 3,
                onTap: () {
                  if (!_checkGuestAction(context)) {
                    setState(() => _currentIndex = 3);
                  }
                },
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        // Separate Floating White Search Button
        Container(
          height: 60,
          width: 60,
          decoration: BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.4),
                blurRadius: 16,
                offset: const Offset(0, 6),
              )
            ],
          ),
          alignment: Alignment.center,
          child: InkWell(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => ProductSearchPage(isGuest: widget.isGuest),
                ),
              );
            },
            borderRadius: BorderRadius.circular(30),
            child: const Icon(
              Icons.search,
              color: Colors.black,
              size: 26,
            ),
          ),
        ),
      ],
    );
  }

  // Pill menu items
  Widget _buildNavItem(
    BuildContext context,
    IconData icon,
    String label, {
    bool isActive = false,
    VoidCallback? onTap,
  }) {
    if (isActive) {
      return InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1), // Light shade of primary
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: Theme.of(context).colorScheme.primary, size: 20),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  color: Theme.of(context).colorScheme.primary,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: Colors.black, size: 20),
            const SizedBox(height: 1),
            Text(
              label,
              style: const TextStyle(
                color: Colors.black,
                fontSize: 9,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickActionsSection(BuildContext context, AppLocalizations localizations) {
    final theme = Theme.of(context);
    final primaryColor = theme.colorScheme.primary;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20.0),
      child: Column(
        children: [
          // Row of 3 menu items
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Recharge
              Expanded(
                child: _buildActionItem(
                  context,
                  label: localizations.homeRecharge,
                  iconWidget: _buildOrdersIcon(),
                  onTap: () {
                    if (!_checkGuestAction(context)) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(localizations.homeRecharge)),
                      );
                    }
                  },
                ),
              ),
              // Payments
              Expanded(
                child: _buildActionItem(
                  context,
                  label: localizations.homePayments,
                  iconWidget: _buildExpensesIcon(),
                  onTap: () {
                    if (!_checkGuestAction(context)) {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => TontinePage(isGuest: widget.isGuest),
                        ),
                      );
                    }
                  },
                ),
              ),
              // My Gifts
              Expanded(
                child: _buildActionItem(
                  context,
                  label: localizations.homeMyGifts,
                  iconWidget: _buildGiftsIcon(),
                  onTap: () {
                    if (!_checkGuestAction(context)) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(localizations.homeMyGifts)),
                      );
                    }
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          // Pay your rent little by little button
          Container(
            height: 56,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(28),
              border: Border.all(color: primaryColor, width: 3),
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () {
                  if (!_checkGuestAction(context)) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(localizations.homePayRent)),
                    );
                  }
                },
                borderRadius: BorderRadius.circular(25),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24.0),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          localizations.homePayRent,
                          style: TextStyle(
                            color: primaryColor,
                            fontWeight: FontWeight.w800,
                            fontSize: 16,
                          ),
                        ),
                      ),
                      Icon(
                        Icons.arrow_forward_ios_rounded,
                        color: primaryColor,
                        size: 16,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionItem(BuildContext context, {required String label, required Widget iconWidget, VoidCallback? onTap}) {
    final onSurface = Theme.of(context).colorScheme.onSurface;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8.0),
        child: Column(
          children: [
            iconWidget,
            const SizedBox(height: 12),
            Text(
              label,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: onSurface,
                fontWeight: FontWeight.w700,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOrdersIcon() {
    return Container(
      width: 80,
      height: 80,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primary, // Navy Blue primary
        borderRadius: BorderRadius.circular(16),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Order document
          Positioned(
            bottom: 16,
            child: Container(
              width: 44,
              height: 48,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(6),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.15),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  )
                ],
              ),
              padding: const EdgeInsets.all(6),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Document lines
                  Container(width: 24, height: 4, color: Colors.grey[400]),
                  const SizedBox(height: 4),
                  Container(width: 32, height: 4, color: Colors.grey[300]),
                  const SizedBox(height: 4),
                  Container(width: 20, height: 4, color: Colors.grey[300]),
                  const SizedBox(height: 4),
                  Container(width: 28, height: 4, color: Colors.grey[300]),
                ],
              ),
            ),
          ),
          // Checkmark status circle overlapping
          const Positioned(
            right: 14,
            bottom: 12,
            child: CircleAvatar(
              radius: 10,
              backgroundColor: Color(0xFFFFD23F), // Golden check circle
              child: Icon(
                Icons.check,
                color: Colors.black,
                size: 14,
                weight: 3.0,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildExpensesIcon() {
    return Container(
      width: 80,
      height: 80,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primary, // Navy Blue primary
        borderRadius: BorderRadius.circular(16),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Wallet base
          Positioned(
            bottom: 16,
            child: Container(
              width: 52,
              height: 38,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(6),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.15),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  )
                ],
              ),
              child: Stack(
                children: [
                  // Wallet clip/flap
                  Positioned(
                    right: 0,
                    top: 10,
                    child: Container(
                      width: 16,
                      height: 14,
                      decoration: const BoxDecoration(
                        color: Color(0xFFFFD23F), // Golden flap
                        borderRadius: BorderRadius.only(
                          topLeft: Radius.circular(4),
                          bottomLeft: Radius.circular(4),
                        ),
                      ),
                      alignment: Alignment.centerLeft,
                      child: Padding(
                        padding: const EdgeInsets.only(left: 3.0),
                        child: Container(
                          width: 4,
                          height: 4,
                          decoration: const BoxDecoration(
                            color: Colors.black,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          // Coin sliding out of wallet
          Positioned(
            top: 12,
            left: 20,
            child: Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                color: const Color(0xFFFFD23F), // Gold coin
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 1.5),
              ),
              alignment: Alignment.center,
              child: const Text(
                'CFA',
                style: TextStyle(
                  color: Colors.black,
                  fontSize: 7,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          // Downward arrow (Expenses / outgoing)
          const Positioned(
            right: 14,
            top: 12,
            child: Icon(
              Icons.trending_down,
              color: Colors.white,
              size: 20,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGiftsIcon() {
    return Container(
      width: 80,
      height: 80,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primary, // Navy Blue primary
        borderRadius: BorderRadius.circular(16),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Background floating stars/sparkles
          const Positioned(
            top: 22,
            left: 10,
            child: Icon(Icons.star_rounded, color: Color(0xFFFFD23F), size: 10),
          ),
          const Positioned(
            bottom: 24,
            right: 8,
            child: Icon(Icons.star_rounded, color: Color(0xFFFFD23F), size: 12),
          ),
          const Positioned(
            top: 14,
            right: 16,
            child: Icon(Icons.star_rounded, color: Color(0xFFFFD23F), size: 8),
          ),
          // Main White Gift Box
          Positioned(
            bottom: 14,
            child: Container(
              width: 46,
              height: 38,
              decoration: BoxDecoration(
                color: Colors.white, // Gift box white
                borderRadius: BorderRadius.circular(4),
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // Horizontal ribbon
                  Container(
                    width: 46,
                    height: 6,
                    color: const Color(0xFFFFD23F),
                  ),
                  // Vertical ribbon
                  Container(
                    width: 6,
                    height: 38,
                    color: const Color(0xFFFFD23F),
                  ),
                ],
              ),
            ),
          ),
          // Gift Box Lid
          Positioned(
            bottom: 46,
            child: Container(
              width: 50,
              height: 8,
              decoration: BoxDecoration(
                color: const Color(0xFFECEFF1), // Off-white lid
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          // Gold Bow on top of lid
          Positioned(
            bottom: 50,
            child: SizedBox(
              width: 32,
              height: 18,
              child: Stack(
                alignment: Alignment.bottomCenter,
                children: [
                  // Left loop
                  Positioned(
                    left: 2,
                    child: Transform.rotate(
                      angle: -0.4,
                      child: Container(
                        width: 14,
                        height: 14,
                        decoration: BoxDecoration(
                          border: Border.all(color: const Color(0xFFFFD23F), width: 3),
                          borderRadius: BorderRadius.circular(7),
                        ),
                      ),
                    ),
                  ),
                  // Right loop
                  Positioned(
                    right: 2,
                    child: Transform.rotate(
                      angle: 0.4,
                      child: Container(
                        width: 14,
                        height: 14,
                        decoration: BoxDecoration(
                          border: Border.all(color: const Color(0xFFFFD23F), width: 3),
                          borderRadius: BorderRadius.circular(7),
                        ),
                      ),
                    ),
                  ),
                  // Ribbon Center knot
                  Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      color: Color(0xFFFFD23F),
                      shape: BoxShape.circle,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
