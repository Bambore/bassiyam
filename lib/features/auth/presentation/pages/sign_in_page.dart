import 'package:flutter/material.dart';
import 'package:dondoni/l10n/app_localizations.dart';
import 'package:dondoni/core/utils/intl_phone_input.dart';
import 'otp_page.dart';
import 'package:dondoni/features/home/presentation/pages/home_page.dart';
import 'package:dondoni/core/network/api_exception.dart';
import 'package:dondoni/core/services/auth_service.dart';

class GoogleIconWidget extends StatelessWidget {
  const GoogleIconWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: const Size(20, 20),
      painter: _GoogleIconPainter(),
    );
  }
}

class _GoogleIconPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final double r = size.width / 2;
    final center = Offset(size.width / 2, size.height / 2);
    final rect = Rect.fromCircle(center: center, radius: r - 2);

    // Red segment (top)
    final redPaint = Paint()
      ..color = const Color(0xFFEA4335)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.5;
    canvas.drawArc(rect, -2.4, 1.3, false, redPaint);

    // Yellow segment (left)
    final yellowPaint = Paint()
      ..color = const Color(0xFFFBBC05)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.5;
    canvas.drawArc(rect, -3.9, 1.4, false, yellowPaint);

    // Green segment (bottom)
    final greenPaint = Paint()
      ..color = const Color(0xFF34A853)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.5;
    canvas.drawArc(rect, 0.7, 1.4, false, greenPaint);

    // Blue segment (right)
    final bluePaint = Paint()
      ..color = const Color(0xFF4285F4)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.5;
    canvas.drawArc(rect, -0.9, 1.5, false, bluePaint);

    // Horizontal bar inside G
    final barPaint = Paint()
      ..color = const Color(0xFF4285F4)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.5;
    canvas.drawLine(
      Offset(center.dx, center.dy),
      Offset(center.dx + r - 3, center.dy),
      barPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class SignInPage extends StatefulWidget {
  const SignInPage({super.key});

  @override
  State<SignInPage> createState() => _SignInPageState();
}

class _SignInPageState extends State<SignInPage> {
  final TextEditingController _phoneController = TextEditingController();
  String _dialCode = '+226';
  bool _acceptedTerms = false;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _phoneController.addListener(() {
      setState(() {});
    });
  }

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  void _handleGoogleSignIn(BuildContext context, ThemeData theme, bool isFrench) async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return Center(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
            decoration: BoxDecoration(
              color: theme.cardColor,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                  ),
                ),
                const SizedBox(width: 16),
                Text(
                  isFrench ? 'Connexion en cours...' : 'Signing in...',
                  style: TextStyle(
                    color: theme.colorScheme.onSurface,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    decoration: TextDecoration.none,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );

    final token = await AuthService().loginWithGoogle();

    if (context.mounted) {
      Navigator.of(context).pop(); // dismiss loading dialog
    }

    if (token != null) {
      if (mounted) {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (context) => const HomePage(isGuest: false)),
          (route) => false,
        );
      }
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              isFrench
                  ? 'Échec de la connexion avec Google'
                  : 'Google sign-in failed',
            ),
            backgroundColor: Colors.red,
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
    final isFrench = Localizations.localeOf(context).languageCode == 'fr';
    final phoneDigits = _phoneController.text.replaceAll(' ', '');
    final bool isPhoneValid = _dialCode == '+226' ? phoneDigits.length == 8 : phoneDigits.length >= 8;
    final isFormValid = _acceptedTerms && isPhoneValid;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Immersive brand green header container with curved bottom and arches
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
                  // Abstract background arches decoration
                  Positioned(
                    right: -50,
                    top: -50,
                    child: Container(
                      width: 200,
                      height: 200,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.05),
                          width: 25,
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    right: -10,
                    top: -10,
                    child: Container(
                      width: 140,
                      height: 140,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.08),
                          width: 15,
                        ),
                      ),
                    ),
                  ),
                  // Welcome Text
                  Positioned(
                    left: 24,
                    bottom: 32,
                    child: Text(
                      isFrench ? 'Bienvenue sur\ndOni-dOni' : 'Welcome to\ndOni-dOni',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        height: 1.25,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            // Login Content Card
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    isFrench ? 'Pour continuer, veuillez vous connecter' : 'To continue, please sign in',
                    style: TextStyle(
                      color: onSurface.withValues(alpha: 0.7),
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 20),
                  // Phone input
                  IntlPhoneInput(
                    controller: _phoneController,
                    hintText: localizations.enterPhoneNumber,
                    onCountryChanged: (code) {
                      setState(() {
                        _dialCode = code;
                      });
                    },
                  ),
                  const SizedBox(height: 8),
                  // Verification help note
                  Text(
                    isFrench
                        ? '*Un code de validation OTP vous sera envoyé'
                        : '*We will send an OTP verification code',
                    style: const TextStyle(
                      color: Color(0xFFEF2B2D), // Burkina Faso Red for alerts
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 20),
                  // Terms and conditions checkbox gating
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: 24,
                        height: 24,
                        child: Checkbox(
                          value: _acceptedTerms,
                          activeColor: primaryColor,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(4),
                          ),
                          onChanged: (val) {
                            setState(() {
                              _acceptedTerms = val ?? false;
                            });
                          },
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text.rich(
                          TextSpan(
                            text: isFrench
                                ? 'En vous connectant, vous acceptez les '
                                : 'By signing in, you agree to the ',
                            style: TextStyle(
                              color: onSurface.withValues(alpha: 0.6),
                              fontSize: 11,
                              height: 1.4,
                            ),
                            children: [
                              TextSpan(
                                text: isFrench ? 'Conditions d\'utilisation' : 'Terms of Service',
                                style: TextStyle(
                                  color: primaryColor,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              TextSpan(text: isFrench ? ' et la ' : ' and '),
                              TextSpan(
                                text: isFrench
                                    ? 'Politique de confidentialité'
                                    : 'Privacy Policy',
                                style: TextStyle(
                                  color: primaryColor,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  // Submit Button
                  ElevatedButton(
                    onPressed: !isFormValid || _isLoading
                        ? null
                        : () async {
                            final phone = _phoneController.text.trim();
                            final fullPhoneNumber = '$_dialCode $phone';

                            setState(() {
                              _isLoading = true;
                            });

                            try {
                              // Le backend attend le numéro au format E.164, sans espace.
                              await AuthService()
                                  .envoyerOtp(fullPhoneNumber.replaceAll(' ', ''));

                              if (mounted) {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => OtpPage(
                                      phoneNumber: fullPhoneNumber,
                                    ),
                                  ),
                                );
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
                            isFrench ? 'Connexion' : 'Sign In',
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                  ),
                  const SizedBox(height: 28),
                  // Or divider line
                  Row(
                    children: [
                      Expanded(
                        child: Divider(
                          color: onSurface.withValues(alpha: 0.1),
                          thickness: 1,
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16.0),
                        child: Text(
                          localizations.orDivider,
                          style: TextStyle(
                            color: onSurface.withValues(alpha: 0.4),
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      Expanded(
                        child: Divider(
                          color: onSurface.withValues(alpha: 0.1),
                          thickness: 1,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  // Google Sign-In
                  OutlinedButton.icon(
                    onPressed: () => _handleGoogleSignIn(context, theme, isFrench),
                    icon: const GoogleIconWidget(),
                    label: Text(
                      isFrench ? 'Continuer avec Google' : 'Continue with Google',
                      style: TextStyle(
                        color: onSurface,
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      backgroundColor: theme.cardColor,
                      side: BorderSide(
                        color: onSurface.withValues(alpha: 0.1),
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      minimumSize: const Size(double.infinity, 50),
                    ),
                  ),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
