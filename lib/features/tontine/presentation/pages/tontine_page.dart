import 'package:flutter/material.dart';

import 'package:dondoni/core/models/tontine.dart';
import 'package:dondoni/core/network/api_client.dart';
import 'package:dondoni/core/repositories/tontine_repository.dart';
import 'package:dondoni/core/widgets/vue_async.dart';

import 'tontine_detail_page.dart';

/// Écran « Tontines » : trois onglets alignés sur les statuts du backend.
class TontinePage extends StatefulWidget {
  final bool isGuest;
  const TontinePage({super.key, this.isGuest = false});

  @override
  State<TontinePage> createState() => _TontinePageState();
}

class _TontinePageState extends State<TontinePage> {
  final TontineRepository _repository = TontineRepository();

  /// Un chargement par onglet, indexé par statut.
  final Map<String, Future<PageResponse<Tontine>>> _parStatut = {};

  static const List<String> _statuts = ['EN_ATTENTE', 'EN_COURS', 'FERMEE'];

  @override
  void initState() {
    super.initState();
    for (final statut in _statuts) {
      _parStatut[statut] = _repository.parStatut(statut);
    }
  }

  void _recharger(String statut) {
    setState(() => _parStatut[statut] = _repository.parStatut(statut));
  }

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
            'Tontines',
            style: TextStyle(color: onSurface, fontWeight: FontWeight.bold, fontSize: 20),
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
          children: _statuts.map((statut) => _liste(statut, isFrench)).toList(),
        ),
      ),
    );
  }

  Widget _liste(String statut, bool isFrench) {
    return RefreshIndicator(
      onRefresh: () async {
        _recharger(statut);
        await _parStatut[statut];
      },
      child: VueAsync<PageResponse<Tontine>>(
        future: _parStatut[statut],
        onRetry: () => _recharger(statut),
        estVide: (page) => page.estVide,
        messageVide: isFrench ? 'Aucune tontine trouvée' : 'No tontine found',
        builder: (context, page) => ListView.builder(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16.0),
          itemCount: page.contenu.length,
          itemBuilder: (context, index) => _carte(page.contenu[index], statut, isFrench),
        ),
      ),
    );
  }

  Widget _carte(Tontine tontine, String statut, bool isFrench) {
    final theme = Theme.of(context);
    final onSurface = theme.colorScheme.onSurface;
    final primaryColor = theme.colorScheme.primary;

    return Card(
      color: theme.cardColor,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      margin: const EdgeInsets.only(bottom: 16.0),
      elevation: 0,
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Row(
          children: [
            SizedBox(
              width: 80,
              height: 80,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: ImageReseau(url: tontine.imageUrl),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    tontine.titre,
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
                    tontine.montantFormate,
                    style: const TextStyle(
                      color: Color(0xFFEF2B2D),
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    isFrench
                        ? '${tontine.nombreParticipants}/${tontine.nombreParticipantsCible} personnes'
                        : '${tontine.nombreParticipants}/${tontine.nombreParticipantsCible} members',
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
            ElevatedButton(
              onPressed: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => TontineDetailPage(
                      tontineId: tontine.id,
                      isGuest: widget.isGuest,
                    ),
                  ),
                );
                // Une adhésion peut faire basculer la tontine « en cours ».
                if (mounted) {
                  for (final s in _statuts) {
                    _recharger(s);
                  }
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryColor,
                foregroundColor: Colors.white,
                minimumSize: const Size(60, 32),
                padding: const EdgeInsets.symmetric(horizontal: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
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
  }
}
