// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Seito Fix Flow';

  @override
  String get loginTitle => 'Service Engineer Sign In';

  @override
  String get loginSubtitle => 'Sign in to receive and manage work orders';

  @override
  String get loginAccountLabel => 'Account';

  @override
  String get loginAccountHint => 'Enter your account';

  @override
  String get loginPasswordLabel => 'Password';

  @override
  String get loginPasswordHint => 'Enter your password';

  @override
  String get loginButton => 'Sign in';

  @override
  String get loginForgotPassword => 'Forgot password?';

  @override
  String get loginForgotPasswordTitle => 'Forgot password';

  @override
  String get loginForgotPasswordMessage =>
      'Please contact your dispatcher or administrator to reset your password.';

  @override
  String get loginShowPassword => 'Show password';

  @override
  String get loginHidePassword => 'Hide password';

  @override
  String get loginDemoHint => 'Demo account: mm / 123456';

  @override
  String get commonClose => 'Close';

  @override
  String get commonLanguage => 'Language';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageTraditionalChinese => '繁體中文';

  @override
  String get languageSimplifiedChinese => '简体中文';

  @override
  String get homeTitle => 'Work Orders';

  @override
  String homeWelcome(String name) {
    return 'Welcome, $name';
  }

  @override
  String get homeLogout => 'Sign out';

  @override
  String get homeEmptyTitle => 'No work orders yet';

  @override
  String get homeEmptySubtitle => 'New work orders will appear here.';

  @override
  String get errorAccountRequired => 'Please enter your account';

  @override
  String get errorPasswordRequired => 'Please enter your password';

  @override
  String get errorPasswordTooShort => 'Password must be at least 6 characters';

  @override
  String get errorInvalidCredentials => 'Incorrect account or password';

  @override
  String get errorNetwork => 'Network error, please try again';

  @override
  String get errorUnknown => 'Something went wrong, please try again';
}
