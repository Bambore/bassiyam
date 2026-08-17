import 'package:google_sign_in/google_sign_in.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../network/api_client.dart';
import '../network/api_exception.dart';

/// Authentification de l'application mobile.
///
/// Google et le code OTP aboutissent au même résultat : un jeton Keycloak émis
/// par le backend, stocké localement et rejoué par [ApiClient] sur chaque appel.
class AuthService {
  AuthService({ApiClient? client}) : _client = client ?? ApiClient();

  final ApiClient _client;

  /// Identifiant du client **Web** Google : c'est celui qu'attend le backend
  /// pour vérifier le jeton, pas l'identifiant Android.
  static const String _idClientGoogleWeb =
      '434153761759-ftmqtq1p6c8s0dscqb8n7d9tcen2rhv9.apps.googleusercontent.com';

  final GoogleSignIn _googleSignIn = GoogleSignIn.instance;
  bool _initialise = false;

  // ── Google ────────────────────────────────────────────────────────────────

  /// Ouvre la fenêtre Google puis échange le jeton d'identité contre une
  /// session Doni-Doni.
  ///
  /// Renvoie le jeton d'accès, ou `null` si l'utilisateur a annulé.
  Future<String?> loginWithGoogle() async {
    await _assurerInitialisation();

    final GoogleSignInAccount compte = await _googleSignIn.authenticate(
      scopeHint: ['email', 'profile'],
    );
    final String? idToken = compte.authentication.idToken;
    if (idToken == null) {
      throw const ApiException("Google n'a pas fourni de jeton d'identité.");
    }

    final donnees = await _client.post('/auth/google', corps: {'idToken': idToken});
    final jeton = await _enregistrerSession(donnees);

    // Pré-remplit le profil local avec ce que Google fournit déjà.
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('profile_name', compte.displayName ?? '');
    await prefs.setString('profile_email', compte.email);
    await prefs.setString('profile_photo_url', compte.photoUrl ?? '');

    return jeton;
  }

  // ── OTP par SMS ───────────────────────────────────────────────────────────

  /// Envoie un code de vérification au numéro fourni (format international).
  Future<void> envoyerOtp(String telephone) {
    return _client.post('/auth/send-otp', corps: {'phoneNumber': telephone});
  }

  /// Vérifie le code reçu et ouvre la session.
  ///
  /// Renvoie le jeton d'accès enregistré localement.
  Future<String?> verifierOtp({required String telephone, required String code}) async {
    final donnees = await _client.post(
      '/auth/verify-otp',
      corps: {'phoneNumber': telephone, 'otpCode': code},
    );
    return _enregistrerSession(donnees);
  }

  // ── Session ───────────────────────────────────────────────────────────────

  Future<bool> estConnecte() => _client.estConnecte();

  /// Ferme la session : jeton effacé et cache de profil vidé.
  Future<void> deconnecter() async {
    await _client.effacerJeton();
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('refreshToken');
    await prefs.remove('profile_name');
    await prefs.remove('profile_email');
    await prefs.remove('profile_photo_url');
  }

  Future<void> _assurerInitialisation() async {
    if (_initialise) return;
    await _googleSignIn.initialize(serverClientId: _idClientGoogleWeb);
    _initialise = true;
  }

  /// Extrait et stocke les jetons renvoyés par `/auth/**`.
  Future<String?> _enregistrerSession(dynamic donnees) async {
    if (donnees is! Map<String, dynamic>) return null;

    final jeton = donnees['accessToken'] as String?;
    if (jeton == null || jeton.isEmpty) return null;

    await _client.enregistrerJeton(jeton);

    final rafraichissement = donnees['refreshToken'] as String?;
    if (rafraichissement != null && rafraichissement.isNotEmpty) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('refreshToken', rafraichissement);
    }

    return jeton;
  }
}
