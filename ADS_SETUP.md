# Ads Integration Guide

The game ships with a `StubAdsService` that simulates rewarded ads (always returns success without showing a real ad). To wire up real ads:

## Option 1: Google Mobile Ads (AdMob) — recommended

1. Add to `pubspec.yaml`:
   ```yaml
   google_mobile_ads: ^5.2.0
   ```

2. Configure `android/app/src/main/AndroidManifest.xml` inside `<application>`:
   ```xml
   <meta-data
       android:name="com.google.android.gms.ads.APPLICATION_ID"
       android:value="ca-app-pub-XXXXXXXXXXXXXXXX~YYYYYYYYYY"/>
   ```

3. Replace `lib/services/ads_service.dart` `StubAdsService` with an `AdMobAdsService` that:
   - In `init()`: calls `MobileAds.instance.initialize()`.
   - Pre-loads a `RewardedAd` (test ID: `ca-app-pub-3940256099942544/5224354917`).
   - In `showRewardedAd(reward)`: shows the loaded ad and resolves with `true` only when `OnUserEarnedRewardCallback` fires.
   - In `showInterstitialIfDue()`: shows an interstitial after every 5 game-over events.

4. Switch the factory in `ads_service.dart`:
   ```dart
   AdsService createAdsService() => AdMobAdsService();
   ```

## Where ads trigger in-game

| Surface              | Reward                              |
|----------------------|-------------------------------------|
| Boost button (game)  | Bomb / Lightning / Rainbow / Shuffle / Coins |
| Game over dialog     | Continue (clears 12 random cells)   |
| Undo chip            | Watch ad to undo last move          |
| Mission "Double via Ad" | +mission reward coins again      |
| Interstitial         | Every 5 games (auto)                |

## Testing without real ads

`StubAdsService.showRewardedAd` waits 600ms and resolves `true`, so all reward flows are testable without integrating AdMob.
