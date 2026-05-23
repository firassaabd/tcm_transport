import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _kLangKey = 'app_language';
const _kSupportedCodes = ['en', 'fr', 'de'];

class LanguageController extends Notifier<Locale> {
  @override
  Locale build() {
    Future.microtask(_init);
    return const Locale('en');
  }

  Future<void> _init() async {
    final prefs = await SharedPreferences.getInstance();
    final code = prefs.getString(_kLangKey);
    if (code != null && _kSupportedCodes.contains(code)) {
      state = Locale(code);
    }
  }

  Future<void> setLocale(String languageCode) async {
    final code = _kSupportedCodes.contains(languageCode) ? languageCode : 'en';
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kLangKey, code);
    state = Locale(code);
  }

  Future<void> setLocaleFromProfile(String? profileLanguage) async {
    if (profileLanguage == null) return;
    await setLocale(profileLanguage.toLowerCase());
  }
}

final languageControllerProvider =
    NotifierProvider<LanguageController, Locale>(LanguageController.new);
