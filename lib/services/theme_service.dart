import 'package:flutter/material.dart';
import 'storage_service.dart';

class GameTheme {
  final String id;
  final String nameAr;
  final String nameEn;
  final List<Color> blockColors;
  final Color background;
  final Color boardBg;
  final Color emptyCell;
  final Color accent;
  final bool isDark;

  const GameTheme({
    required this.id,
    required this.nameAr,
    required this.nameEn,
    required this.blockColors,
    required this.background,
    required this.boardBg,
    required this.emptyCell,
    required this.accent,
    this.isDark = true,
  });
}

class GameThemes {
  static const themes = [
    GameTheme(
      id: 'neon',
      nameAr: 'نيون',
      nameEn: 'Neon',
      blockColors: [
        Color(0xFFFF1744), Color(0xFFFF9100), Color(0xFFFFEA00),
        Color(0xFF00E676), Color(0xFF00E5FF), Color(0xFF2979FF),
        Color(0xFFD500F9), Color(0xFFF50057),
      ],
      background: Color(0xFF0A0E27),
      boardBg: Color(0xFF1A1F3A),
      emptyCell: Color(0xFF252B4A),
      accent: Color(0xFF00E5FF),
    ),
    GameTheme(
      id: 'candy',
      nameAr: 'حلويات',
      nameEn: 'Candy',
      blockColors: [
        Color(0xFFFF6B9D), Color(0xFFFFB347), Color(0xFFFFE66D),
        Color(0xFF95E1A3), Color(0xFF7FD8E8), Color(0xFFB088F5),
        Color(0xFFFF8FB1), Color(0xFFC589E8),
      ],
      background: Color(0xFF2D1B3D),
      boardBg: Color(0xFF3D2654),
      emptyCell: Color(0xFF4A2F65),
      accent: Color(0xFFFF6B9D),
    ),
    GameTheme(
      id: 'gem',
      nameAr: 'جواهر',
      nameEn: 'Gems',
      blockColors: [
        Color(0xFFE74C3C), Color(0xFFF39C12), Color(0xFFF1C40F),
        Color(0xFF2ECC71), Color(0xFF1ABC9C), Color(0xFF3498DB),
        Color(0xFF9B59B6), Color(0xFFE91E63),
      ],
      background: Color(0xFF1A1A2E),
      boardBg: Color(0xFF16213E),
      emptyCell: Color(0xFF0F3460),
      accent: Color(0xFFE94560),
    ),
    GameTheme(
      id: 'forest',
      nameAr: 'غابة',
      nameEn: 'Forest',
      blockColors: [
        Color(0xFFD32F2F), Color(0xFFE65100), Color(0xFFF9A825),
        Color(0xFF558B2F), Color(0xFF00897B), Color(0xFF1565C0),
        Color(0xFF6A1B9A), Color(0xFFAD1457),
      ],
      background: Color(0xFF0D2818),
      boardBg: Color(0xFF1B3A2A),
      emptyCell: Color(0xFF264D3A),
      accent: Color(0xFF66BB6A),
    ),
    GameTheme(
      id: 'sunset',
      nameAr: 'غروب',
      nameEn: 'Sunset',
      blockColors: [
        Color(0xFFFF5252), Color(0xFFFF6E40), Color(0xFFFFAB40),
        Color(0xFFFFD740), Color(0xFFFF80AB), Color(0xFFE040FB),
        Color(0xFF7C4DFF), Color(0xFF536DFE),
      ],
      background: Color(0xFF2D0C2C),
      boardBg: Color(0xFF441C42),
      emptyCell: Color(0xFF5C2C5A),
      accent: Color(0xFFFF6E40),
    ),
    GameTheme(
      id: 'classic_light',
      nameAr: 'كلاسيك فاتح',
      nameEn: 'Classic Light',
      blockColors: [
        Color(0xFFE74C3C), Color(0xFFE67E22), Color(0xFFF1C40F),
        Color(0xFF27AE60), Color(0xFF16A085), Color(0xFF2980B9),
        Color(0xFF8E44AD), Color(0xFFC0392B),
      ],
      background: Color(0xFFF5F5F5),
      boardBg: Color(0xFFE8E8E8),
      emptyCell: Color(0xFFD0D0D0),
      accent: Color(0xFF2980B9),
      isDark: false,
    ),
  ];
}

class ThemeService extends ChangeNotifier {
  int _index = 0;
  final StorageService _storage = StorageService();

  GameTheme get current => GameThemes.themes[_index];
  int get index => _index;
  List<GameTheme> get all => GameThemes.themes;

  Future<void> load() async {
    _index = await _storage.getThemeIndex();
    if (_index >= GameThemes.themes.length) _index = 0;
    notifyListeners();
  }

  Future<void> set(int i) async {
    _index = i;
    await _storage.setThemeIndex(i);
    notifyListeners();
  }
}
