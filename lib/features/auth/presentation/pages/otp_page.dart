import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:dondoni/l10n/app_localizations.dart';
import 'package:dondoni/features/home/presentation/pages/home_page.dart';
import 'package:dondoni/core/utils/biometric_helper.dart';
import 'sign_up_page.dart';

import 'package:dondoni/core/network/api_exception.dart';
import 'package:dondoni/core/repositories/profil_repository.dart';
import 'package:dondoni/core/services/auth_service.dart';

class OtpPage extends StatefulWidget {
  final String phoneNumber;

  const OtpPage({super.key, required this.phoneNumber});

  @override
  State<OtpPage> createState() => _OtpPageState();
}

class _OtpPageState extends State<OtpPage> {
  final List<TextEditingController> _controllers = List.generate(6, (_) => TextEditingController());
  final List<FocusNode> _focusNodes = List.generate(6, (_) => FocusNode());
  final AuthService _auth = AuthService();
  final ProfilRepository _profils = ProfilRepository();

  @override
  void dispose() {
    for (var controller in _controllers) {
      controller.dispose();
    }
    for (var node in _focusNodes) {
      node.dispose();
    }
    super.dispose();
  }

  void _nextField(String value, int index) {
    if (value.length == 1 && index < 5) {
      _focusNodes[index + 1].requestFocus();
    }
    if (value.isEmpty && index > 0) {
      _focusNodes[index - 1].requestFocus();
    }
  }

  Future<void> _verifyCode(AppLocalizations localizations) async {
    final code = _controllers.map((c) => c.text).join();
    final isFrench = Localizations.localeOf(context).languageCode == 'fr';
    if (code.length < 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(isFrench ? 'Veuillez entrer un code à 6 chiffres.' : 'Please enter a 6-digit code.'),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    // Show loading spinner
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(
        child: CircularProgressIndicator(color: Colors.white),
      ),
    );

    // Le backend crée le compte au premier code validé : il reste seulement à
    // savoir si le profil a déjà été complété.
    bool profilAComleter = false;

    try {
      await _auth.verifierOtp(
        telephone: widget.phoneNumber.replaceAll(' ', ''),
        code: code,
      );

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('profile_phone', widget.phoneNumber);

      final profil = await _profils.monProfil();
      profilAComleter = (profil.nomComplet ?? '').trim().isEmpty;

      if (mounted) Navigator.pop(context); // Ferme le voile de chargement
    } on ApiException catch (e) {
      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.message), backgroundColor: Colors.redAccent),
        );
      }
      return;
    }

    if (!mounted) return;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        final theme = Theme.of(context);
        return AlertDialog(
          backgroundColor: theme.cardColor,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          title: Text(
            localizations.verifySuccessTitle,
            style: TextStyle(color: theme.colorScheme.onSurface, fontWeight: FontWeight.bold),
          ),
          content: Text(
            !profilAComleter
                ? (isFrench
                    ? 'Vérification réussie ! Connexion en cours...'
                    : 'Verification successful! Logging in...')
                : (isFrench
                    ? 'Vérification réussie ! Veuillez compléter votre profil.'
                    : 'Verification successful! Please complete your profile.'),
            style: TextStyle(color: theme.colorScheme.onSurface.withValues(alpha: 0.7)),
          ),
          actions: [
            TextButton(
              onPressed: () async {
                Navigator.of(context).pop();
                if (!profilAComleter) {
                  await _handleBiometricsSetup();
                } else {
                  Navigator.of(context).pushAndRemoveUntil(
                    MaterialPageRoute(
                      builder: (context) => SignUpPage(phoneNumber: widget.phoneNumber),
                    ),
                    (route) => false,
                  );
                }
              },
              child: Text(
                'OK',
                style: TextStyle(
                  color: Theme.of(context).colorScheme.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            )
          ],
        );
      },
    );
  }

  Future<void> _handleBiometricsSetup() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('profile_phone', widget.phoneNumber);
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
    final localizations = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final onSurface = theme.colorScheme.onSurface;
    final primaryColor = theme.colorScheme.primary;
    final isFrench = Localizations.localeOf(context).languageCode == 'fr';

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Immersive brand green curved header matching SignInPage design
            Container(
              height: 230,
              decoration: BoxDecoration(
                color: primaryColor,
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(40),
                  bottomRight: Radius.circular(40),
                ),
              ),
              child: Stack(
                children: [
                  // Back button top left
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
                      isFrench ? 'Vérification OTP' : 'OTP Verification',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                        height: 1.25,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            // OTP Fields Form
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    localizations.otpSubtitle(widget.phoneNumber),
                    style: TextStyle(
                      color: onSurface.withValues(alpha: 0.6),
                      fontSize: 14,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 48),
                  // 6 digit inputs
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: List.generate(6, (index) {
                      return SizedBox(
                        width: 45,
                        child: TextField(
                          controller: _controllers[index],
                          focusNode: _focusNodes[index],
                          textAlign: TextAlign.center,
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            LengthLimitingTextInputFormatter(1),
                            FilteringTextInputFormatter.digitsOnly,
                          ],
                          style: TextStyle(
                            fontSize: 24,
                            color: onSurface,
                            fontWeight: FontWeight.bold,
                          ),
                          onChanged: (value) => _nextField(value, index),
                          decoration: InputDecoration(
                            filled: false,
                            contentPadding: const EdgeInsets.symmetric(vertical: 8),
                            border: UnderlineInputBorder(
                              borderSide: BorderSide(color: onSurface.withValues(alpha: 0.3), width: 2),
                            ),
                            enabledBorder: UnderlineInputBorder(
                              borderSide: BorderSide(color: onSurface.withValues(alpha: 0.3), width: 2),
                            ),
                            focusedBorder: UnderlineInputBorder(
                              borderSide: BorderSide(color: primaryColor, width: 2),
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: 40),
                  // Resend notification link
                  GestureDetector(
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(localizations.otpResent),
                          backgroundColor: primaryColor,
                        ),
                      );
                    },
                    child: Text.rich(
                      TextSpan(
                        text: localizations.resendCode.split('?').first + '? ',
                        style: TextStyle(color: onSurface.withValues(alpha: 0.6), fontSize: 13),
                        children: [
                          TextSpan(
                            text: localizations.resendAction,
                            style: TextStyle(
                              color: primaryColor,
                              fontWeight: FontWeight.bold,
                            ),
                          )
                        ],
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const SizedBox(height: 48),
                  // Verify button
                  ElevatedButton(
                    onPressed: () => _verifyCode(localizations),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryColor,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      minimumSize: const Size(double.infinity, 52),
                    ),
                    child: Text(
                      localizations.verify,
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
