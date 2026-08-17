import 'package:flutter/material.dart';
import 'package:dondoni/l10n/app_localizations.dart';
import 'package:dondoni/features/auth/presentation/pages/sign_in_page.dart';

import 'package:dondoni/core/models/tontine.dart';
import 'package:dondoni/core/network/api_exception.dart';
import 'package:dondoni/core/repositories/tontine_repository.dart';
import 'package:dondoni/core/utils/formatters.dart';
import 'package:dondoni/core/widgets/vue_async.dart';

/// Détail d'une tontine : conditions, participants, adhésion et échéancier.
class TontineDetailPage extends StatefulWidget {
  final int tontineId;
  final bool isGuest;

  const TontineDetailPage({
    super.key,
    required this.tontineId,
    required this.isGuest,
  });

  @override
  State<TontineDetailPage> createState() => _TontineDetailPageState();
}

class _TontineDetailPageState extends State<TontineDetailPage> {
  final TontineRepository _repository = TontineRepository();

  late Future<Tontine> _tontine;
  bool _adhesionEnCours = false;
  bool _dejaInscrit = false;

  /// Chargé après adhésion : l'échéancier n'existe qu'une fois le cycle lancé.
  List<Cotisation>? _cotisations;

  @override
  void initState() {
    super.initState();
    _tontine = _repository.parId(widget.tontineId);
    _chargerCotisations();
  }

  /// L'appel échoue tant que l'utilisateur ne participe pas : c'est attendu.
  Future<void> _chargerCotisations() async {
    if (widget.isGuest) return;
    try {
      final cotisations = await _repository.mesCotisations(widget.tontineId);
      if (mounted) setState(() => _cotisations = cotisations);
    } on ApiException {
      if (mounted) setState(() => _cotisations = null);
    }
  }

  void _recharger() {
    setState(() => _tontine = _repository.parId(widget.tontineId));
    _chargerCotisations();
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
      final participant = await _repository.participer(widget.tontineId);
      if (!mounted) return;

      setState(() {
        _dejaInscrit = true;
        _tontine = _repository.parId(widget.tontineId);
      });
      await _chargerCotisations();
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Theme.of(context).colorScheme.primary,
          content: Text(
            isFrench
                ? 'Vous participez à cette tontine — rang de tirage n°${participant.rangTirage ?? '—'}.'
                : 'You joined this tontine — draw position #${participant.rangTirage ?? '—'}.',
          ),
        ),
      );
    } on ApiException catch (e) {
      if (!mounted) return;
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
          isFrench ? 'Détails de la Tontine' : 'Tontine Details',
          style: TextStyle(color: onSurface, fontWeight: FontWeight.bold, fontSize: 18),
        ),
      ),
      body: VueAsync<Tontine>(
        future: _tontine,
        onRetry: _recharger,
        builder: (context, tontine) => _contenu(tontine, isFrench),
      ),
    );
  }

  Widget _contenu(Tontine tontine, bool isFrench) {
    final theme = Theme.of(context);
    final onSurface = theme.colorScheme.onSurface;
    final primaryColor = theme.colorScheme.primary;
    final peutParticiper = tontine.accepteAdhesion && !_dejaInscrit;

    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  height: 200,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: ImageReseau(url: tontine.imageUrl),
                  ),
                ),
                const SizedBox(height: 20),

                Text(
                  tontine.titre,
                  style: TextStyle(color: onSurface, fontWeight: FontWeight.bold, fontSize: 20),
                ),
                const SizedBox(height: 8),
                Text(
                  tontine.montantFormate,
                  style: const TextStyle(
                    color: Color(0xFFEF2B2D),
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
                if (tontine.dureeMois != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    isFrench
                        ? 'Cycle de ${tontine.dureeMois} mois'
                        : '${tontine.dureeMois}-month cycle',
                    style: TextStyle(color: onSurface.withValues(alpha: 0.6), fontSize: 13),
                  ),
                ],

                if (tontine.description != null) ...[
                  const SizedBox(height: 12),
                  Text(
                    tontine.description!,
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
                          ? 'Participants (${tontine.nombreParticipants}/${tontine.nombreParticipantsCible})'
                          : 'Participants (${tontine.nombreParticipants}/${tontine.nombreParticipantsCible})',
                      style: TextStyle(
                        color: onSurface,
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                    Text(
                      tontine.placesRestantes > 0
                          ? (isFrench
                              ? '${tontine.placesRestantes} places libres'
                              : '${tontine.placesRestantes} free spots')
                          : (isFrench ? 'Complet' : 'Full'),
                      style: TextStyle(
                        color: tontine.placesRestantes > 0 ? primaryColor : Colors.grey,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: tontine.participants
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
                                  p.rangTirage == null
                                      ? p.libelle
                                      : '${p.libelle} · n°${p.rangTirage}',
                                  style: TextStyle(color: onSurface, fontSize: 13),
                                ),
                              ],
                            ),
                          ))
                      .toList(),
                ),

                if (_cotisations != null && _cotisations!.isNotEmpty) ...[
                  const Divider(height: 32),
                  Text(
                    isFrench ? 'Mes cotisations' : 'My contributions',
                    style: TextStyle(
                      color: onSurface,
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 12),
                  ..._cotisations!.map((c) => _ligneCotisation(c, isFrench)),
                ],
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
                          ? (isFrench ? 'Déjà inscrit(e)' : 'Already Joined')
                          : (tontine.estComplete
                              ? (isFrench ? 'Tontine Complète' : 'Tontine Full')
                              : tontine.statut != 'EN_ATTENTE'
                                  ? (isFrench ? 'Cycle démarré' : 'Cycle started')
                                  : (isFrench ? 'Participer à la Tontine' : 'Join Tontine')),
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                    ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _ligneCotisation(Cotisation cotisation, bool isFrench) {
    final onSurface = Theme.of(context).colorScheme.onSurface;

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Icon(
            cotisation.estPayee ? Icons.check_circle : Icons.schedule_rounded,
            size: 16,
            color: cotisation.estPayee ? Colors.green.shade600 : onSurface.withValues(alpha: 0.4),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              isFrench
                  ? 'Échéance ${cotisation.numeroEcheance} · ${Formatters.date(cotisation.dateEcheance)}'
                  : 'Instalment ${cotisation.numeroEcheance} · ${Formatters.date(cotisation.dateEcheance)}',
              style: TextStyle(color: onSurface.withValues(alpha: 0.75), fontSize: 13),
            ),
          ),
          Text(
            Formatters.fcfa(cotisation.montant),
            style: TextStyle(
              color: onSurface,
              fontSize: 13,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
