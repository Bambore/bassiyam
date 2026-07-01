import 'package:flutter/material.dart';
import 'package:bassyam/l10n/app_localizations.dart';
import 'package:bassyam/features/shop/presentation/pages/shop_page.dart';
import 'product_detail_page.dart';

class MarketProduct {
  final String name;
  final String category;
  final String image;
  final String priceText;
  final PartnerShop shop;
  final String description;

  const MarketProduct({
    required this.name,
    required this.category,
    required this.image,
    required this.priceText,
    required this.shop,
    required this.description,
  });

  static final List<MarketProduct> defaultProducts = [
    MarketProduct(
      name: 'Téléviseur Smart LED 55"',
      category: 'Électroménager',
      image: 'assets/images/welcome_bg.png',
      priceText: '350 000 CFA',
      shop: PartnerShop.defaultShops[1],
      description: 'Un téléviseur Smart LED de 55 pouces avec résolution 4K Ultra HD, connectivité Wi-Fi et accès aux applications de streaming favorites.',
    ),
    MarketProduct(
      name: 'Réfrigérateur Double Porte',
      category: 'Électroménager',
      image: 'assets/images/nft_bubbles.png',
      priceText: '280 000 CFA',
      shop: PartnerShop.defaultShops[1],
      description: 'Réfrigérateur double porte spacieux avec technologie No Frost, idéal pour conserver vos aliments frais et boissons au frais.',
    ),
    MarketProduct(
      name: 'iPhone 15 Pro 256GB',
      category: 'Téléphones',
      image: 'assets/images/nft_art.png',
      priceText: '850 000 CFA',
      shop: PartnerShop.defaultShops[1],
      description: 'Le dernier né d\'Apple avec un écran Super Retina XDR, puce A17 Pro ultra-puissante et triple caméra de qualité professionnelle.',
    ),
    MarketProduct(
      name: 'Moto Kaizer 125cc',
      category: 'Motos',
      image: 'assets/images/nft_illustrations.png',
      priceText: '650 000 CFA',
      shop: PartnerShop.defaultShops[0],
      description: 'Moto Kaizer fiable et économique de 125cc, parfaite pour vos déplacements quotidiens en ville.',
    ),
    MarketProduct(
      name: 'Canapé Canne de Salon',
      category: 'Mobilier',
      image: 'assets/images/nft_bubbles.png',
      priceText: '180 000 CFA',
      shop: PartnerShop.defaultShops[0],
      description: 'Canapé confortable de 3 places au design moderne en canne naturelle, apportant chaleur et authenticité à votre salon.',
    ),
  ];
}

class MarketplacePage extends StatefulWidget {
  final bool isGuest;

  const MarketplacePage({super.key, this.isGuest = false});

  @override
  State<MarketplacePage> createState() => _MarketplacePageState();
}

class _MarketplacePageState extends State<MarketplacePage> {
  String _selectedCategory = 'All';

  final List<MarketProduct> _products = MarketProduct.defaultProducts;

  final List<Map<String, String>> _categories = const [
    {'name': 'All', 'image': 'assets/images/nft_bubbles.png'},
    {'name': 'Électroménager', 'image': 'assets/images/welcome_bg.png'},
    {'name': 'Téléphones', 'image': 'assets/images/nft_art.png'},
    {'name': 'Motos', 'image': 'assets/images/nft_illustrations.png'},
    {'name': 'Mobilier', 'image': 'assets/images/nft_bubbles.png'},
  ];

  Widget _buildCategoriesList() {
    return SizedBox(
      height: 140,
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 16.0),
        scrollDirection: Axis.horizontal,
        itemCount: _categories.length,
        itemBuilder: (context, index) {
          final cat = _categories[index];
          final isSelected = cat['name'] == _selectedCategory;
          return GestureDetector(
            onTap: () {
              setState(() {
                _selectedCategory = cat['name']!;
              });
            },
            child: Container(
              width: 180,
              margin: const EdgeInsets.symmetric(horizontal: 6.0),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                border: isSelected
                    ? Border.all(color: Theme.of(context).colorScheme.primary, width: 3)
                    : null,
                image: DecorationImage(
                  image: AssetImage(cat['image']!),
                  fit: BoxFit.cover,
                ),
              ),
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(13), // match border radius inside border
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

  Widget _buildProductCard(MarketProduct product, AppLocalizations localizations) {
    final theme = Theme.of(context);
    final primaryColor = theme.colorScheme.primary;

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ProductDetailPage(
              product: product,
              isGuest: widget.isGuest,
            ),
          ),
        );
      },
      child: Container(
        height: 180,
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
                  product.image,
                  fit: BoxFit.cover,
                ),
              ),
              // Bottom Info Overlay with translucent card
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
                        product.name,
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
                              product.priceText,
                              style: const TextStyle(
                                color: Color(0xFFFFD23F), // Golden price tag
                                fontWeight: FontWeight.bold,
                                fontSize: 11,
                              ),
                            ),
                          ),
                          const SizedBox(width: 4),
                          ElevatedButton(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => ProductDetailPage(
                                    product: product,
                                    isGuest: widget.isGuest,
                                  ),
                                ),
                              );
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: primaryColor,
                              minimumSize: const Size(60, 26),
                              padding: const EdgeInsets.symmetric(horizontal: 10),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13)),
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

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final onSurface = theme.colorScheme.onSurface;

    final filteredProducts = _selectedCategory == 'All'
        ? _products
        : _products.where((p) => p.category == _selectedCategory).toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: 100.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Text(
              localizations.marketplaceTitle,
              style: TextStyle(
                color: onSurface,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          // Categories cards horizontal scroll
          _buildCategoriesList(),
          const SizedBox(height: 24),

          // Grid section header
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0),
            child: Text(
              'Produits à la une',
              style: TextStyle(
                color: onSurface,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Products 2-column Grid using GridView.builder
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 0.98, // height 180 / width 180 approx
              ),
              itemCount: filteredProducts.length,
              itemBuilder: (context, index) {
                return _buildProductCard(filteredProducts[index], localizations);
              },
            ),
          ),
        ],
      ),
    );
  }
}
