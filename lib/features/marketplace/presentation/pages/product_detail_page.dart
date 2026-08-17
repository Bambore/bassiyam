import 'package:flutter/material.dart';
import 'package:dondoni/l10n/app_localizations.dart';
import 'package:dondoni/features/auth/presentation/pages/sign_in_page.dart';

import 'package:dondoni/core/models/article.dart';
import 'package:dondoni/core/models/commande.dart';
import 'package:dondoni/core/network/api_exception.dart';
import 'package:dondoni/core/repositories/commande_repository.dart';
import 'package:dondoni/core/utils/formatters.dart';
import 'package:dondoni/core/widgets/vue_async.dart';

/// Fiche produit : galerie, boutique vendeuse et modalités de règlement.
class ProductDetailPage extends StatefulWidget {
  final Article article;
  final bool isGuest;

  const ProductDetailPage({
    super.key,
    required this.article,
    required this.isGuest,
  });

  @override
  State<ProductDetailPage> createState() => _ProductDetailPageState();
}

class _ProductDetailPageState extends State<ProductDetailPage> {
  final CommandeRepository _commandes = CommandeRepository();

  int _imageActive = 0;
  bool _commandeEnCours = false;

  Article get _article => widget.article;

  // ── Garde du mode invité ──────────────────────────────────────────────────

  bool _bloqueSiInvite(BuildContext context) {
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

  // ── Commande ──────────────────────────────────────────────────────────────

  Future<void> _commanderComptant() async {
    if (_bloqueSiInvite(context)) return;
    await _passerCommande(() => _commandes.commanderComptant(articleId: _article.id));
  }

  Future<void> _commanderEchelonne() async {
    if (_bloqueSiInvite(context)) return;

    final isFrench = Localizations.localeOf(context).languageCode == 'fr';
    final nombre = await _choisirNombreEcheances(isFrench);
    if (nombre == null) return;

    await _passerCommande(
      () => _commandes.commanderEchelonne(articleId: _article.id, nombreEcheances: nombre),
    );
  }

  /// Propose les découpages d'échéancier les plus courants.
  Future<int?> _choisirNombreEcheances(bool isFrench) {
    final theme = Theme.of(context);

    return showDialog<int>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: theme.cardColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        title: Text(
          isFrench ? 'Payer petit à petit' : 'Pay step by step',
          style: TextStyle(color: theme.colorScheme.onSurface, fontWeight: FontWeight.bold),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [2, 3, 6, 12].map((mois) {
            final mensualite = _article.prix / mois;
            return ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(
                isFrench ? '$mois mensualités' : '$mois instalments',
                style: TextStyle(color: theme.colorScheme.onSurface),
              ),
              subtitle: Text(
                Formatters.fcfaParMois(mensualite.round()),
                style: TextStyle(color: theme.colorScheme.primary, fontWeight: FontWeight.bold),
              ),
              trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 14),
              onTap: () => Navigator.pop(context, mois),
            );
          }).toList(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(AppLocalizations.of(context)!.cancel),
          ),
        ],
      ),
    );
  }

  Future<void> _passerCommande(Future<Commande> Function() action) async {
    setState(() => _commandeEnCours = true);
    final isFrench = Localizations.localeOf(context).languageCode == 'fr';

    try {
      final commande = await action();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Theme.of(context).colorScheme.primary,
          content: Text(
            isFrench
                ? 'Commande ${commande.reference} enregistrée — ${commande.montantFormate}.'
                : 'Order ${commande.reference} placed — ${commande.montantFormate}.',
          ),
        ),
      );
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(backgroundColor: Colors.red.shade700, content: Text(e.message)),
      );
    } finally {
      if (mounted) setState(() => _commandeEnCours = false);
    }
  }

  // ── Boutique ──────────────────────────────────────────────────────────────

  void _afficherBoutique(AppLocalizations localizations) {
    final theme = Theme.of(context);
    final onSurface = theme.colorScheme.onSurface;
    final primaryColor = theme.colorScheme.primary;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: theme.cardColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        title: Text(
          _article.boutiqueNom ?? '—',
          style: TextStyle(color: onSurface, fontWeight: FontWeight.bold, fontSize: 20),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (_article.categorieNom != null)
              Text(
                _article.categorieNom!,
                style: TextStyle(color: primaryColor, fontWeight: FontWeight.bold, fontSize: 14),
              ),
            const SizedBox(height: 16),
            Row(
              children: [
                Icon(Icons.phone, size: 18, color: primaryColor),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    localizations.shopPhone(_article.boutiqueTelephone ?? '—'),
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
            child: Text(localizations.cancel),
          ),
        ],
      ),
    );
  }

  // ── Rendu ─────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final onSurface = theme.colorScheme.onSurface;
    final primaryColor = theme.colorScheme.primary;
    final isFrench = Localizations.localeOf(context).languageCode == 'fr';

    final galerie = _article.galerie;
    final indexSur = galerie.isEmpty ? 0 : _imageActive.clamp(0, galerie.length - 1);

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
          _article.nom,
          style: TextStyle(color: onSurface, fontWeight: FontWeight.bold, fontSize: 18),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    height: 250,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      image: DecorationImage(
                        image: ImageReseau.provider(galerie.isEmpty ? null : galerie[indexSur]),
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  if (galerie.length > 1)
                    SizedBox(
                      height: 60,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: galerie.length,
                        itemBuilder: (context, index) {
                          final estSelectionnee = index == indexSur;
                          return GestureDetector(
                            onTap: () => setState(() => _imageActive = index),
                            child: Container(
                              width: 60,
                              margin: const EdgeInsets.only(right: 12),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(8),
                                border: estSelectionnee
                                    ? Border.all(color: primaryColor, width: 2)
                                    : Border.all(color: onSurface.withValues(alpha: 0.1)),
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
                      Text(
                        _article.categorieNom ?? '',
                        style: TextStyle(
                          color: theme.colorScheme.secondary,
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFD23F),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          _article.prixFormate,
                          style: const TextStyle(
                            color: Colors.black,
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),

                  // Disponibilité : le stock conditionne la commande.
                  Text(
                    _article.disponible && _article.stock > 0
                        ? (isFrench ? 'En stock (${_article.stock})' : 'In stock (${_article.stock})')
                        : (isFrench ? 'Rupture de stock' : 'Out of stock'),
                    style: TextStyle(
                      color: _article.disponible && _article.stock > 0
                          ? Colors.green.shade600
                          : Colors.red.shade600,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 16),

                  if (_article.boutiqueNom != null)
                    Card(
                      color: theme.cardColor,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      child: InkWell(
                        onTap: () => _afficherBoutique(localizations),
                        borderRadius: BorderRadius.circular(8),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: primaryColor.withValues(alpha: 0.1),
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(Icons.storefront, color: primaryColor, size: 20),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      isFrench ? 'Offert par' : 'Sold by',
                                      style: TextStyle(
                                        color: onSurface.withValues(alpha: 0.5),
                                        fontSize: 11,
                                      ),
                                    ),
                                    Text(
                                      _article.boutiqueNom!,
                                      style: TextStyle(
                                        color: onSurface,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 14,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Icon(
                                Icons.arrow_forward_ios_rounded,
                                color: onSurface.withValues(alpha: 0.3),
                                size: 14,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  const SizedBox(height: 20),

                  Text(
                    'Description',
                    style: TextStyle(color: onSurface, fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _article.description ?? (isFrench ? 'Aucune description.' : 'No description.'),
                    style: TextStyle(
                      color: onSurface.withValues(alpha: 0.7),
                      fontSize: 14,
                      height: 1.5,
                    ),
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
                  color: Colors.black.withValues(alpha: 0.1),
                  blurRadius: 10,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: SafeArea(
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      // L'échelonnement n'est proposé que si l'article l'autorise.
                      onPressed: _commandeEnCours || !_article.paiementEchelonneAutorise
                          ? null
                          : _commanderEchelonne,
                      style: OutlinedButton.styleFrom(
                        side: BorderSide(color: primaryColor, width: 2),
                        foregroundColor: primaryColor,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        minimumSize: const Size(0, 50),
                      ),
                      child: Text(
                        localizations.payInstallment,
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _commandeEnCours ? null : _commanderComptant,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primaryColor,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        minimumSize: const Size(0, 50),
                      ),
                      child: _commandeEnCours
                          ? const SizedBox(
                              height: 18,
                              width: 18,
                              child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                            )
                          : Text(
                              localizations.payFull,
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                            ),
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
