import 'package:flutter/material.dart';
import 'package:bassyam/l10n/app_localizations.dart';
import 'package:bassyam/features/groupage/presentation/pages/groupage_page.dart';
import 'package:bassyam/features/auth/presentation/pages/sign_in_page.dart';

class GroupageDetailPage extends StatefulWidget {
  final GroupageItem groupage;
  final bool isGuest;
  final Function(String) onJoined;

  const GroupageDetailPage({
    super.key,
    required this.groupage,
    required this.isGuest,
    required this.onJoined,
  });

  @override
  State<GroupageDetailPage> createState() => _GroupageDetailPageState();
}

class _GroupageDetailPageState extends State<GroupageDetailPage> {
  int _activeImageIndex = 0;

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

    final spacesLeft = widget.groupage.targetParticipants - widget.groupage.participants.length;
    final hasParticipated = widget.groupage.participants.contains('Vous (Moi)');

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
          style: TextStyle(
            color: onSurface,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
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
                  // Image Preview
                  Container(
                    height: 220,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(24),
                      image: DecorationImage(
                        image: AssetImage(widget.groupage.images[_activeImageIndex]),
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  // Thumbnail slider
                  SizedBox(
                    height: 50,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: widget.groupage.images.length,
                      itemBuilder: (context, index) {
                        final isSelected = index == _activeImageIndex;
                        return GestureDetector(
                          onTap: () {
                            setState(() {
                              _activeImageIndex = index;
                            });
                          },
                          child: Container(
                            width: 50,
                            margin: const EdgeInsets.only(right: 10),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(10),
                              border: isSelected
                                  ? Border.all(color: primaryColor, width: 2)
                                  : Border.all(color: onSurface.withValues(alpha: 0.15)),
                              image: DecorationImage(
                                image: AssetImage(widget.groupage.images[index]),
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 24),
                  // Title, country and Price info
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          widget.groupage.title,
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
                          widget.groupage.country,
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
                    widget.groupage.amount,
                    style: const TextStyle(
                      color: Color(0xFFEF2B2D), // Burkina Faso Red
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                  const Divider(height: 32),
                  // Members
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        isFrench
                            ? 'Participants (${widget.groupage.participants.length}/${widget.groupage.targetParticipants})'
                            : 'Participants (${widget.groupage.participants.length}/${widget.groupage.targetParticipants})',
                        style: TextStyle(
                          color: onSurface,
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                      Text(
                        spacesLeft > 0
                            ? (isFrench ? '$spacesLeft places libres' : '$spacesLeft free spots')
                            : (isFrench ? 'Complet' : 'Full'),
                        style: TextStyle(
                          color: spacesLeft > 0 ? primaryColor : Colors.grey,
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
                    children: widget.groupage.participants.map((name) {
                      final isMe = name == 'Vous (Moi)';
                      return Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: isMe ? primaryColor.withValues(alpha: 0.15) : onSurface.withValues(alpha: 0.05),
                          borderRadius: BorderRadius.circular(12),
                          border: isMe ? Border.all(color: primaryColor, width: 1) : null,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.person_outline_rounded,
                              size: 14,
                              color: isMe ? primaryColor : onSurface.withValues(alpha: 0.6),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              name,
                              style: TextStyle(
                                color: isMe ? primaryColor : onSurface,
                                fontSize: 13,
                                fontWeight: isMe ? FontWeight.bold : FontWeight.normal,
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
          ),
          // Action buttons bottom block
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
                onPressed: hasParticipated || spacesLeft <= 0
                    ? null
                    : () {
                        if (!_checkGuestAction(context)) {
                          widget.onJoined(widget.groupage.id);
                          setState(() {});
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(isFrench
                                  ? 'Succès ! Vous participez maintenant à ce groupage.'
                                  : 'Success! You joined this group purchase.'),
                              backgroundColor: primaryColor,
                            ),
                          );
                        }
                      },
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryColor,
                  foregroundColor: Colors.white,
                  disabledBackgroundColor: Colors.grey[400],
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  minimumSize: const Size(double.infinity, 50),
                ),
                child: Text(
                  hasParticipated
                      ? (isFrench ? 'Déjà inscrit' : 'Already Joined')
                      : (spacesLeft <= 0
                          ? (isFrench ? 'Groupage Complet' : 'Group Full')
                          : (isFrench ? 'Participer au Groupage' : 'Join Group Buy')),
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
