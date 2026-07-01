import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:bassyam/l10n/app_localizations.dart';
import 'package:bassyam/features/auth/presentation/pages/sign_in_page.dart';
import 'package:bassyam/features/groupage/presentation/pages/groupage_page.dart';
import 'package:bassyam/features/tontine/presentation/pages/tontine_page.dart';
import 'package:bassyam/features/marketplace/presentation/pages/marketplace_page.dart';
import 'package:bassyam/features/marketplace/presentation/pages/product_search_page.dart';
import 'package:bassyam/features/profile/presentation/pages/profile_page.dart';

class HomePage extends StatefulWidget {
  final bool isGuest;
  const HomePage({super.key, this.isGuest = false});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _currentIndex = 0;
  String _profileName = "Asgar WRTeam";

  @override
  void initState() {
    super.initState();
    _loadProfileName();
  }

  Future<void> _loadProfileName() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _profileName = prefs.getString('profile_name') ?? "Asgar WRTeam";
    });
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
        _buildNftGrid(
          image1: 'assets/images/nft_bubbles.png',
          title1: 'Soft Moize',
          author1: 'Cody ...',
          price1: '2.65',
          image2: 'assets/images/nft_art.png',
          title2: 'Alience girls',
          author2: 'Tom Fisher',
          price2: '3.65',
        ),
        const SizedBox(height: 24),
        _buildSectionHeader(localizations.topAuctions),
        const SizedBox(height: 16),
        _buildNftGrid(
          image1: 'assets/images/nft_illustrations.png',
          title1: 'Wavy Mind',
          author1: 'Esther ...',
          price1: '4.20',
          image2: 'assets/images/nft_bubbles.png',
          title2: 'Spherical Cosmos',
          author2: 'Alice V.',
          price2: '5.10',
        ),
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
          Container(
            padding: const EdgeInsets.all(8),
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
            ),
            child: const Icon(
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

  // Horizontal scrollable categories
  Widget _buildCategoriesList() {
    final categoriesList = [
      {'name': 'Art', 'image': 'assets/images/nft_art.png'},
      {'name': 'Illustrations', 'image': 'assets/images/nft_illustrations.png'},
      {'name': '3D Bubbles', 'image': 'assets/images/nft_bubbles.png'},
    ];

    return SizedBox(
      height: 140,
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 16.0),
        scrollDirection: Axis.horizontal,
        itemCount: categoriesList.length,
        itemBuilder: (context, index) {
          final cat = categoriesList[index];
          return GestureDetector(
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Category: ${cat['name']}')),
              );
            },
            child: Container(
              width: 180,
              margin: const EdgeInsets.symmetric(horizontal: 6.0),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                image: DecorationImage(
                  image: AssetImage(cat['image']!),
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
                      Colors.black.withOpacity(0.1),
                      Colors.black.withOpacity(0.7),
                    ],
                  ),
                ),
                alignment: Alignment.bottomCenter,
                padding: const EdgeInsets.all(12.0),
                child: Text(
                  cat['name']!,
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
    );
  }

  // NFT Items Grid columns
  Widget _buildNftGrid({
    required String image1,
    required String title1,
    required String author1,
    required String price1,
    required String image2,
    required String title2,
    required String author2,
    required String price2,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Row(
        children: [
          Expanded(
            child: _buildNftCard(
              image: image1,
              title: title1,
              author: author1,
              price: price1,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _buildNftCard(
              image: image2,
              title: title2,
              author: author2,
              price: price2,
            ),
          ),
        ],
      ),
    );
  }

  // Single card detail block
  Widget _buildNftCard({
    required String image,
    required String title,
    required String author,
    required String price,
  }) {
    return GestureDetector(
      onTap: () {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Tapped: $title')),
        );
      },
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
              // Backdrop Image
              Positioned.fill(
                child: Image.asset(
                  image,
                  fit: BoxFit.cover,
                ),
              ),
              // Bottom Info Overlay with translucent card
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
                        Colors.black.withOpacity(0.2),
                        Colors.black.withOpacity(0.85),
                      ],
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        title,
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
                          // Mini Profile photo
                          Container(
                            width: 16,
                            height: 16,
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.white30,
                            ),
                            child: const Icon(Icons.person, size: 10, color: Colors.white),
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              author,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: Colors.white.withOpacity(0.7),
                                fontSize: 11,
                              ),
                            ),
                          ),
                          // Price tag
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFD23F),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.diamond_outlined, size: 10, color: Colors.black),
                                const SizedBox(width: 2),
                                Text(
                                  price,
                                  style: const TextStyle(
                                    color: Colors.black,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 10,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              // Like/Favorite button top right
              Positioned(
                top: 8,
                right: 8,
                child: GestureDetector(
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Added to Favorites!')),
                    );
                  },
                  child: Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.black.withValues(alpha: 0.4),
                    ),
                    child: const Icon(
                      Icons.favorite_border,
                      color: Colors.white,
                      size: 16,
                    ),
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
            color: const Color(0xFFE8F5E9), // Light green
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: const Color(0xFF0F5132), size: 20),
              const SizedBox(width: 6),
              Text(
                label,
                style: const TextStyle(
                  color: Color(0xFF0F5132),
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
        color: const Color(0xFF0F5132), // Dark green color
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
        color: const Color(0xFF0F5132), // Dark green color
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
        color: const Color(0xFF0F5132), // Dark green background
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
