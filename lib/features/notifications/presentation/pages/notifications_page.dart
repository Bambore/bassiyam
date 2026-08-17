import 'package:flutter/material.dart';
import 'package:dondoni/core/theme/app_colors.dart';

import 'package:dondoni/core/models/notification_item.dart';
import 'package:dondoni/core/network/api_client.dart';
import 'package:dondoni/core/network/api_exception.dart';
import 'package:dondoni/core/repositories/notification_repository.dart';
import 'package:dondoni/core/widgets/vue_async.dart';

/// Centre de notifications, alimenté par le backend.
///
/// Les onglets reprennent les types du serveur : « Paiements » filtre sur
/// `PAIEMENT`, « Infos & Alertes » regroupe `ALERTE`, `SYSTEME` et `PROMO`.
class NotificationsPage extends StatefulWidget {
  const NotificationsPage({super.key});

  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  static const List<List<String>> _filtres = [
    <String>[], // Tout
    <String>['PAIEMENT'],
    <String>['ALERTE', 'SYSTEME', 'PROMO'],
  ];

  final NotificationRepository _repository = NotificationRepository();

  late Future<PageResponse<NotificationItem>> _notifications;
  int _ongletActif = 0;

  /// Liste locale : elle absorbe les suppressions et les marquages sans
  /// relancer un appel réseau à chaque geste.
  List<NotificationItem>? _elements;

  @override
  void initState() {
    super.initState();
    _charger();
  }

  void _charger() {
    setState(() {
      _elements = null;
      _notifications = _repository.mesNotifications(types: _filtres[_ongletActif]).then((page) {
        _elements = List.of(page.contenu);
        return page;
      });
    });
  }

  void _changerOnglet(int index) {
    if (_ongletActif == index) return;
    _ongletActif = index;
    _charger();
  }

  void _signalerErreur(ApiException e) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(backgroundColor: Colors.red.shade700, content: Text(e.message)),
    );
  }

  Future<void> _marquerLue(NotificationItem item) async {
    if (item.lue) return;
    setState(() {
      _elements = _elements
          ?.map((n) => n.id == item.id ? n.copyWith(lue: true) : n)
          .toList();
    });
    try {
      await _repository.marquerLue(item.id);
    } on ApiException catch (e) {
      _signalerErreur(e);
      _charger();
    }
  }

  Future<void> _marquerToutesLues() async {
    setState(() {
      _elements = _elements?.map((n) => n.copyWith(lue: true)).toList();
    });
    try {
      await _repository.marquerToutesLues();
    } on ApiException catch (e) {
      _signalerErreur(e);
      _charger();
    }
  }

  Future<void> _supprimer(NotificationItem item, bool isFrench) async {
    setState(() {
      _elements = _elements?.where((n) => n.id != item.id).toList();
    });
    try {
      await _repository.supprimer(item.id);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(isFrench ? 'Notification supprimée' : 'Notification deleted'),
          duration: const Duration(seconds: 2),
        ),
      );
    } on ApiException catch (e) {
      _signalerErreur(e);
      _charger();
    }
  }

  Future<void> _supprimerToutes() async {
    setState(() => _elements = const []);
    try {
      await _repository.supprimerToutes();
    } on ApiException catch (e) {
      _signalerErreur(e);
      _charger();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primaryColor = theme.colorScheme.primary;
    final onSurface = theme.colorScheme.onSurface;
    final isFrench = Localizations.localeOf(context).languageCode == 'fr';
    final aDesElements = (_elements?.isNotEmpty ?? false);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(
          'Notifications',
          style: TextStyle(color: onSurface, fontWeight: FontWeight.bold),
        ),
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new_rounded, color: onSurface, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        actions: aDesElements
            ? [
                TextButton(
                  onPressed: _marquerToutesLues,
                  child: Text(
                    isFrench ? 'Tout lire' : 'Read all',
                    style: TextStyle(color: primaryColor, fontWeight: FontWeight.w600),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.delete_sweep_outlined, color: AppColors.redAccent),
                  onPressed: () => _confirmerSuppressionTotale(isFrench),
                ),
              ]
            : null,
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  _onglet(0, isFrench ? 'Tout' : 'All'),
                  const SizedBox(width: 8),
                  _onglet(1, isFrench ? 'Paiements' : 'Payments'),
                  const SizedBox(width: 8),
                  _onglet(2, isFrench ? 'Infos & Alertes' : 'Info & Alerts'),
                ],
              ),
            ),
          ),
          const Divider(height: 1, thickness: 1, color: Colors.black12),
          Expanded(
            child: VueAsync<PageResponse<NotificationItem>>(
              future: _notifications,
              onRetry: _charger,
              builder: (context, _) {
                final elements = _elements ?? const <NotificationItem>[];
                if (elements.isEmpty) return _etatVide(isFrench);

                return RefreshIndicator(
                  onRefresh: () async {
                    _charger();
                    await _notifications;
                  },
                  child: ListView.builder(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    itemCount: elements.length,
                    itemBuilder: (context, index) {
                      final item = elements[index];
                      return Dismissible(
                        key: ValueKey(item.id),
                        direction: DismissDirection.endToStart,
                        onDismissed: (_) => _supprimer(item, isFrench),
                        background: Container(
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.only(right: 24),
                          color: AppColors.redAccent,
                          child: const Icon(
                            Icons.delete_outline_rounded,
                            color: Colors.white,
                            size: 28,
                          ),
                        ),
                        child: _carte(item, isFrench),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  void _confirmerSuppressionTotale(bool isFrench) {
    final theme = Theme.of(context);
    final onSurface = theme.colorScheme.onSurface;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: theme.cardColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          isFrench ? 'Tout effacer ?' : 'Clear all?',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        content: Text(
          isFrench
              ? 'Voulez-vous supprimer toutes vos notifications ?'
              : 'Do you want to delete all your notifications?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              isFrench ? 'Annuler' : 'Cancel',
              style: TextStyle(color: onSurface.withValues(alpha: 0.6)),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _supprimerToutes();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.redAccent,
              foregroundColor: Colors.white,
              elevation: 0,
            ),
            child: Text(isFrench ? 'Effacer' : 'Clear'),
          ),
        ],
      ),
    );
  }

  Widget _onglet(int index, String titre) {
    final theme = Theme.of(context);
    final primaryColor = theme.colorScheme.primary;
    final onSurface = theme.colorScheme.onSurface;
    final estActif = _ongletActif == index;

    return InkWell(
      onTap: () => _changerOnglet(index),
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
        decoration: BoxDecoration(
          color: estActif ? primaryColor : theme.cardColor,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: estActif ? Colors.transparent : onSurface.withValues(alpha: 0.08),
            width: 1,
          ),
        ),
        child: Text(
          titre,
          style: TextStyle(
            color: estActif ? Colors.white : onSurface.withValues(alpha: 0.8),
            fontWeight: estActif ? FontWeight.bold : FontWeight.w500,
            fontSize: 13,
          ),
        ),
      ),
    );
  }

  Widget _carte(NotificationItem item, bool isFrench) {
    final theme = Theme.of(context);
    final onSurface = theme.colorScheme.onSurface;
    final primaryColor = theme.colorScheme.primary;

    final (icone, couleurFond, couleurIcone) = switch (item.type) {
      'PAIEMENT' => (Icons.check_circle_rounded, primaryColor.withValues(alpha: 0.1), primaryColor),
      'ALERTE' => (
          Icons.star_rounded,
          AppColors.secondary.withValues(alpha: 0.1),
          AppColors.secondary
        ),
      'PROMO' => (
          Icons.card_giftcard_rounded,
          Colors.purple.withValues(alpha: 0.1),
          Colors.purple
        ),
      _ => (
          Icons.security_rounded,
          AppColors.redAccent.withValues(alpha: 0.1),
          AppColors.redAccent
        ),
    };

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        color: item.lue ? theme.cardColor : theme.cardColor.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(16),
        border: item.lue
            ? null
            : Border.all(color: primaryColor.withValues(alpha: 0.25), width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        leading: Stack(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(color: couleurFond, shape: BoxShape.circle),
              child: Icon(icone, color: couleurIcone, size: 24),
            ),
            if (!item.lue)
              Positioned(
                right: 0,
                top: 0,
                child: Container(
                  width: 10,
                  height: 10,
                  decoration: const BoxDecoration(
                    color: AppColors.redAccent,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
          ],
        ),
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                item.titre(enFrancais: isFrench),
                style: TextStyle(
                  fontWeight: item.lue ? FontWeight.w600 : FontWeight.bold,
                  fontSize: 14,
                  color: onSurface,
                ),
              ),
            ),
            Text(
              item.anciennete(enFrancais: isFrench),
              style: TextStyle(fontSize: 11, color: onSurface.withValues(alpha: 0.4)),
            ),
          ],
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 6.0),
          child: Text(
            item.corps(enFrancais: isFrench),
            style: TextStyle(
              fontSize: 12.5,
              color: onSurface.withValues(alpha: item.lue ? 0.6 : 0.8),
              height: 1.3,
            ),
          ),
        ),
        onTap: () => _marquerLue(item),
      ),
    );
  }

  Widget _etatVide(bool isFrench) {
    final onSurface = Theme.of(context).colorScheme.onSurface;

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: onSurface.withValues(alpha: 0.04),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.notifications_off_outlined,
              size: 72,
              color: onSurface.withValues(alpha: 0.3),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            isFrench ? 'Aucune notification' : 'No notifications',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: onSurface.withValues(alpha: 0.8),
            ),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 40.0),
            child: Text(
              isFrench
                  ? "Vos notifications et alertes de paiement s'afficheront ici."
                  : 'Your payment alerts and notifications will show up here.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13.5,
                color: onSurface.withValues(alpha: 0.45),
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
