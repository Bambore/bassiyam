import 'package:flutter/material.dart';
import 'package:dondoni/l10n/app_localizations.dart';
import 'package:dondoni/features/auth/presentation/pages/sign_in_page.dart';

import 'package:dondoni/core/models/groupage.dart';
import 'package:dondoni/core/models/pays.dart';
import 'package:dondoni/core/models/sondage.dart';
import 'package:dondoni/core/network/api_client.dart';
import 'package:dondoni/core/network/api_exception.dart';
import 'package:dondoni/core/repositories/catalogue_repository.dart';
import 'package:dondoni/core/repositories/groupage_repository.dart';
import 'package:dondoni/core/widgets/vue_async.dart';

import 'groupage_detail_page.dart';

/// Écran « Groupages » : achats groupés disponibles et sondage de proposition.
class GroupagePage extends StatefulWidget {
  final bool isGuest;
  const GroupagePage({super.key, this.isGuest = false});

  @override
  State<GroupagePage> createState() => _GroupagePageState();
}

class _GroupagePageState extends State<GroupagePage> {
  final GroupageRepository _groupages = GroupageRepository();
  final CatalogueRepository _catalogue = CatalogueRepository();

  late Future<PageResponse<Groupage>> _liste;
  late Future<_DonneesSondage> _sondage;

  int? _optionSelectionnee;
  int? _destinationSelectionnee;
  bool _envoiEnCours = false;

  @override
  void initState() {
    super.initState();
    _liste = _groupages.disponibles();
    _sondage = _chargerSondage();
  }

  /// Charge en parallèle le sondage ouvert et les destinations proposées.
  Future<_DonneesSondage> _chargerSondage() async {
    final resultats = await Future.wait([
      _groupages.sondagesOuverts(taille: 1),
      _catalogue.destinations(),
    ]);

    final page = resultats[0] as PageResponse<Sondage>;
    final destinations = resultats[1] as List<Pays>;
    final sondage = page.estVide ? null : page.contenu.first;

    return _DonneesSondage(sondage: sondage, destinations: destinations);
  }

  void _rechargerListe() {
    setState(() => _liste = _groupages.disponibles());
  }

  bool _bloqueSiInvite() {
    if (!widget.isGuest) return false;

    final localizations = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: theme.cardColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        title: Text(
          localizations.loginRequiredTitle,
          style: TextStyle(color: theme.colorScheme.onSurface, fontWeight: FontWeight.bold),
        ),
        content: Text(
          localizations.loginRequiredMessage,
          style: TextStyle(color: theme.colorScheme.onSurface.withValues(alpha: 0.7)),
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
              Navigator.push(context, MaterialPageRoute(builder: (context) => const SignInPage()));
            },
            child: Text(
              localizations.signIn,
              style: TextStyle(color: theme.colorScheme.primary, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
    return true;
  }

  // ── Sondage ───────────────────────────────────────────────────────────────

  Future<void> _envoyerProposition(Sondage sondage) async {
    if (_bloqueSiInvite()) return;
    if (_optionSelectionnee == null || _destinationSelectionnee == null) return;

    setState(() => _envoiEnCours = true);
    final isFrench = Localizations.localeOf(context).languageCode == 'fr';

    try {
      final vote = await _groupages.voter(
        sondageId: sondage.id,
        optionId: _optionSelectionnee!,
        paysId: _destinationSelectionnee!,
      );
      if (!mounted) return;

      setState(() {
        _optionSelectionnee = null;
        _destinationSelectionnee = null;
      });

      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          backgroundColor: Theme.of(context).cardColor,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          title: Text(
            isFrench ? 'Merci !' : 'Thank you!',
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurface,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: Text(
            isFrench
                ? 'Votre proposition pour le groupage de "${vote.optionLibelle}" vers "${vote.paysNom}" a été enregistrée.'
                : 'Your proposal for grouping "${vote.optionLibelle}" to "${vote.paysNom}" has been submitted.',
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.8),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                'OK',
                style: TextStyle(
                  color: Theme.of(context).colorScheme.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      );
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(backgroundColor: Colors.red.shade700, content: Text(e.message)),
      );
    } finally {
      if (mounted) setState(() => _envoiEnCours = false);
    }
  }

  // ── Rendu ─────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final onSurface = theme.colorScheme.onSurface;
    final primaryColor = theme.colorScheme.primary;
    final isFrench = Localizations.localeOf(context).languageCode == 'fr';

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
                    style: TextStyle(color: onSurface, fontSize: 22, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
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
                _ongletDisponibles(isFrench),
                _ongletSondage(isFrench),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _ongletDisponibles(bool isFrench) {
    return RefreshIndicator(
      onRefresh: () async {
        _rechargerListe();
        await _liste;
      },
      child: VueAsync<PageResponse<Groupage>>(
        future: _liste,
        onRetry: _rechargerListe,
        estVide: (page) => page.estVide,
        messageVide: isFrench
            ? 'Aucun groupage ouvert pour le moment.'
            : 'No open group buy right now.',
        builder: (context, page) => ListView.builder(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.only(left: 16.0, right: 16.0, top: 16.0, bottom: 100.0),
          itemCount: page.contenu.length,
          itemBuilder: (context, index) => _carteGroupage(page.contenu[index]),
        ),
      ),
    );
  }

  Widget _carteGroupage(Groupage groupage) {
    final theme = Theme.of(context);
    final onSurface = theme.colorScheme.onSurface;
    final primaryColor = theme.colorScheme.primary;

    return Card(
      color: theme.cardColor,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      margin: const EdgeInsets.only(bottom: 16.0),
      elevation: 0,
      child: InkWell(
        onTap: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => GroupageDetailPage(
                groupageId: groupage.id,
                isGuest: widget.isGuest,
              ),
            ),
          );
          // La participation modifie le remplissage : on recharge au retour.
          _rechargerListe();
        },
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Row(
            children: [
              SizedBox(
                width: 90,
                height: 90,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: ImageReseau(url: groupage.imagePrincipale),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: primaryColor.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        groupage.destination,
                        style: TextStyle(
                          color: primaryColor,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      groupage.titre,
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
                      groupage.montantFormate,
                      style: const TextStyle(
                        color: Color(0xFFEF2B2D),
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: LinearProgressIndicator(
                              value: groupage.progression,
                              backgroundColor: onSurface.withValues(alpha: 0.1),
                              valueColor: AlwaysStoppedAnimation<Color>(primaryColor),
                              minHeight: 6,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '${groupage.nombreParticipants}/${groupage.nombreParticipantsCible}',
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
  }

  Widget _ongletSondage(bool isFrench) {
    final theme = Theme.of(context);
    final onSurface = theme.colorScheme.onSurface;
    final primaryColor = theme.colorScheme.primary;

    return VueAsync<_DonneesSondage>(
      future: _sondage,
      onRetry: () => setState(() => _sondage = _chargerSondage()),
      estVide: (donnees) => donnees.sondage == null,
      messageVide: isFrench
          ? 'Aucun sondage en cours. Revenez bientôt !'
          : 'No survey running. Check back soon!',
      builder: (context, donnees) {
        final sondage = donnees.sondage!;
        final formulaireComplet =
            _optionSelectionnee != null && _destinationSelectionnee != null;

        return SingleChildScrollView(
          padding: const EdgeInsets.only(left: 16.0, right: 16.0, top: 16.0, bottom: 100.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                sondage.titre,
                style: TextStyle(color: onSurface, fontWeight: FontWeight.bold, fontSize: 16),
              ),
              const SizedBox(height: 4),
              Text(
                sondage.description ??
                    (isFrench
                        ? 'Sélectionnez un produit et sa destination pour soumettre votre proposition.'
                        : 'Select a product and destination to submit your proposal.'),
                style: TextStyle(color: onSurface.withValues(alpha: 0.6), fontSize: 12),
              ),
              const SizedBox(height: 20),

              Text(
                isFrench ? '1. Choisissez le produit' : '1. Choose product',
                style: TextStyle(color: onSurface, fontWeight: FontWeight.bold, fontSize: 14),
              ),
              const SizedBox(height: 12),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 0.95,
                ),
                itemCount: sondage.options.length,
                itemBuilder: (context, index) =>
                    _vignetteOption(sondage.options[index], primaryColor, onSurface),
              ),
              const SizedBox(height: 24),

              Text(
                isFrench ? '2. Choisissez la destination' : '2. Choose destination',
                style: TextStyle(color: onSurface, fontWeight: FontWeight.bold, fontSize: 14),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: donnees.destinations
                    .map((pays) => _pastilleDestination(pays, primaryColor, onSurface))
                    .toList(),
              ),
              const SizedBox(height: 36),

              ElevatedButton(
                onPressed: !formulaireComplet || _envoiEnCours
                    ? null
                    : () => _envoyerProposition(sondage),
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryColor,
                  foregroundColor: Colors.white,
                  disabledBackgroundColor: theme.cardColor.withValues(alpha: 0.5),
                  disabledForegroundColor: onSurface.withValues(alpha: 0.3),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  minimumSize: const Size(double.infinity, 50),
                  elevation: formulaireComplet ? 2 : 0,
                ),
                child: _envoiEnCours
                    ? const SizedBox(
                        height: 18,
                        width: 18,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                      )
                    : Text(
                        isFrench ? 'Envoyer ma proposition' : 'Submit Proposal',
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                      ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _vignetteOption(OptionSondage option, Color primaryColor, Color onSurface) {
    final estSelectionnee = _optionSelectionnee == option.id;

    return GestureDetector(
      onTap: () => setState(() => _optionSelectionnee = option.id),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: estSelectionnee ? primaryColor : Colors.transparent,
            width: 2.5,
          ),
          boxShadow: estSelectionnee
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
          borderRadius: BorderRadius.circular(6),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: ImageReseau(url: option.imageUrl)),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                color: estSelectionnee ? primaryColor.withValues(alpha: 0.05) : Colors.transparent,
                child: Text(
                  option.libelle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: estSelectionnee ? primaryColor : onSurface,
                    fontWeight: estSelectionnee ? FontWeight.bold : FontWeight.normal,
                    fontSize: 11,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _pastilleDestination(Pays pays, Color primaryColor, Color onSurface) {
    final estSelectionnee = _destinationSelectionnee == pays.id;

    return GestureDetector(
      onTap: () => setState(() => _destinationSelectionnee = pays.id),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: estSelectionnee ? primaryColor.withValues(alpha: 0.1) : Theme.of(context).cardColor,
          border: Border.all(
            color: estSelectionnee ? primaryColor : onSurface.withValues(alpha: 0.1),
            width: 1.5,
          ),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              pays.libelle,
              style: TextStyle(
                color: estSelectionnee ? primaryColor : onSurface,
                fontWeight: estSelectionnee ? FontWeight.bold : FontWeight.normal,
                fontSize: 13,
              ),
            ),
            if (estSelectionnee) ...[
              const SizedBox(width: 6),
              Icon(Icons.check_circle, color: primaryColor, size: 16),
            ],
          ],
        ),
      ),
    );
  }
}

/// Données nécessaires à l'onglet Sondage, chargées en une seule fois.
class _DonneesSondage {
  final Sondage? sondage;
  final List<Pays> destinations;

  const _DonneesSondage({required this.sondage, required this.destinations});
}
