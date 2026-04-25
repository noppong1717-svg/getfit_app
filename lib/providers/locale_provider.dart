// lib/providers/locale_provider.dart
import 'package:flutter/material.dart';

class LocaleProvider extends ChangeNotifier {
  Locale _locale = const Locale('en'); // เริ่มต้นเป็นภาษาอังกฤษ

  Locale get locale => _locale;

  // ฟังก์ชันเปลี่ยนภาษา
  void setLocale(Locale locale) {
    if (!['en', 'th'].contains(locale.languageCode)) return;
    _locale = locale;
    notifyListeners(); // แจ้งเตือนทุกหน้าให้รีเฟรชใหม่
  }

  // ฟังก์ชันสลับภาษา (Toggle)
  void toggleLocale() {
    if (_locale.languageCode == 'en') {
      setLocale(const Locale('th'));
    } else {
      setLocale(const Locale('en'));
    }
  }
}