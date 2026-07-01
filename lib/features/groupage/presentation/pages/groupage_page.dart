import 'package:flutter/material.dart';
import 'groupage_detail_page.dart';
import 'package:bassyam/features/auth/presentation/pages/sign_in_page.dart';
import 'package:bassyam/l10n/app_localizations.dart';

class GroupageItem {
  final String id;
  final String title;
  final String image;
  final List<String> images;
  final String amount;
  final String country;
  final List<String> participants;
  final int targetParticipants;

  GroupageItem({
    required this.id,
    required this.title,
    required this.image,
    required this.images,
    required this.amount,
    required this.country,
    required this.participants,
    required this.targetParticipants,
  });
}

class SurveyProduct {
  final String name;
  final String image;

  SurveyProduct({required this.name, required this.image});
}

class GroupagePage extends StatefulWidget {
  final bool isGuest;
  const GroupagePage({super.key, this.isGuest = false});

  @override
  State<GroupagePage> createState() => _GroupagePageState();
}

class _GroupagePageState extends State<GroupagePage> {
  final List<GroupageItem> _groupages = [
    GroupageItem(
      id: 'g1',
      title: 'iPhone 15 Pro Max 256GB',
      image: 'assets/images/nft_art.png',
      images: [
        'assets/images/nft_art.png',
        'assets/images/nft_bubbles.png',
        'assets/images/nft_illustrations.png'
      ],
      amount: '750 000 CFA',
      country: 'Chine 🇨🇳',
      participants: ['Kaboré P.', 'Sawadogo A.', 'Ouédraogo F.', 'Diallo I.', 'Konaté Y.'],
      targetParticipants: 10,
    ),
    GroupageItem(
      id: 'g2',
      title: 'Moto Kaizer 125cc City',
      image: 'assets/images/nft_illustrations.png',
      images: [
        'assets/images/nft_illustrations.png',
        'assets/images/nft_bubbles.png'
      ],
      amount: '580 000 CFA',
      country: 'Dubaï 🇦🇪',
      participants: ['Traoré S.', 'Barry O.', 'Ouattara D.'],
      targetParticipants: 8,
    ),
    GroupageItem(
      id: 'g3',
      title: 'Téléviseur Smart LED 65" 4K',
      image: 'assets/images/welcome_bg.png',
      images: [
        'assets/images/welcome_bg.png',
        'assets/images/nft_art.png'
      ],
      amount: '420 000 CFA',
      country: 'Dubaï 🇦🇪',
      participants: ['Sankara I.', 'Zongo M.', 'Kofi E.', 'Kombary G.'],
      targetParticipants: 5,
    ),
  ];

  // Survey Options
  final List<SurveyProduct> _surveyProducts = [
    SurveyProduct(name: 'Climatiseur Split 1.5 CV', image: 'assets/images/nft_art.png'),
    SurveyProduct(name: 'Ordinateur HP Core i5', image: 'assets/images/nft_bubbles.png'),
    SurveyProduct(name: 'Moto Kaizer 125cc City', image: 'assets/images/nft_illustrations.png'),
    SurveyProduct(name: 'Projecteur LED Cinéma', image: 'assets/images/welcome_bg.png'),
  ];

  final List<String> _surveyDestinations = [
    'Chine 🇨🇳',
    'Dubaï 🇦🇪',
    'Turquie 🇹🇷',
  ];

  int? _selectedProductIndex;
  int? _selectedDestinationIndex;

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
                  Navigator.pop(context);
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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final onSurface = theme.colorScheme.onSurface;
    final primaryColor = theme.colorScheme.primary;
    final isFrench = Localizations.localeOf(context).languageCode == 'fr';

    final isFormComplete = _selectedProductIndex != null && _selectedDestinationIndex != null;

    return DefaultTabController(
      length: 2,
      child: Column(
        children: [
          SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.only(top: 16.0, left: 16.0, right: 16.0),
              child: Row(
                children: [
                  Text(
                    isFrench ? 'Groupages' : 'Group Buying',
                    style: TextStyle(
                      color: onSurface,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          // Tab bar selection
          TabBar(
            indicatorColor: primaryColor,
            labelColor: primaryColor,
            unselectedLabelColor: onSurface.withValues(alpha: 0.4),
            indicatorSize: TabBarIndicatorSize.label,
            tabs: [
              Tab(text: isFrench ? 'Groupages disponibles' : 'Available Groups'),
              Tab(text: isFrench ? 'Sondage' : 'Surveys'),
            ],
          ),
          Expanded(
            child: TabBarView(
              children: [
                // Tab 1: Groupages disponibles
                ListView.builder(
                  padding: const EdgeInsets.only(left: 16.0, right: 16.0, top: 16.0, bottom: 100.0),
                  itemCount: _groupages.length,
                  itemBuilder: (context, index) {
                    final item = _groupages[index];
                    final progress = item.participants.length / item.targetParticipants;
                    return Card(
                      color: theme.cardColor,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      margin: const EdgeInsets.only(bottom: 16.0),
                      elevation: 0,
                      child: InkWell(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => GroupageDetailPage(
                                groupage: item,
                                isGuest: widget.isGuest,
                                onJoined: (id) {
                                  setState(() {
                                    item.participants.add('Vous (Moi)');
                                  });
                                },
                              ),
                            ),
                          );
                        },
                        borderRadius: BorderRadius.circular(16),
                        child: Padding(
                          padding: const EdgeInsets.all(12.0),
                          child: Row(
                            children: [
                              // Product Image
                              Container(
                                width: 90,
                                height: 90,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(12),
                                  image: DecorationImage(
                                    image: AssetImage(item.image),
                                    fit: BoxFit.cover,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 14),
                              // Details
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    // Country badge
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: primaryColor.withValues(alpha: 0.1),
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Text(
                                        item.country,
                                        style: TextStyle(
                                          color: primaryColor,
                                          fontSize: 10,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      item.title,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        color: onSurface,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 14,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      item.amount,
                                      style: const TextStyle(
                                        color: Color(0xFFEF2B2D), // Burkina Faso Red
                                        fontWeight: FontWeight.bold,
                                        fontSize: 13,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    // Progress row
                                    Row(
                                      children: [
                                        Expanded(
                                          child: ClipRRect(
                                            borderRadius: BorderRadius.circular(4),
                                            child: LinearProgressIndicator(
                                              value: progress,
                                              backgroundColor: onSurface.withValues(alpha: 0.1),
                                              valueColor: AlwaysStoppedAnimation<Color>(primaryColor),
                                              minHeight: 6,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Text(
                                          '${item.participants.length}/${item.targetParticipants}',
                                          style: TextStyle(
                                            color: onSurface.withValues(alpha: 0.6),
                                            fontSize: 11,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
                // Tab 2: Sondages (Interactive Product + Destination voting form)
                SingleChildScrollView(
                  padding: const EdgeInsets.only(left: 16.0, right: 16.0, top: 16.0, bottom: 100.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Subtitle
                      Text(
                        isFrench
                            ? 'Sondage : Quel groupage lancer ?'
                            : 'Survey: Which group buy to launch?',
                        style: TextStyle(
                          color: onSurface,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        isFrench
                            ? 'Sélectionnez un produit et sa destination pour soumettre votre proposition.'
                            : 'Select a product and destination to submit your proposal.',
                        style: TextStyle(
                          color: onSurface.withValues(alpha: 0.6),
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 20),
                      // 1. Choose Product
                      Text(
                        isFrench ? '1. Choisissez le produit' : '1. Choose product',
                        style: TextStyle(
                          color: onSurface,
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 12),
                      // Grid of products (Image at the top, name at the bottom)
                      GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                          childAspectRatio: 0.95,
                        ),
                        itemCount: _surveyProducts.length,
                        itemBuilder: (context, idx) {
                          final prod = _surveyProducts[idx];
                          final isSelected = _selectedProductIndex == idx;

                          return GestureDetector(
                            onTap: () {
                              setState(() {
                                _selectedProductIndex = idx;
                              });
                            },
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              decoration: BoxDecoration(
                                color: theme.cardColor,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: isSelected ? primaryColor : Colors.transparent,
                                  width: 2.5,
                                ),
                                boxShadow: isSelected
                                    ? [
                                        BoxShadow(
                                          color: primaryColor.withValues(alpha: 0.15),
                                          blurRadius: 8,
                                          spreadRadius: 2,
                                        )
                                      ]
                                    : null,
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(13),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.stretch,
                                  children: [
                                    // Product Image (Appartient au produit)
                                    Expanded(
                                      child: Image.asset(
                                        prod.image,
                                        fit: BoxFit.cover,
                                      ),
                                    ),
                                    // Product Name at the bottom
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                                      color: isSelected
                                          ? primaryColor.withValues(alpha: 0.05)
                                          : Colors.transparent,
                                      child: Text(
                                        prod.name,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          color: isSelected ? primaryColor : onSurface,
                                          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                                          fontSize: 11,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 24),
                      // 2. Choose Destination
                      Text(
                        isFrench ? '2. Choisissez la destination' : '2. Choose destination',
                        style: TextStyle(
                          color: onSurface,
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 12,
                        runSpacing: 12,
                        children: List.generate(_surveyDestinations.length, (idx) {
                          final dest = _surveyDestinations[idx];
                          final isSelected = _selectedDestinationIndex == idx;

                          return GestureDetector(
                            onTap: () {
                              setState(() {
                                _selectedDestinationIndex = idx;
                              });
                            },
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? primaryColor.withValues(alpha: 0.1)
                                    : theme.cardColor,
                                border: Border.all(
                                  color: isSelected ? primaryColor : onSurface.withValues(alpha: 0.1),
                                  width: 1.5,
                                ),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    dest,
                                    style: TextStyle(
                                      color: isSelected ? primaryColor : onSurface,
                                      fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                                      fontSize: 13,
                                    ),
                                  ),
                                  if (isSelected) ...[
                                    const SizedBox(width: 6),
                                    Icon(
                                      Icons.check_circle,
                                      color: primaryColor,
                                      size: 16,
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          );
                        }),
                      ),
                      const SizedBox(height: 36),
                      // Submit Button (Linked and enabled when both selected)
                      ElevatedButton(
                        onPressed: !isFormComplete
                            ? null
                            : () {
                                if (!_checkGuestAction(context)) {
                                  final prodName = _surveyProducts[_selectedProductIndex!].name;
                                  final destName = _surveyDestinations[_selectedDestinationIndex!];

                                  showDialog(
                                    context: context,
                                    builder: (context) {
                                      return AlertDialog(
                                        backgroundColor: theme.cardColor,
                                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                                        title: Text(
                                          isFrench ? 'Merci !' : 'Thank you!',
                                          style: TextStyle(
                                            color: onSurface,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        content: Text(
                                          isFrench
                                              ? 'Votre proposition pour le groupage de "$prodName" vers "$destName" a été enregistrée avec succès.'
                                              : 'Your proposal for grouping "$prodName" to "$destName" has been submitted successfully.',
                                          style: TextStyle(
                                            color: onSurface.withValues(alpha: 0.8),
                                          ),
                                        ),
                                        actions: [
                                          TextButton(
                                            onPressed: () {
                                              Navigator.pop(context);
                                              setState(() {
                                                _selectedProductIndex = null;
                                                _selectedDestinationIndex = null;
                                              });
                                            },
                                            child: Text(
                                              'OK',
                                              style: TextStyle(
                                                color: primaryColor,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ),
                                        ],
                                      );
                                    },
                                  );
                                }
                              },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: primaryColor,
                          foregroundColor: Colors.white,
                          disabledBackgroundColor: theme.cardColor.withValues(alpha: 0.5),
                          disabledForegroundColor: onSurface.withValues(alpha: 0.3),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                          minimumSize: const Size(double.infinity, 50),
                          elevation: isFormComplete ? 2 : 0,
                        ),
                        child: Text(
                          isFrench ? 'Envoyer ma proposition' : 'Submit Proposal',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
