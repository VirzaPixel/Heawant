import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LanguageProvider with ChangeNotifier {
  Locale _locale = Locale('id', 'ID'); // Default: Indonesia

  Locale get locale => _locale;
  
  String get currentLanguageCode => _locale.languageCode;

  void setLocale(Locale newLocale) async {
    _locale = newLocale;
    
    // Simpan ke SharedPreferences
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('languageCode', newLocale.languageCode);
    
    notifyListeners();
  }

  void setLocaleFromCode(String languageCode) {
    if (languageCode == 'en') {
      _locale = Locale('en', 'US');
    } else {
      _locale = Locale('id', 'ID'); // Default ke Indonesia
    }
    notifyListeners();
  }

  void toggleLanguage() async {
    if (_locale.languageCode == 'id') {
      setLocale(Locale('en', 'US'));
    } else {
      setLocale(Locale('id', 'ID'));
    }
  }

  String getLanguageName() {
    switch (_locale.languageCode) {
      case 'en':
        return 'English';
      case 'id':
      default:
        return 'Indonesia';
    }
  }
}