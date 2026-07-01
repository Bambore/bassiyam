import 'package:flutter/material.dart';
import 'package:bassyam/l10n/app_localizations.dart';

class PartnerShop {
  final String name;
  final String category;
  final String image;
  final String phone;
  final String address;
  final String hours;

  const PartnerShop({
    required this.name,
    required this.category,
    required this.image,
    required this.phone,
    required this.address,
    required this.hours,
  });

  static const List<PartnerShop> defaultShops = [
    PartnerShop(
      name: 'Supermarché Marina',
      category: 'Alimentation',
      image: 'assets/images/welcome_bg.png',
      phone: '+226 25 30 00 00',
      address: 'Ouagadougou, Avenue Kwamé N\'Krumah',
      hours: '08:00 - 22:00',
    ),
    PartnerShop(
      name: 'Lafayette Électronique',
      category: 'Électronique',
      image: 'assets/images/nft_art.png',
      phone: '+226 25 31 11 11',
      address: 'Ouagadougou, Zogona, Rue de la Chance',
      hours: '08:30 - 18:30',
    ),
    PartnerShop(
      name: 'Pharmacie du Centre',
      category: 'Santé',
      image: 'assets/images/nft_illustrations.png',
      phone: '+226 25 32 22 22',
      address: 'Ouagadougou, Centre-ville, face au grand marché',
      hours: '24h/24, 7j/7',
    ),
    PartnerShop(
      name: 'Alimentation La Surface',
      category: 'Alimentation',
      image: 'assets/images/nft_bubbles.png',
      phone: '+226 25 33 33 33',
      address: 'Ouagadougou, Ouaga 2000',
      hours: '07:30 - 21:30',
    ),
    PartnerShop(
      name: 'Boulangerie Wend Konta',
      category: 'Alimentation',
      image: 'assets/images/welcome_bg.png',
      phone: '+226 25 34 44 44',
      address: 'Ouagadougou, Pissy',
      hours: '05:00 - 23:00',
    ),
  ];
}

class ShopPage extends StatefulWidget {
  const ShopPage({super.key});

  @override
  State<ShopPage> createState() => _ShopPageState();
}

class _ShopPageState extends State<ShopPage> {
  String _selectedCategory = 'All';

  final List<PartnerShop> _shops = PartnerShop.defaultShops;

  final List<Map<String, String>> _categories = const [
    {'name': 'All', 'image': 'assets/images/nft_bubbles.png'},
    {'name': 'Alimentation', 'image': 'assets/images/welcome_bg.png'},
    {'name': 'Électronique', 'image': 'assets/images/nft_art.png'},
    {'name': 'Santé', 'image': 'assets/images/nft_illustrations.png'},
  ];

  void _showShopDetails(PartnerShop shop, AppLocalizations localizations) {
    final theme = Theme.of(context);
    final onSurface = theme.colorScheme.onSurface;
    final primaryColor = theme.colorScheme.primary;

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: theme.cardColor,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text(
            shop.name,
            style: TextStyle(
              color: onSurface,
              fontWeight: FontWeight.bold,
              fontSize: 20,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                shop.category,
                style: TextStyle(
                  color: primaryColor,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 16),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.phone, size: 18, color: primaryColor),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      localizations.shopPhone(shop.phone),
                      style: TextStyle(color: onSurface.withValues(alpha: 0.8)),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.location_on, size: 18, color: primaryColor),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      localizations.shopAddress(shop.address),
                      style: TextStyle(color: onSurface.withValues(alpha: 0.8)),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.access_time, size: 18, color: primaryColor),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      localizations.shopHours(shop.hours),
                      style: TextStyle(color: onSurface.withValues(alpha: 0.8)),
                    ),
                  ),
                ],
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                'Fermer',
                style: TextStyle(
                  color: onSurface.withValues(alpha: 0.5),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            ElevatedButton.icon(
              onPressed: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Appel de ${shop.name} en cours...')),
                );
              },
              icon: const Icon(Icons.phone, color: Colors.white, size: 16),
              label: const Text('Appeler'),
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryColor,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                minimumSize: const Size(100, 36),
              ),
            ),
          ],
        );
      },
    );
  }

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

  Widget _buildShopCard(PartnerShop shop, AppLocalizations localizations) {
    final theme = Theme.of(context);
    final primaryColor = theme.colorScheme.primary;

    return GestureDetector(
      onTap: () => _showShopDetails(shop, localizations),
      child: Container(
        height: 170,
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
                  shop.image,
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
                        shop.name,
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
                              shop.category,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: Colors.white.withOpacity(0.7),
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

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final onSurface = theme.colorScheme.onSurface;

    final filteredShops = _selectedCategory == 'All'
        ? _shops
        : _shops.where((s) => s.category == _selectedCategory).toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: 100.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Text(
              localizations.shopTitle,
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
              'Boutiques à la une',
              style: TextStyle(
                color: onSurface,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Shops 2-column Grid using Row & Column builders to avoid ListView unbounded constraints
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1.05, // 170 height / 180 width approx
              ),
              itemCount: filteredShops.length,
              itemBuilder: (context, index) {
                return _buildShopCard(filteredShops[index], localizations);
              },
            ),
          ),
        ],
      ),
    );
  }
}
