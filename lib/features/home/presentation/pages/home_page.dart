import 'package:flutter/material.dart';
import 'package:bassyam/l10n/app_localizations.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;

    return Scaffold(
      body: Stack(
        children: [
          // Main scrollable content
          SafeArea(
            bottom: false,
            child: SingleChildScrollView(
              padding: const EdgeInsets.only(bottom: 120.0), // Padding to avoid overlap with bottom nav bar
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 16),
                  _buildHeader(context, localizations),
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
              ),
            ),
          ),
          // Custom Floating Bottom Navigation Bar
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
              color: Colors.white24,
              border: Border.all(color: Colors.white30, width: 1.5),
            ),
            child: const Icon(Icons.person, color: Colors.white),
          ),
          const SizedBox(width: 12),
          // Greetings
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  localizations.homeWelcome,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                Text(
                  localizations.homeTimeGreeting,
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.55),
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
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            'See all',
            style: TextStyle(
              color: Colors.white.withOpacity(0.55),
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
          return Container(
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
    return Container(
      height: 240,
      decoration: BoxDecoration(
        color: const Color(0xFF161719),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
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
              child: Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.black.withOpacity(0.4),
                ),
                child: const Icon(
                  Icons.favorite_border,
                  color: Colors.white,
                  size: 16,
                ),
              ),
            ),
          ],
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
              _buildNavItem(Icons.home_filled, localizations.navHome, isActive: true),
              _buildNavItem(Icons.shopping_basket_outlined, localizations.navShop),
              _buildNavItem(Icons.shopping_bag_outlined, localizations.navMarketplace),
              _buildNavItem(Icons.person_outline, localizations.navProfile),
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
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Search opened!')),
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
  Widget _buildNavItem(IconData icon, String label, {bool isActive = false}) {
    if (isActive) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: const Color(0xFFFFEBEE), // Light red/pink
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: const Color(0xFFC62828), size: 20),
            const SizedBox(width: 6),
            Text(
              label,
              style: const TextStyle(
                color: Color(0xFFC62828),
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
          ],
        ),
      );
    }

    return InkWell(
      onTap: () {},
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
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
}
