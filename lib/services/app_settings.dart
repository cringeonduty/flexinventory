import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart' show ThemeMode;
import 'package:shared_preferences/shared_preferences.dart';

enum AppLanguage { english, german, russian, ukrainian, spanish }

extension AppLanguageLabel on AppLanguage {
  String get label {
    switch (this) {
      case AppLanguage.english:
        return 'English';
      case AppLanguage.german:
        return 'Deutsch';
      case AppLanguage.russian:
        return 'Русский';
      case AppLanguage.ukrainian:
        return 'Українська';
      case AppLanguage.spanish:
        return 'Español';
    }
  }
}

class CurrencyOption {
  final String code;
  final String symbol;
  const CurrencyOption(this.code, this.symbol);
}

class AppSettings extends ChangeNotifier {
  AppSettings._();
  static final AppSettings instance = AppSettings._();

  static const currencies = [
    CurrencyOption('EUR', '€'),
    CurrencyOption('USD', '\$'),
    CurrencyOption('GBP', '£'),
    CurrencyOption('UAH', '₴'),
    CurrencyOption('PLN', 'zł'),
  ];

  static const _languageKey = 'settings_language';
  static const _currencyKey = 'settings_currency_code';
  static const _defaultMinQtyKey = 'settings_default_min_qty';
  static const _notificationsKey = 'settings_low_stock_notifications';
  static const _themeModeKey = 'settings_theme_mode';

  AppLanguage language = AppLanguage.english;
  CurrencyOption currency = currencies.first;
  double defaultMinQuantity = 0;
  bool lowStockNotificationsEnabled = true;
  ThemeMode themeMode = ThemeMode.system;

  bool _hydrated = false;

  Future<void> hydrate() async {
    final prefs = await SharedPreferences.getInstance();
    final languageName = prefs.getString(_languageKey);
    if (languageName != null) {
      language = AppLanguage.values.firstWhere(
        (l) => l.name == languageName,
        orElse: () => AppLanguage.english,
      );
    }
    final currencyCode = prefs.getString(_currencyKey);
    if (currencyCode != null) {
      currency = currencies.firstWhere(
        (c) => c.code == currencyCode,
        orElse: () => currencies.first,
      );
    }
    defaultMinQuantity = prefs.getDouble(_defaultMinQtyKey) ?? 0;
    lowStockNotificationsEnabled = prefs.getBool(_notificationsKey) ?? true;
    final modeName = prefs.getString(_themeModeKey);
    if (modeName != null) {
      themeMode = ThemeMode.values.firstWhere(
        (m) => m.name == modeName,
        orElse: () => ThemeMode.system,
      );
    }
    _hydrated = true;
  }

  Future<void> _persist() async {
    if (!_hydrated) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_languageKey, language.name);
    await prefs.setString(_currencyKey, currency.code);
    await prefs.setDouble(_defaultMinQtyKey, defaultMinQuantity);
    await prefs.setBool(_notificationsKey, lowStockNotificationsEnabled);
    await prefs.setString(_themeModeKey, themeMode.name);
  }

  void setThemeMode(ThemeMode mode) {
    themeMode = mode;
    notifyListeners();
    _persist();
  }

  void setLanguage(AppLanguage l) {
    language = l;
    notifyListeners();
    _persist();
  }

  void setCurrency(CurrencyOption c) {
    currency = c;
    notifyListeners();
    _persist();
  }

  void setDefaultMinQuantity(double v) {
    defaultMinQuantity = v;
    notifyListeners();
    _persist();
  }

  void setLowStockNotifications(bool v) {
    lowStockNotificationsEnabled = v;
    notifyListeners();
    _persist();
  }
}
