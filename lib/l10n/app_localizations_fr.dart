// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'Bass Yam';

  @override
  String get counterTitle => 'Page d\'accueil Bass Yam';

  @override
  String get counterBodyText =>
      'Vous avez appuyé sur le bouton ce nombre de fois :';

  @override
  String get counterTooltip => 'Incrémenter';

  @override
  String get welcomeHeadline => 'Bienvenue sur la\nplace de marché NFT';

  @override
  String get welcomeTitle => 'Collectionnez et Vendez\ndes Arts Numériques';

  @override
  String get welcomeSubtitle =>
      'Lorem ipsum dolor sit amet, consectetur adipiscing elit. Urna malesuada.';

  @override
  String get getStarted => 'Commencer';

  @override
  String get signIn => 'Se connecter';

  @override
  String get signUp => 'S\'inscrire';

  @override
  String get enterPhoneNumber => 'Entrez votre numéro de téléphone';

  @override
  String get otpNotice => '*un code de vérification vous sera envoyé par SMS';

  @override
  String get orDivider => 'Ou';

  @override
  String get enterName => 'Entrez votre nom';

  @override
  String get enterEmail => 'Entrez votre adresse e-mail';

  @override
  String get otpTitle => 'Vérification OTP';

  @override
  String otpSubtitle(String phoneNumber) {
    return 'Veuillez saisir le code de vérification que nous venons de vous envoyer au $phoneNumber';
  }

  @override
  String get resendCode => 'Vous n\'avez pas reçu le code ? Renvoyer';

  @override
  String get verify => 'Vérifier';

  @override
  String get dontHaveAccount => 'Vous n\'avez pas de compte ? S\'inscrire';

  @override
  String get homeWelcome => 'Salut Ronald Richards';

  @override
  String get homeTimeGreeting => 'Bonjour';

  @override
  String get categories => 'Catégories';

  @override
  String get seeAll => 'Voir tout';

  @override
  String get topCollection => 'Top collection';

  @override
  String get topAuctions => 'Top enchères';

  @override
  String get navHome => 'Accueil';

  @override
  String get navShop => 'Boutique';

  @override
  String get navMarketplace => 'Marché';

  @override
  String get navProfile => 'Profil';
}
