// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get appName => 'Seito Fix Flow';

  @override
  String get loginTitle => '維修部工程師登入';

  @override
  String get loginSubtitle => '登入後接收及管理維修工單';

  @override
  String get loginAccountLabel => '帳號';

  @override
  String get loginAccountHint => '請輸入帳號';

  @override
  String get loginPasswordLabel => '密碼';

  @override
  String get loginPasswordHint => '請輸入密碼';

  @override
  String get loginButton => '登入';

  @override
  String get loginForgotPassword => '忘記密碼？';

  @override
  String get loginForgotPasswordTitle => '忘記密碼';

  @override
  String get loginForgotPasswordMessage => '請聯絡調度或管理員重設密碼。';

  @override
  String get loginShowPassword => '顯示密碼';

  @override
  String get loginHidePassword => '隱藏密碼';

  @override
  String get loginDemoHint => '示範帳號：mm / 123456';

  @override
  String get commonClose => '關閉';

  @override
  String get commonLanguage => '語言';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageTraditionalChinese => '繁體中文';

  @override
  String get languageSimplifiedChinese => '简体中文';

  @override
  String get homeTitle => '維修工單';

  @override
  String homeWelcome(String name) {
    return '歡迎，$name';
  }

  @override
  String get homeLogout => '登出';

  @override
  String get homeEmptyTitle => '暫無工單';

  @override
  String get homeEmptySubtitle => '新工單會顯示在這裡。';

  @override
  String get errorAccountRequired => '請輸入帳號';

  @override
  String get errorPasswordRequired => '請輸入密碼';

  @override
  String get errorPasswordTooShort => '密碼至少 6 位';

  @override
  String get errorInvalidCredentials => '帳號或密碼錯誤';

  @override
  String get errorNetwork => '網路錯誤，請稍後再試';

  @override
  String get errorUnknown => '發生錯誤，請稍後再試';
}

/// The translations for Chinese, as used in China (`zh_CN`).
class AppLocalizationsZhCn extends AppLocalizationsZh {
  AppLocalizationsZhCn() : super('zh_CN');

  @override
  String get appName => 'Seito Fix Flow';

  @override
  String get loginTitle => '维修部工程师登录';

  @override
  String get loginSubtitle => '登录后接收和管理维修工单';

  @override
  String get loginAccountLabel => '账号';

  @override
  String get loginAccountHint => '请输入账号';

  @override
  String get loginPasswordLabel => '密码';

  @override
  String get loginPasswordHint => '请输入密码';

  @override
  String get loginButton => '登录';

  @override
  String get loginForgotPassword => '忘记密码？';

  @override
  String get loginForgotPasswordTitle => '忘记密码';

  @override
  String get loginForgotPasswordMessage => '请联系调度或管理员重置密码。';

  @override
  String get loginShowPassword => '显示密码';

  @override
  String get loginHidePassword => '隐藏密码';

  @override
  String get loginDemoHint => '演示账号：mm / 123456';

  @override
  String get commonClose => '关闭';

  @override
  String get commonLanguage => '语言';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageTraditionalChinese => '繁體中文';

  @override
  String get languageSimplifiedChinese => '简体中文';

  @override
  String get homeTitle => '维修工单';

  @override
  String homeWelcome(String name) {
    return '欢迎，$name';
  }

  @override
  String get homeLogout => '退出登录';

  @override
  String get homeEmptyTitle => '暂无工单';

  @override
  String get homeEmptySubtitle => '新工单会显示在这里。';

  @override
  String get errorAccountRequired => '请输入账号';

  @override
  String get errorPasswordRequired => '请输入密码';

  @override
  String get errorPasswordTooShort => '密码至少 6 位';

  @override
  String get errorInvalidCredentials => '账号或密码错误';

  @override
  String get errorNetwork => '网络错误，请稍后重试';

  @override
  String get errorUnknown => '发生错误，请稍后重试';
}

/// The translations for Chinese, as used in Taiwan (`zh_TW`).
class AppLocalizationsZhTw extends AppLocalizationsZh {
  AppLocalizationsZhTw() : super('zh_TW');

  @override
  String get appName => 'Seito Fix Flow';

  @override
  String get loginTitle => '維修部工程師登入';

  @override
  String get loginSubtitle => '登入後接收及管理維修工單';

  @override
  String get loginAccountLabel => '帳號';

  @override
  String get loginAccountHint => '請輸入帳號';

  @override
  String get loginPasswordLabel => '密碼';

  @override
  String get loginPasswordHint => '請輸入密碼';

  @override
  String get loginButton => '登入';

  @override
  String get loginForgotPassword => '忘記密碼？';

  @override
  String get loginForgotPasswordTitle => '忘記密碼';

  @override
  String get loginForgotPasswordMessage => '請聯絡調度或管理員重設密碼。';

  @override
  String get loginShowPassword => '顯示密碼';

  @override
  String get loginHidePassword => '隱藏密碼';

  @override
  String get loginDemoHint => '示範帳號：mm / 123456';

  @override
  String get commonClose => '關閉';

  @override
  String get commonLanguage => '語言';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageTraditionalChinese => '繁體中文';

  @override
  String get languageSimplifiedChinese => '简体中文';

  @override
  String get homeTitle => '維修工單';

  @override
  String homeWelcome(String name) {
    return '歡迎，$name';
  }

  @override
  String get homeLogout => '登出';

  @override
  String get homeEmptyTitle => '暫無工單';

  @override
  String get homeEmptySubtitle => '新工單會顯示在這裡。';

  @override
  String get errorAccountRequired => '請輸入帳號';

  @override
  String get errorPasswordRequired => '請輸入密碼';

  @override
  String get errorPasswordTooShort => '密碼至少 6 位';

  @override
  String get errorInvalidCredentials => '帳號或密碼錯誤';

  @override
  String get errorNetwork => '網路錯誤，請稍後再試';

  @override
  String get errorUnknown => '發生錯誤，請稍後再試';
}
