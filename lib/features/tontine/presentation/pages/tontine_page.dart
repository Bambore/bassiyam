import 'package:flutter/material.dart';
import 'tontine_detail_page.dart';

class TontineItem {
  final String id;
  final String title;
  final String image;
  final String priceText;
  final int targetParticipants;
  final List<String> participants;
  final String status; // 'pending', 'active', 'closed'

  TontineItem({
    required this.id,
    required this.title,
    required this.image,
    required this.priceText,
    required this.targetParticipants,
    required this.participants,
    required this.status,
  });
}

class TontinePage extends StatefulWidget {
  final bool isGuest;
  const TontinePage({super.key, this.isGuest = false});

  @override
  State<TontinePage> createState() => _TontinePageState();
}

class _TontinePageState extends State<TontinePage> {
  final List<TontineItem> _tontines = [
    TontineItem(
      id: 't1',
      title: 'iPhone 15 Pro 128GB',
      image: 'assets/images/nft_art.png',
      priceText: '85 000 CFA / mois',
      targetParticipants: 10,
      participants: ['Aminata D.', 'Mamadou K.', 'Sékou B.', 'Mariam T.', 'Koffi A.', 'Zina S.'],
      status: 'pending',
    ),
    TontineItem(
      id: 't2',
      title: 'Moto Kaizer 125cc City',
      image: 'assets/images/nft_illustrations.png',
      priceText: '65 000 CFA / mois',
      targetParticipants: 12,
      participants: ['Drissa O.', 'Salif S.', 'Fatoumata T.', 'Aboubacar K.'],
      status: 'pending',
    ),
    TontineItem(
      id: 't3',
      title: 'Réfrigérateur Double Porte',
      image: 'assets/images/nft_bubbles.png',
      priceText: '28 000 CFA / mois',
      targetParticipants: 10,
      participants: ['Jean K.', 'Alassane S.', 'Fatou D.', 'Saliou Z.', 'Yacouba B.', 'Kaboré P.', 'Sawadogo A.', 'Ouédraogo F.', 'Diallo I.', 'Konaté Y.'],
      status: 'active',
    ),
    TontineItem(
      id: 't4',
      title: 'Téléviseur Smart LED 55"',
      image: 'assets/images/welcome_bg.png',
      priceText: '35 000 CFA / mois',
      targetParticipants: 10,
      participants: ['Participant 1', 'Participant 2', 'Participant 3', 'Participant 4', 'Participant 5', 'Participant 6', 'Participant 7', 'Participant 8', 'Participant 9', 'Participant 10'],
      status: 'closed',
    ),
  ];





  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final onSurface = theme.colorScheme.onSurface;
    final primaryColor = theme.colorScheme.primary;
    final isFrench = Localizations.localeOf(context).languageCode == 'fr';

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        backgroundColor: theme.scaffoldBackgroundColor,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: IconButton(
            icon: Icon(Icons.arrow_back_ios_new_rounded, color: onSurface),
            onPressed: () => Navigator.pop(context),
          ),
          title: Text(
            isFrench ? 'Tontines' : 'Tontines',
            style: TextStyle(
              color: onSurface,
              fontWeight: FontWeight.bold,
              fontSize: 20,
            ),
          ),
          bottom: TabBar(
            indicatorColor: primaryColor,
            labelColor: primaryColor,
            unselectedLabelColor: onSurface.withValues(alpha: 0.45),
            indicatorSize: TabBarIndicatorSize.tab,
            tabs: [
              Tab(text: isFrench ? 'En attente' : 'Pending'),
              Tab(text: isFrench ? 'En cours' : 'Ongoing'),
              Tab(text: isFrench ? 'Fermé' : 'Closed'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _buildTontineList('pending', isFrench),
            _buildTontineList('active', isFrench),
            _buildTontineList('closed', isFrench),
          ],
        ),
      ),
    );
  }

  Widget _buildTontineList(String status, bool isFrench) {
    final theme = Theme.of(context);
    final onSurface = theme.colorScheme.onSurface;
    final primaryColor = theme.colorScheme.primary;

    final list = _tontines.where((t) => t.status == status).toList();

    if (list.isEmpty) {
      return Center(
        child: Text(
          isFrench ? 'Aucune tontine trouvée' : 'No tontine found',
          style: TextStyle(color: onSurface.withValues(alpha: 0.5)),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16.0),
      itemCount: list.length,
      itemBuilder: (context, index) {
        final item = list[index];
        final isPending = item.status == 'pending';

        return Card(
          color: theme.cardColor,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          margin: const EdgeInsets.only(bottom: 16.0),
          elevation: 0,
          child: Padding(
            padding: const EdgeInsets.all(12.0),
            child: Row(
              children: [
                // Product image
                Container(
                  width: 80,
                  height: 80,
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
                        item.priceText,
                        style: const TextStyle(
                          color: Color(0xFFEF2B2D), // Burkina Faso Red
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '${item.participants.length}/${item.targetParticipants} personnes',
                        style: TextStyle(
                          color: onSurface.withValues(alpha: 0.6),
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                // "Voir" action for pending status
                if (isPending)
                  ElevatedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => TontineDetailPage(
                            tontine: item,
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
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryColor,
                      foregroundColor: Colors.white,
                      minimumSize: const Size(60, 32),
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                    child: Text(
                      isFrench ? 'Voir' : 'View',
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}
