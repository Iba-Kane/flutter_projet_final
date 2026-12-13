import 'package:flutter/material.dart';

class LocaleProvider with ChangeNotifier {
  Locale _locale = const Locale('fr');

  Locale get locale => _locale;

  void toggleLanguage() {
    _locale = _locale.languageCode == 'fr' ? const Locale('en') : const Locale('fr');
    notifyListeners();
  }

  static final Map<String, Map<String, String>> _localizedValues = {
    'fr': {
      'profile': 'Profil',
      'account_settings': 'Paramètres du compte',
      'personal_info': 'Informations personnelles',
      'notifications': 'Notifications',
      'language': 'Langue',
      'security': 'Sécurité',
      'admin': 'Administration',
      'manage_techs': 'Gérer les techniciens',
      'other': 'Autre',
      'dark_mode': 'Mode Sombre',
      'logout': 'Déconnexion',
      'tickets': 'Tickets',
      'help': 'Aide',
      'home': 'Accueil',
    },
    'en': {
      'profile': 'Profile',
      'account_settings': 'Account Settings',
      'personal_info': 'Personal Information',
      'notifications': 'Notifications',
      'language': 'Language',
      'security': 'Security',
      'admin': 'Administration',
      'manage_techs': 'Manage Technicians',
      'other': 'Other',
      'dark_mode': 'Dark Mode',
      'logout': 'Logout',
      'tickets': 'Tickets',
      'help': 'Help',
      'home': 'Home',
    }
  };

  String translate(String key) {
    return _localizedValues[_locale.languageCode]?[key] ?? key;
  }
}