import 'package:flutter/material.dart';

class GameConstants {
  static const int gridSize = 10;
  static const int trayCount = 3;

  static const int pointsPerCell = 10;
  static const int pointsPerLine = 100;
  static const int pointsPerCombo = 50;

  static const Duration placeAnimDuration = Duration(milliseconds: 180);
  static const Duration clearAnimDuration = Duration(milliseconds: 350);
  static const Duration feverDuration = Duration(seconds: 10);

  static const int feverThreshold = 3;
  static const double feverMultiplier = 2.0;
}

class BlockColors {
  static const List<Color> palette = [
    Color(0xFFE74C3C),
    Color(0xFFF39C12),
    Color(0xFFF1C40F),
    Color(0xFF2ECC71),
    Color(0xFF1ABC9C),
    Color(0xFF3498DB),
    Color(0xFF9B59B6),
    Color(0xFFE91E63),
  ];

  static Color shade(Color base, double factor) {
    final hsl = HSLColor.fromColor(base);
    return hsl.withLightness((hsl.lightness * factor).clamp(0.0, 1.0)).toColor();
  }
}

enum PowerType { none, bomb, lightning, rainbow, star, gem, diamond }

enum GameMode { classic, timeAttack, starHunt, levels }

extension GameModeMeta on GameMode {
  String labelEn() {
    switch (this) {
      case GameMode.classic: return 'Classic';
      case GameMode.timeAttack: return 'Time Attack';
      case GameMode.starHunt: return 'Star Hunt';
      case GameMode.levels: return 'Adventure';
    }
  }

  String labelAr() {
    switch (this) {
      case GameMode.classic: return 'كلاسيك';
      case GameMode.timeAttack: return 'سباق الوقت';
      case GameMode.starHunt: return 'صيد النجوم';
      case GameMode.levels: return 'المغامرة';
    }
  }

  String descEn() {
    switch (this) {
      case GameMode.classic: return 'No timer, play forever';
      case GameMode.timeAttack: return '90 seconds, max score wins';
      case GameMode.starHunt: return 'Collect 20 stars to win';
      case GameMode.levels: return "Help Lucy rebuild her village - 30 levels";
    }
  }

  String descAr() {
    switch (this) {
      case GameMode.classic: return 'بدون وقت، العب براحتك';
      case GameMode.timeAttack: return '90 ثانية، أكتر نقاط';
      case GameMode.starHunt: return 'اجمع 20 نجمة';
      case GameMode.levels: return 'ساعد لوسي تبني قريتها - 30 ليفل';
    }
  }
}
