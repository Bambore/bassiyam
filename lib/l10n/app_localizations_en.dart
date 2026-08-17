// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Bass Yam';

  @override
  String get counterTitle => 'Bass Yam Home Page';

  @override
  String get counterBodyText => 'You have pushed the button this many times:';

  @override
  String get counterTooltip => 'Increment';

  @override
  String get welcomeHeadline => 'Welcome to\nNFT marketplace';

  @override
  String get welcomeTitle => 'Collect and Sell\nDigital Arts';

  @override
  String get welcomeSubtitle =>
      'Lorem ipsum dolor sit amet, consectetur adipiscing elit. Urna malesuada.';

  @override
  String get getStarted => 'Get Started';

  @override
  String get signIn => 'Sign in';

  @override
  String get signUp => 'Sign up';

  @override
  String get enterPhoneNumber => 'Enter phone number';

  @override
  String get otpNotice => '*we will sent OTP for verification';

  @override
  String get orDivider => 'Or';

  @override
  String get enterName => 'Enter your name';

  @override
  String get enterEmail => 'Enter your email id';

  @override
  String get otpTitle => 'OTP Verification';

  @override
  String otpSubtitle(String phoneNumber) {
    return 'Please enter the verification code here we just sent you on $phoneNumber';
  }

  @override
  String get resendCode => 'If you didn\'t receive code? Resend';

  @override
  String get verify => 'Verify';

  @override
  String get dontHaveAccount => 'Don\'t have an account? Sign up';

  @override
  String get homeWelcome => 'Hii Ronald Richards';

  @override
  String get homeTimeGreeting => 'Good morning';

  @override
  String get categories => 'Categories';

  @override
  String get seeAll => 'See all';

  @override
  String get topCollection => 'Top collection';

  @override
  String get topAuctions => 'Top auctions';

  @override
  String get navHome => 'Home';

  @override
  String get navShop => 'Groupages';

  @override
  String get navMarketplace => 'Marketplace';

  @override
  String get navProfile => 'Profile';

  @override
  String get selectCountry => 'Select Country';

  @override
  String get otpResent => 'OTP code resent successfully!';

  @override
  String get enter4Digits => 'Please enter a 4-digit code.';

  @override
  String get verifySuccessTitle => 'Verification Successful';

  @override
  String get verifySuccessBody => 'Welcome to the NFT Marketplace!';

  @override
  String get resendAction => 'Resend';

  @override
  String get searchOpened => 'Search opened!';

  @override
  String get homeRecharge => 'My orders';

  @override
  String get homePayments => 'Tontine';

  @override
  String get homeMyGifts => 'My Gifts';

  @override
  String get homePayRent => 'Pay for your articles at your own pace';

  @override
  String get alreadyMember => 'Already have an account? Sign In';

  @override
  String get loginRequiredTitle => 'Login Required';

  @override
  String get loginRequiredMessage => 'Please log in to perform this action.';

  @override
  String get cancel => 'Cancel';

  @override
  String get shopTitle => 'Partner Shops';

  @override
  String shopPhone(String phone) {
    return 'Contact: $phone';
  }

  @override
  String shopAddress(String address) {
    return 'Address: $address';
  }

  @override
  String shopHours(String hours) {
    return 'Opening Hours: $hours';
  }

  @override
  String get marketplaceTitle => 'Marketplace';

  @override
  String get buyProduct => 'Pay';

  @override
  String get paymentOptions => 'Payment Options';

  @override
  String get payInstallment => 'Little by little';

  @override
  String get payFull => 'Pay in full';

  @override
  String get profileTitle => 'My Profile';

  @override
  String get logout => 'Log Out';
}
