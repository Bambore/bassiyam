import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:bassyam/l10n/app_localizations.dart';
import 'package:bassyam/features/home/presentation/pages/home_page.dart';
import 'package:bassyam/core/utils/biometric_helper.dart';
import 'sign_up_page.dart';

class OtpPage extends StatefulWidget {
  final String phoneNumber;

  const OtpPage({super.key, required this.phoneNumber});

  @override
  State<OtpPage> createState() => _OtpPageState();
}

class _OtpPageState extends State<OtpPage> {
  final List<TextEditingController> _controllers = List.generate(4, (_) => TextEditingController());
  final List<FocusNode> _focusNodes = List.generate(4, (_) => FocusNode());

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
    if (value.length == 1 && index < 3) {
      _focusNodes[index + 1].requestFocus();
    }
    if (value.isEmpty && index > 0) {
      _focusNodes[index - 1].requestFocus();
    }
  }

  Future<void> _verifyCode(AppLocalizations localizations) async {
    final code = _controllers.map((c) => c.text).join();
    if (code.length < 4) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(localizations.enter4Digits),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    final bool alreadyRegistered = widget.phoneNumber.replaceAll(' ', '').endsWith('0');
    final isFrench = Localizations.localeOf(context).languageCode == 'fr';

    // Show success dialog, then offer biometrics setup if already registered
    if (mounted) {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (BuildContext context) {
          final theme = Theme.of(context);
          return AlertDialog(
            backgroundColor: theme.cardColor,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            title: Text(
              localizations.verifySuccessTitle,
              style: TextStyle(color: theme.colorScheme.onSurface, fontWeight: FontWeight.bold),
            ),
            content: Text(
              alreadyRegistered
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
                  Navigator.of(context).pop(); // dismiss dialog
                  if (alreadyRegistered) {
                    await _handleBiometricsSetup();
                  } else {
                    // Go to complete profile screen
                    Navigator.of(context).pushAndRemoveUntil(
                      MaterialPageRoute(builder: (context) => const SignUpPage()),
                      (route) => false,
                    );
                  }
                },
                child: const Text(
                  'OK',
                  style: TextStyle(color: Color(0xFF0F5132), fontWeight: FontWeight.bold),
                ),
              )
            ],
          );
        },
      );
    }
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
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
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
                  backgroundColor: const Color(0xFF0F5132),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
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
              decoration: const BoxDecoration(
                color: Color(0xFF0F5132), // Forest Green
                borderRadius: BorderRadius.only(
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
                  // 4 digit inputs
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: List.generate(4, (index) {
                      return SizedBox(
                        width: 60,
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
                        borderRadius: BorderRadius.circular(16),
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
