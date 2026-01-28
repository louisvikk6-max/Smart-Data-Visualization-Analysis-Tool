import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';

const String _settingsBoxName = 'settings';
const String _localeKey = 'locale';

final localeProvider = StateNotifierProvider<LocaleNotifier, Locale>((ref) {
  return LocaleNotifier();
});

class LocaleNotifier extends StateNotifier<Locale> {
  LocaleNotifier() : super(const Locale('zh')) {
    _loadLocale();
  }

  Future<void> _loadLocale() async {
    try {
      final box = await Hive.openBox(_settingsBoxName);
      final code = box.get(_localeKey, defaultValue: 'zh') as String;
      state = Locale(code);
    } catch (e) {
      state = const Locale('zh');
    }
  }

  Future<void> setLocale(Locale locale) async {
    state = locale;
    try {
      final box = await Hive.openBox(_settingsBoxName);
      await box.put(_localeKey, locale.languageCode);
    } catch (e) {
      // Ignore storage errors
    }
  }

  void toggleLanguage() {
    final newLocale = state.languageCode == 'zh'
        ? const Locale('en')
        : const Locale('zh');
    setLocale(newLocale);
  }

  bool get isChinese => state.languageCode == 'zh';
  bool get isEnglish => state.languageCode == 'en';
}
