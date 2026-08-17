import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:dondoni/core/network/api_exception.dart';
import 'package:dondoni/core/repositories/profil_repository.dart';
import 'package:dondoni/features/home/presentation/pages/home_page.dart';
import 'package:dondoni/core/utils/biometric_helper.dart';

class SignUpPage extends StatefulWidget {
  final String? phoneNumber;
  const SignUpPage({super.key, this.phoneNumber});

  @override
  State<SignUpPage> createState() => _SignUpPageState();
}

class _SignUpPageState extends State<SignUpPage> {
  final TextEditingController _lastNameController = TextEditingController();
  final TextEditingController _firstNameController = TextEditingController();
  final TextEditingController _cityController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _lastNameController.dispose();
    _firstNameController.dispose();
    _cityController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _handleBiometricsSetup() async {
    final prefs = await SharedPreferences.getInstance();
    final hasBiometrics = await BiometricHelper.isBiometricsAvailable();
    final isFrench = Localizations.localeOf(context).languageCode == 'fr';

    if (hasBiometrics && mounted) {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (BuildContext context) {
          final theme = Theme.of(context);
          return AlertDialog(
            backgroundColor: theme.cardColor,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            title: Text(
              isFrench ? 'Sécurité biométrique' : 'Biometric Security',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            content: Text(
              isFrench
                  ? 'Souhaitez-vous activer la connexion par empreinte digitale pour vos prochains accès ?'
                  : 'Would you like to enable fingerprint login for your next access?',
            ),
            actions: [
              TextButton(
                onPressed: () async {
                  await prefs.setBool('use_biometrics', false);
                  if (mounted) {
                    Navigator.of(context).pop(); // dismiss dialog
                    _goToHome();
                  }
                },
                child: Text(
                  isFrench ? 'Ignorer' : 'Ignore',
                  style: TextStyle(color: theme.colorScheme.onSurface.withValues(alpha: 0.6)),
                ),
              ),
              ElevatedButton(
                onPressed: () async {
                  final success = await BiometricHelper.authenticate();
                  if (success) {
                    await prefs.setBool('use_biometrics', true);
                    if (mounted) {
                      Navigator.of(context).pop(); // dismiss dialog
                      _goToHome();
                    }
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          isFrench
                              ? 'Échec de la validation biométrique. Veuillez réessayer.'
                              : 'Biometric verification failed. Please try again.',
                        ),
                      ),
                    );
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Theme.of(context).colorScheme.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
                child: Text(isFrench ? 'Activer' : 'Enable'),
              ),
            ],
          );
        },
      );
    } else {
      _goToHome();
    }
  }

  void _goToHome() {
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (context) => const HomePage(isGuest: false)),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final onSurface = theme.colorScheme.onSurface;
    final primaryColor = theme.colorScheme.primary;
    final isFrench = Localizations.localeOf(context).languageCode == 'fr';

    // Nom, Prénom and Ville are required. Email is optional.
    final bool isFormValid = _lastNameController.text.trim().isNotEmpty &&
        _firstNameController.text.trim().isNotEmpty &&
        _cityController.text.trim().isNotEmpty;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Curved Green Header showing "Compléter mon profil"
            Container(
              height: 220,
              decoration: BoxDecoration(
                color: primaryColor,
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(40),
                  bottomRight: Radius.circular(40),
                ),
              ),
              child: Stack(
                children: [
                  // Back Button top left
                  Positioned(
                    left: 12,
                    top: 40,
                    child: IconButton(
                      onPressed: () {
                        Navigator.pop(context);
                      },
                      icon: const Icon(
                        Icons.arrow_back_ios_new,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                  ),
                  // Background arches decoration
                  Positioned(
                    right: -40,
                    top: -40,
                    child: Container(
                      width: 180,
                      height: 180,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.05),
                          width: 20,
                        ),
                      ),
                    ),
                  ),
                  // Title Text
                  Positioned(
                    left: 24,
                    bottom: 32,
                    child: Text(
                      isFrench ? 'Compléter mon profil' : 'Complete my profile',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        height: 1.25,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            // Profile Fields Form
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    isFrench
                        ? 'Veuillez renseigner vos informations pour finaliser votre inscription.'
                        : 'Please fill in your details to finalize registration.',
                    style: TextStyle(
                      color: onSurface.withValues(alpha: 0.6),
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Last Name (Nom)
                  TextField(
                    controller: _lastNameController,
                    style: TextStyle(color: onSurface),
                    onChanged: (_) => setState(() {}),
                    textCapitalization: TextCapitalization.words,
                    decoration: InputDecoration(
                      prefixIcon: const Icon(Icons.person_outline),
                      hintText: isFrench ? 'Nom' : 'Last Name',
                    ),
                  ),
                  const SizedBox(height: 16),

                  // First Name (Prénom)
                  TextField(
                    controller: _firstNameController,
                    style: TextStyle(color: onSurface),
                    onChanged: (_) => setState(() {}),
                    textCapitalization: TextCapitalization.words,
                    decoration: InputDecoration(
                      prefixIcon: const Icon(Icons.person_outline),
                      hintText: isFrench ? 'Prénom' : 'First Name',
                    ),
                  ),
                  const SizedBox(height: 16),

                  // City (Ville)
                  TextField(
                    controller: _cityController,
                    style: TextStyle(color: onSurface),
                    onChanged: (_) => setState(() {}),
                    textCapitalization: TextCapitalization.words,
                    decoration: InputDecoration(
                      prefixIcon: const Icon(Icons.location_city_outlined),
                      hintText: isFrench ? 'Ville' : 'City',
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Email (Optionnel)
                  TextField(
                    controller: _emailController,
                    style: TextStyle(color: onSurface),
                    keyboardType: TextInputType.emailAddress,
                    decoration: InputDecoration(
                      prefixIcon: const Icon(Icons.email_outlined),
                      hintText: isFrench ? 'E-mail (Optionnel)' : 'Email (Optional)',
                    ),
                  ),
                  const SizedBox(height: 36),

                  // Submit Button
                  ElevatedButton(
                    onPressed: !isFormValid || _isLoading
                        ? null
                        : () async {
                            setState(() {
                              _isLoading = true;
                            });

                            try {
                              // Le compte existe déjà (créé à la validation du
                              // code SMS) : cette étape complète son profil.
                              final nom =
                                  '${_firstNameController.text.trim()} ${_lastNameController.text.trim()}'
                                      .trim();

                              final profil = await ProfilRepository().mettreAJour(
                                nomComplet: nom,
                                email: _emailController.text.trim(),
                                ville: _cityController.text.trim(),
                                telephone: (widget.phoneNumber ?? '').replaceAll(' ', ''),
                              );

                              final prefs = await SharedPreferences.getInstance();
                              await prefs.setString('profile_name', profil.nomComplet ?? nom);
                              await prefs.setString('profile_email', profil.email ?? '');
                              await prefs.setString('profile_city', profil.ville ?? '');
                              if (widget.phoneNumber != null) {
                                await prefs.setString('profile_phone', widget.phoneNumber!);
                              }

                              if (mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      isFrench
                                          ? 'Votre profil a été enregistré avec succès !'
                                          : 'Your profile has been saved successfully!',
                                    ),
                                    backgroundColor: primaryColor,
                                  ),
                                );

                                await _handleBiometricsSetup();
                              }
                            } on ApiException catch (e) {
                              if (mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(e.message),
                                    backgroundColor: Colors.redAccent,
                                  ),
                                );
                              }
                            } finally {
                              if (mounted) {
                                setState(() {
                                  _isLoading = false;
                                });
                              }
                            }
                          },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryColor,
                      foregroundColor: Colors.white,
                      disabledBackgroundColor: theme.cardColor.withValues(alpha: 0.4),
                      disabledForegroundColor: onSurface.withValues(alpha: 0.3),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      minimumSize: const Size(double.infinity, 52),
                      elevation: isFormValid ? 2 : 0,
                    ),
                    child: _isLoading
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : Text(
                            isFrench ? 'Enregistrer et continuer' : 'Save and continue',
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
