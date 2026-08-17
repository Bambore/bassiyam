import 'dart:async';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:dondoni/l10n/app_localizations.dart';
import 'package:dondoni/features/auth/presentation/pages/sign_in_page.dart';
import 'package:dondoni/core/utils/biometric_helper.dart';
import 'package:dondoni/core/network/api_exception.dart';
import 'package:dondoni/core/repositories/profil_repository.dart';
import 'package:dondoni/core/services/auth_service.dart';
import 'package:dondoni/app.dart';
import 'edit_profile_page.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final ProfilRepository _profils = ProfilRepository();
  final AuthService _auth = AuthService();

  String _name = '';
  String _email = '';
  String _city = '';
  String _photoUrl = '';
  String _phone = '';
  bool _useBiometrics = false;

  @override
  void initState() {
    super.initState();
    _loadProfileData();
  }

  /// Affiche d'abord le cache local, puis la version du serveur.
  ///
  /// La biométrie reste un réglage de l'appareil : elle est lue localement.
  Future<void> _loadProfileData() async {
    final prefs = await SharedPreferences.getInstance();
    if (mounted) {
      setState(() {
        _name = prefs.getString('profile_name') ?? '';
        _email = prefs.getString('profile_email') ?? '';
        _city = prefs.getString('profile_city') ?? '';
        _photoUrl = prefs.getString('profile_photo_url') ?? '';
        _phone = prefs.getString('profile_phone') ?? '';
        _useBiometrics = prefs.getBool('use_biometrics') ?? false;
      });
    }

    try {
      final profil = await _profils.monProfil();
      if (!mounted) return;

      setState(() {
        _name = profil.nomComplet ?? _name;
        _email = profil.email ?? '';
        _city = profil.ville ?? '';
        _photoUrl = profil.photoUrl ?? '';
        _phone = profil.telephone ?? '';
      });

      await prefs.setString('profile_name', profil.nomComplet ?? '');
      await prefs.setString('profile_email', profil.email ?? '');
      await prefs.setString('profile_city', profil.ville ?? '');
      await prefs.setString('profile_photo_url', profil.photoUrl ?? '');
      await prefs.setString('profile_phone', profil.telephone ?? '');
    } on ApiException {
      // Hors ligne ou session expirée : le cache local reste affiché.
    }
  }

  Future<void> _logout(BuildContext context) async {
    await _auth.deconnecter();
    if (!context.mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (context) => const SignInPage()),
      (route) => false,
    );
  }

  Future<void> _deleteAccount(BuildContext context) async {
    final theme = Theme.of(context);
    final isFrench = Localizations.localeOf(context).languageCode == 'fr';

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: theme.cardColor,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          title: Text(
            isFrench ? 'Supprimer mon compte' : 'Delete Account',
            style: TextStyle(
              color: theme.colorScheme.onSurface,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: Text(
            isFrench
                ? 'Êtes-vous sûr de vouloir supprimer définitivement votre compte ? Cette action est irréversible.'
                : 'Are you sure you want to permanently delete your account? This action cannot be undone.',
            style: TextStyle(
              color: theme.colorScheme.onSurface,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(
                isFrench ? 'Annuler' : 'Cancel',
                style: TextStyle(color: theme.colorScheme.primary),
              ),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(
                isFrench ? 'Supprimer' : 'Delete',
                style: const TextStyle(color: Color(0xFFEF2B2D), fontWeight: FontWeight.bold),
              ),
            ),
          ],
        );
      },
    );

    if (confirmed == true) {
      try {
        await _profils.supprimerMonCompte();
      } on ApiException catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(backgroundColor: Colors.red.shade700, content: Text(e.message)),
          );
        }
        return;
      }

      final prefs = await SharedPreferences.getInstance();
      await prefs.clear();

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              isFrench ? 'Votre compte a été supprimé avec succès.' : 'Your account has been successfully deleted.',
            ),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (context) => const SignInPage()),
          (route) => false,
        );
      }
    }
  }

  void _showLanguageSelector(BuildContext context, Locale currentLocale) {
    final theme = Theme.of(context);
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: theme.cardColor,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          title: Text(
            currentLocale.languageCode == 'fr' ? 'Choisir la langue' : 'Choose Language',
            style: TextStyle(
              color: theme.colorScheme.onSurface,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Text('🇫🇷', style: TextStyle(fontSize: 24)),
                title: Text(
                  'Français',
                  style: TextStyle(
                    color: theme.colorScheme.onSurface,
                    fontWeight: currentLocale.languageCode == 'fr' ? FontWeight.bold : FontWeight.normal,
                  ),
                ),
                trailing: currentLocale.languageCode == 'fr'
                    ? Icon(Icons.check_circle, color: theme.colorScheme.primary)
                    : null,
                onTap: () {
                  MyApp.setLocale(context, const Locale('fr'));
                  Navigator.pop(context);
                  _enregistrerPreferences(langue: 'FR');
                },
              ),
              ListTile(
                leading: const Text('🇺🇸', style: TextStyle(fontSize: 24)),
                title: Text(
                  'English',
                  style: TextStyle(
                    color: theme.colorScheme.onSurface,
                    fontWeight: currentLocale.languageCode == 'en' ? FontWeight.bold : FontWeight.normal,
                  ),
                ),
                trailing: currentLocale.languageCode == 'en'
                    ? Icon(Icons.check_circle, color: theme.colorScheme.primary)
                    : null,
                onTap: () {
                  MyApp.setLocale(context, const Locale('en'));
                  Navigator.pop(context);
                  _enregistrerPreferences(langue: 'EN');
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _navigateToEditProfile() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => EditProfilePage(
          currentName: _name,
          currentEmail: _email,
          currentCity: _city,
        ),
      ),
    );

    if (result == true) {
      _loadProfileData(); // Reload profile details dynamically
    }
  }

  /// Répercute une préférence sur le profil serveur, sans bloquer l'interface :
  /// un échec réseau ne doit pas empêcher le réglage local de s'appliquer.
  Future<void> _enregistrerPreferences({
    String? langue,
    bool? themeSombre,
    bool? biometrieActivee,
    bool? notificationsActivees,
  }) async {
    try {
      await _profils.mettreAJour(
        langue: langue,
        themeSombre: themeSombre,
        biometrieActivee: biometrieActivee,
        notificationsActivees: notificationsActivees,
      );
    } on ApiException {
      // Préférence conservée localement ; elle repartira au prochain appel.
    }
  }

  Future<void> _toggleBiometrics(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    final isFrench = Localizations.localeOf(context).languageCode == 'fr';

    if (enabled) {
      final hasBiometrics = await BiometricHelper.isBiometricsAvailable();
      if (!hasBiometrics) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                isFrench
                    ? 'La biométrie n\'est pas disponible sur cet appareil.'
                    : 'Biometrics are not available on this device.',
              ),
            ),
          );
        }
        return;
      }

      // Show explanatory popup dialog before triggering authentication
      if (mounted) {
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (BuildContext context) {
            final theme = Theme.of(context);
            return AlertDialog(
              backgroundColor: theme.cardColor,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              title: Text(
                isFrench ? 'Activer la sécurité empreinte' : 'Enable Fingerprint Security',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              content: Text(
                isFrench
                    ? 'La sécurité par empreinte digitale vous permet d\'accéder rapidement et en toute sécurité à dOni-dOni en utilisant les données biométriques enregistrées sur votre appareil.'
                    : 'Fingerprint security allows you to quickly and securely access dOni-dOni using biometric data stored on your device.',
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                    setState(() {
                      _useBiometrics = false;
                    });
                  },
                  child: Text(
                    isFrench ? 'Annuler' : 'Cancel',
                    style: TextStyle(color: theme.colorScheme.onSurface.withValues(alpha: 0.6)),
                  ),
                ),
                ElevatedButton(
                  onPressed: () async {
                    Navigator.of(context).pop();
                    final success = await BiometricHelper.authenticate();
                    if (success) {
                      await prefs.setBool('use_biometrics', true);
                      setState(() {
                        _useBiometrics = true;
                      });
                      unawaited(_enregistrerPreferences(biometrieActivee: true));
                      if (mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              isFrench
                                  ? 'Sécurité empreinte activée.'
                                  : 'Fingerprint security enabled.',
                            ),
                            backgroundColor: theme.colorScheme.primary,
                          ),
                        );
                      }
                    } else {
                      setState(() {
                        _useBiometrics = false;
                      });
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: theme.colorScheme.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  child: Text(isFrench ? 'Activer' : 'Enable'),
                ),
              ],
            );
          },
        );
      }
    } else {
      // Toggle off directly
      await prefs.setBool('use_biometrics', false);
      setState(() {
        _useBiometrics = false;
      });
      unawaited(_enregistrerPreferences(biometrieActivee: false));
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              isFrench
                  ? 'Sécurité empreinte désactivée.'
                  : 'Fingerprint security disabled.',
            ),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final onSurface = theme.colorScheme.onSurface;
    final primaryColor = theme.colorScheme.primary;
    final currentLocale = Localizations.localeOf(context);
    final isDark = MyApp.isDarkMode(context);
    final isFrench = currentLocale.languageCode == 'fr';

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header: Title and Logout button on the right
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  localizations.profileTitle,
                  style: TextStyle(
                    color: onSurface,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                // Power / Logout button in a rounded container
                Container(
                  decoration: BoxDecoration(
                    border: Border.all(color: onSurface.withValues(alpha: 0.15)),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: IconButton(
                    icon: const Icon(Icons.power_settings_new_rounded, color: Color(0xFFEF2B2D)),
                    onPressed: () => _logout(context),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Profile info card (Verified status, name, email, city)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: theme.cardColor,
                borderRadius: BorderRadius.circular(8),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                children: [
                  // Circular Avatar
                  Container(
                    width: 70,
                    height: 70,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: onSurface.withValues(alpha: 0.1), width: 2),
                      image: _photoUrl.isNotEmpty
                          ? DecorationImage(
                              image: NetworkImage(_photoUrl),
                              fit: BoxFit.cover,
                            )
                          : const DecorationImage(
                              image: AssetImage('assets/images/nft_art.png'),
                              fit: BoxFit.cover,
                            ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  // Name, email and verified badge
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Verified badge
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: const Color(0xFFEF2B2D), // Burkina Faso flag red
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.verified_rounded,
                                color: Colors.white,
                                size: 11,
                              ),
                              SizedBox(width: 4),
                              Text(
                                'VERIFIED',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 9,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          _name,
                          style: TextStyle(
                            color: onSurface,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          _email.isNotEmpty ? _email : (isFrench ? 'Aucun e-mail' : 'No email'),
                          style: TextStyle(
                            color: onSurface.withValues(alpha: 0.55),
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${isFrench ? "Ville" : "City"}: $_city',
                          style: TextStyle(
                            color: onSurface.withValues(alpha: 0.45),
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        if (_phone.isNotEmpty) ...[
                          const SizedBox(height: 2),
                          Text(
                            '${isFrench ? "Téléphone" : "Phone"}: $_phone',
                            style: TextStyle(
                              color: onSurface.withValues(alpha: 0.45),
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Settings options items list
            Expanded(
              child: ListView(
                padding: const EdgeInsets.only(bottom: 100),
                children: [
                  _buildSettingsTile(
                    context,
                    icon: Icons.person_outline,
                    title: isFrench ? 'Informations personnelles' : 'Personal Information',
                    onTap: _navigateToEditProfile,
                  ),
                  _buildSettingsTile(
                    context,
                    icon: Icons.fingerprint,
                    title: isFrench ? 'Sécurité empreinte' : 'Fingerprint Security',
                    trailing: Switch(
                      value: _useBiometrics,
                      activeThumbColor: primaryColor,
                      activeTrackColor: primaryColor.withValues(alpha: 0.5),
                      onChanged: _toggleBiometrics,
                    ),
                  ),
                  _buildSettingsTile(
                    context,
                    icon: Icons.g_translate_outlined,
                    title: isFrench ? 'Langue' : 'Language',
                    onTap: () => _showLanguageSelector(context, currentLocale),
                  ),
                  _buildSettingsTile(
                    context,
                    icon: Icons.dark_mode_outlined,
                    title: isFrench ? 'Thème Sombre' : 'Dark Theme',
                    trailing: Switch(
                      value: isDark,
                      activeThumbColor: primaryColor,
                      activeTrackColor: primaryColor.withValues(alpha: 0.5),
                      onChanged: (val) {
                        MyApp.toggleTheme(context);
                      },
                    ),
                  ),
                  _buildSettingsTile(
                    context,
                    icon: Icons.notifications_none_outlined,
                    title: isFrench ? 'Notifications' : 'Notifications',
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(isFrench ? 'Notifications' : 'Notifications')),
                      );
                    },
                  ),
                  _buildSettingsTile(
                    context,
                    icon: Icons.delete_outline_rounded,
                    title: isFrench ? 'Supprimer mon compte' : 'Delete Account',
                    iconColor: const Color(0xFFEF2B2D),
                    iconBgColor: const Color(0xFFEF2B2D).withValues(alpha: 0.1),
                    textColor: const Color(0xFFEF2B2D),
                    onTap: () => _deleteAccount(context),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSettingsTile(
    BuildContext context, {
    required IconData icon,
    required String title,
    Widget? trailing,
    VoidCallback? onTap,
    Color? iconColor,
    Color? iconBgColor,
    Color? textColor,
  }) {
    final theme = Theme.of(context);
    final onSurface = theme.colorScheme.onSurface;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: iconBgColor ?? theme.colorScheme.primary.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(
            icon,
            color: iconColor ?? theme.colorScheme.primary,
            size: 20,
          ),
        ),
        title: Text(
          title,
          style: TextStyle(
            color: textColor ?? onSurface,
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
        ),
        trailing: trailing ??
            Icon(
              Icons.chevron_right_rounded,
              color: onSurface.withValues(alpha: 0.4),
              size: 20,
            ),
        onTap: onTap,
      ),
    );
  }
}
