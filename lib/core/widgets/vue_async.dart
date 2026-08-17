import 'package:flutter/material.dart';

import '../network/api_exception.dart';

/// Rendu standard d'un chargement distant : attente, erreur, liste vide, données.
///
/// Évite de réécrire dans chaque écran la même gestion d'états et garantit un
/// message d'erreur exploitable plutôt qu'un écran figé.
class VueAsync<T> extends StatelessWidget {
  const VueAsync({
    super.key,
    required this.future,
    required this.builder,
    this.onRetry,
    this.messageVide,
    this.estVide,
  });

  /// Chargement en cours d'observation.
  final Future<T>? future;

  /// Construit l'affichage une fois les données disponibles.
  final Widget Function(BuildContext context, T donnees) builder;

  /// Relance le chargement depuis l'écran d'erreur.
  final VoidCallback? onRetry;

  /// Message affiché lorsque [estVide] renvoie `true`.
  final String? messageVide;

  /// Détermine si le résultat doit être présenté comme vide.
  final bool Function(T donnees)? estVide;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<T>(
      future: future,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: Padding(
            padding: EdgeInsets.all(32),
            child: CircularProgressIndicator(strokeWidth: 2.5),
          ));
        }

        if (snapshot.hasError) {
          return _Erreur(erreur: snapshot.error, onRetry: onRetry);
        }

        final donnees = snapshot.data;
        if (donnees == null) {
          return _Erreur(erreur: null, onRetry: onRetry);
        }

        if (estVide?.call(donnees) ?? false) {
          return _Vide(message: messageVide);
        }

        return builder(context, donnees);
      },
    );
  }
}

class _Erreur extends StatelessWidget {
  const _Erreur({required this.erreur, this.onRetry});

  final Object? erreur;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isFrench = Localizations.localeOf(context).languageCode == 'fr';
    final message = erreur is ApiException
        ? (erreur as ApiException).message
        : (isFrench ? 'Le chargement a échoué.' : 'Loading failed.');

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.cloud_off_rounded, size: 44, color: theme.colorScheme.onSurface.withValues(alpha: 0.35)),
            const SizedBox(height: 12),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(color: theme.colorScheme.onSurface.withValues(alpha: 0.7)),
            ),
            if (onRetry != null) ...[
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh_rounded, size: 18),
                label: Text(isFrench ? 'Réessayer' : 'Retry'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Vide extends StatelessWidget {
  const _Vide({this.message});

  final String? message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isFrench = Localizations.localeOf(context).languageCode == 'fr';

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.inbox_rounded, size: 44, color: theme.colorScheme.onSurface.withValues(alpha: 0.25)),
            const SizedBox(height: 12),
            Text(
              message ?? (isFrench ? 'Aucun élément pour le moment.' : 'Nothing here yet.'),
              textAlign: TextAlign.center,
              style: TextStyle(color: theme.colorScheme.onSurface.withValues(alpha: 0.6)),
            ),
          ],
        ),
      ),
    );
  }
}

/// Image distante avec repli local, les visuels venant désormais du backend.
class ImageReseau extends StatelessWidget {
  const ImageReseau({
    super.key,
    required this.url,
    this.fit = BoxFit.cover,
    this.repli = 'assets/images/nft_bubbles.png',
  });

  final String? url;
  final BoxFit fit;
  final String repli;

  @override
  Widget build(BuildContext context) {
    if (url == null || url!.isEmpty) {
      return Image.asset(repli, fit: fit);
    }
    return Image.network(
      url!,
      fit: fit,
      errorBuilder: (_, __, ___) => Image.asset(repli, fit: fit),
      loadingBuilder: (context, child, progress) {
        if (progress == null) return child;
        return Container(
          color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.05),
        );
      },
    );
  }

  /// Fournit l'image sous forme de [ImageProvider] pour les `DecorationImage`.
  static ImageProvider provider(String? url, {String repli = 'assets/images/nft_bubbles.png'}) {
    if (url == null || url.isEmpty) return AssetImage(repli);
    return NetworkImage(url);
  }
}
