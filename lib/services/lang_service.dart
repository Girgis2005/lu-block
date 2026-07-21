import 'package:flutter/material.dart';
import 'storage_service.dart';

class LangService extends ChangeNotifier {
  String _lang = 'en';
  String get lang => _lang;
  bool get isArabic => _lang == 'ar';
  TextDirection get direction => isArabic ? TextDirection.rtl : TextDirection.ltr;

  final StorageService _storage = StorageService();

  Future<void> load() async {
    _lang = await _storage.getLang();
    notifyListeners();
  }

  Future<void> toggle() async {
    _lang = _lang == 'ar' ? 'en' : 'ar';
    await _storage.setLang(_lang);
    notifyListeners();
  }

  String t(String ar, String en) => isArabic ? ar : en;
}
