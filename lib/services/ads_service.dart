import 'package:flutter/material.dart';

enum AdReward {
  coins50,
  coins100,
  doubleCoins,
  continueGame,
  undo,
  bombPowerup,
  lightningPowerup,
  rainbowPowerup,
  shuffle,
  extraTrayRefresh,
}

extension AdRewardLabel on AdReward {
  String labelEn() {
    switch (this) {
      case AdReward.coins50: return '+50 Coins';
      case AdReward.coins100: return '+100 Coins';
      case AdReward.doubleCoins: return 'Double Coins';
      case AdReward.continueGame: return 'Continue Playing';
      case AdReward.undo: return 'Undo Last Move';
      case AdReward.bombPowerup: return 'Free Bomb';
      case AdReward.lightningPowerup: return 'Free Lightning';
      case AdReward.rainbowPowerup: return 'Free Rainbow';
      case AdReward.shuffle: return 'Shuffle Tray';
      case AdReward.extraTrayRefresh: return 'New Blocks';
    }
  }

  String labelAr() {
    switch (this) {
      case AdReward.coins50: return '+50 عملة';
      case AdReward.coins100: return '+100 عملة';
      case AdReward.doubleCoins: return 'ضاعف العملات';
      case AdReward.continueGame: return 'استكمل اللعبة';
      case AdReward.undo: return 'تراجع عن الحركة';
      case AdReward.bombPowerup: return 'قنبلة مجانية';
      case AdReward.lightningPowerup: return 'صاعقة مجانية';
      case AdReward.rainbowPowerup: return 'قوس قزح مجاني';
      case AdReward.shuffle: return 'بدّل القطع';
      case AdReward.extraTrayRefresh: return 'قطع جديدة';
    }
  }

  IconData icon() {
    switch (this) {
      case AdReward.coins50:
      case AdReward.coins100:
      case AdReward.doubleCoins:
        return Icons.monetization_on_rounded;
      case AdReward.continueGame:
        return Icons.play_circle_fill_rounded;
      case AdReward.undo:
        return Icons.undo_rounded;
      case AdReward.bombPowerup:
        return Icons.dangerous_rounded;
      case AdReward.lightningPowerup:
        return Icons.flash_on_rounded;
      case AdReward.rainbowPowerup:
        return Icons.color_lens_rounded;
      case AdReward.shuffle:
        return Icons.shuffle_rounded;
      case AdReward.extraTrayRefresh:
        return Icons.refresh_rounded;
    }
  }
}

abstract class AdsService {
  Future<void> init();
  Future<bool> showRewardedAd(AdReward reward);
  bool get isReady;
  void showInterstitialIfDue();
}

class StubAdsService extends AdsService {
  bool _ready = false;
  int _interstitialCounter = 0;

  @override
  bool get isReady => _ready;

  @override
  Future<void> init() async {
    await Future.delayed(const Duration(milliseconds: 200));
    _ready = true;
  }

  @override
  Future<bool> showRewardedAd(AdReward reward) async {
    await Future.delayed(const Duration(milliseconds: 600));
    return true;
  }

  @override
  void showInterstitialIfDue() {
    _interstitialCounter++;
    if (_interstitialCounter >= 5) {
      _interstitialCounter = 0;
    }
  }
}

AdsService createAdsService() => StubAdsService();
