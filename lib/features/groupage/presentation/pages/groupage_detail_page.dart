import 'package:flutter/material.dart';
import 'package:dondoni/l10n/app_localizations.dart';
import 'package:dondoni/features/auth/presentation/pages/sign_in_page.dart';

import 'package:dondoni/core/models/groupage.dart';
import 'package:dondoni/core/network/api_exception.dart';
import 'package:dondoni/core/repositories/groupage_repository.dart';
import 'package:dondoni/core/widgets/vue_async.dart';

/// Détail d'un groupage : galerie, participants et adhésion.
class GroupageDetailPage extends StatefulWidget {
  final int groupageId;
  final bool isGuest;

  const GroupageDetailPage({
    super.key,
    required this.groupageId,
    required this.isGuest,
  });

  @override
  State<GroupageDetailPage> createState() => _GroupageDetailPageState();
}

class _GroupageDetailPageState extends State<GroupageDetailPage> {
  final GroupageRepository _repository = GroupageRepository();

  late Future<Groupage> _groupage;
  int _imageActive = 0;
  bool _adhesionEnCours = false;

  /// Renseigné après une adhésion réussie : le bouton bascule immédiatement.
  bool _dejaInscrit = false;

  @override
  void initState() {
    super.initState();
    _groupage = _repository.parId(widget.groupageId);
  }

  void _recharger() {
    setState(() => _groupage = _repository.parId(widget.groupageId));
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

  Future<void> _participer() async {
    if (_bloqueSiInvite()) return;

    setState(() => _adhesionEnCours = true);
    final isFrench = Localizations.localeOf(context).languageCode == 'fr';

    try {
      await _repository.participer(widget.groupageId);
      if (!mounted) return;

      setState(() {
        _dejaInscrit = true;
        _groupage = _repository.parId(widget.groupageId);
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Theme.of(context).colorScheme.primary,
          content: Text(
            isFrench
                ? 'Succès ! Vous participez maintenant à ce groupage.'
                : 'Success! You joined this group purchase.',
          ),
        ),
      );
    } on ApiException catch (e) {
      if (!mounted) return;
      // Le backend distingue « déjà inscrit » d'une vraie erreur.
      if (e.code == 'MET_003') {
        setState(() => _dejaInscrit = true);
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(backgroundColor: Colors.red.shade700, content: Text(e.message)),
      );
    } finally {
      if (mounted) setState(() => _adhesionEnCours = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final onSurface = theme.colorScheme.onSurface;
    final isFrench = Localizations.localeOf(context).languageCode == 'fr';

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new_rounded, color: onSurface),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          isFrench ? 'Détails du Groupage' : 'Group Buying Details',
          style: TextStyle(color: onSurface, fontWeight: FontWeight.bold, fontSize: 18),
        ),
      ),
      body: VueAsync<Groupage>(
        future: _groupage,
        onRetry: _recharger,
        builder: (context, groupage) => _contenu(groupage, isFrench),
      ),
    );
  }

  Widget _contenu(Groupage groupage, bool isFrench) {
    final theme = Theme.of(context);
    final onSurface = theme.colorScheme.onSurface;
    final primaryColor = theme.colorScheme.primary;

    final galerie = groupage.galerie;
    final indexSur = galerie.isEmpty ? 0 : _imageActive.clamp(0, galerie.length - 1);
    final peutParticiper = groupage.accepteAdhesion && !_dejaInscrit;

    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  height: 220,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    image: DecorationImage(
                      image: ImageReseau.provider(galerie.isEmpty ? null : galerie[indexSur]),
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                if (galerie.length > 1)
                  SizedBox(
                    height: 50,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: galerie.length,
                      itemBuilder: (context, index) {
                        final estSelectionnee = index == indexSur;
                        return GestureDetector(
                          onTap: () => setState(() => _imageActive = index),
                          child: Container(
                            width: 50,
                            margin: const EdgeInsets.only(right: 10),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(10),
                              border: estSelectionnee
                                  ? Border.all(color: primaryColor, width: 2)
                                  : Border.all(color: onSurface.withValues(alpha: 0.15)),
                              image: DecorationImage(
                                image: ImageReseau.provider(galerie[index]),
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                const SizedBox(height: 24),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        groupage.titre,
                        style: TextStyle(
                          color: onSurface,
                          fontWeight: FontWeight.bold,
                          fontSize: 20,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: primaryColor.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        groupage.destination,
                        style: TextStyle(
                          color: primaryColor,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  groupage.montantFormate,
                  style: const TextStyle(
                    color: Color(0xFFEF2B2D),
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),

                if (groupage.description != null) ...[
                  const SizedBox(height: 12),
                  Text(
                    groupage.description!,
                    style: TextStyle(
                      color: onSurface.withValues(alpha: 0.7),
                      fontSize: 14,
                      height: 1.5,
                    ),
                  ),
                ],

                const Divider(height: 32),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      isFrench
                          ? 'Participants (${groupage.nombreParticipants}/${groupage.nombreParticipantsCible})'
                          : 'Participants (${groupage.nombreParticipants}/${groupage.nombreParticipantsCible})',
                      style: TextStyle(
                        color: onSurface,
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                    Text(
                      groupage.placesRestantes > 0
                          ? (isFrench
                              ? '${groupage.placesRestantes} places libres'
                              : '${groupage.placesRestantes} free spots')
                          : (isFrench ? 'Complet' : 'Full'),
                      style: TextStyle(
                        color: groupage.placesRestantes > 0 ? primaryColor : Colors.grey,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                if (groupage.participants.isEmpty)
                  Text(
                    isFrench
                        ? 'Soyez le premier à rejoindre ce groupage.'
                        : 'Be the first to join this group buy.',
                    style: TextStyle(color: onSurface.withValues(alpha: 0.5), fontSize: 13),
                  )
                else
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: groupage.participants
                        .map((p) => Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                              decoration: BoxDecoration(
                                color: onSurface.withValues(alpha: 0.05),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.person_outline_rounded,
                                    size: 14,
                                    color: onSurface.withValues(alpha: 0.6),
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    p.libelle,
                                    style: TextStyle(color: onSurface, fontSize: 13),
                                  ),
                                ],
                              ),
                            ))
                        .toList(),
                  ),
              ],
            ),
          ),
        ),

        Container(
          padding: const EdgeInsets.all(16.0),
          decoration: BoxDecoration(
            color: theme.cardColor,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 10,
                offset: const Offset(0, -2),
              ),
            ],
          ),
          child: SafeArea(
            child: ElevatedButton(
              onPressed: peutParticiper && !_adhesionEnCours ? _participer : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryColor,
                foregroundColor: Colors.white,
                disabledBackgroundColor: Colors.grey[400],
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                minimumSize: const Size(double.infinity, 50),
              ),
              child: _adhesionEnCours
                  ? const SizedBox(
                      height: 18,
                      width: 18,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                    )
                  : Text(
                      _dejaInscrit
                          ? (isFrench ? 'Déjà inscrit' : 'Already Joined')
                          : (groupage.estComplet
                              ? (isFrench ? 'Groupage Complet' : 'Group Full')
                              : (isFrench ? 'Participer au Groupage' : 'Join Group Buy')),
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                    ),
            ),
          ),
        ),
      ],
    );
  }
}
