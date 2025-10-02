import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tradevigil/core/di/injector.dart';
import 'package:tradevigil/core/service/subscription_status_manager.dart';
import 'package:tradevigil/core/service/analytics_service.dart';
import 'package:tradevigil/environments/environment.dart';

class AdInterstitialManager {
  static const String _adsShownKey = 'ads_shown_today';
  static const String _lastShownDayKey = 'ads_last_shown_day';
  static const String _lastAdTimestampKey = 'ads_last_shown_timestamp';
  static const String _firstAppOpenKey = 'ads_first_app_open_timestamp';
  static const int maxAdsPerDay = 5; // Recomendado
  static const int minMinutesBetweenAds = 60; // 1 hora entre anuncios
  static const int minMinutesSinceFirstOpen = 5; // 1 minuto desde primer uso
  InterstitialAd? _interstitialAd;
  bool _isLoading = false;

  Future<void> _ensureFirstOpenTimestamp() async {
    final prefs = sl<SharedPreferences>();
    if (!prefs.containsKey(_firstAppOpenKey)) {
      await prefs.setInt(
          _firstAppOpenKey, DateTime.now().millisecondsSinceEpoch);
    }
  }

  Future<void> _loadInterstitialAd() async {
    if (_isLoading) return;
    _isLoading = true;
    InterstitialAd.load(
      adUnitId: Environment.interstitialAdUnitId,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (InterstitialAd ad) {
          _interstitialAd = ad;
          _isLoading = false;
        },
        onAdFailedToLoad: (LoadAdError error) {
          _interstitialAd = null;
          _isLoading = false;
        },
      ),
    );
  }

  Future<bool> _canShowAd() async {
    final prefs = sl<SharedPreferences>();
    await _ensureFirstOpenTimestamp();
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day).toIso8601String();
    final lastDay = prefs.getString(_lastShownDayKey);
    int adsShown = prefs.getInt(_adsShownKey) ?? 0;
    if (lastDay != today) {
      await prefs.setString(_lastShownDayKey, today);
      await prefs.setInt(_adsShownKey, 0);
      adsShown = 0;
    }
    // Control de intervalo mínimo
    final lastTimestamp = prefs.getInt(_lastAdTimestampKey) ?? 0;
    final lastAdTime = DateTime.fromMillisecondsSinceEpoch(lastTimestamp);
    if (lastTimestamp != 0 &&
        now.difference(lastAdTime).inMinutes < minMinutesBetweenAds) {
      return false;
    }
    // Control de primer minuto de uso
    final firstOpenTimestamp = prefs.getInt(_firstAppOpenKey) ?? 0;
    final firstOpenTime =
        DateTime.fromMillisecondsSinceEpoch(firstOpenTimestamp);
    if (now.difference(firstOpenTime).inMinutes < minMinutesSinceFirstOpen) {
      return false;
    }
    return adsShown < maxAdsPerDay;
  }

  Future<void> _incrementAdsShown() async {
    final prefs = sl<SharedPreferences>();
    int adsShown = prefs.getInt(_adsShownKey) ?? 0;
    await prefs.setInt(_adsShownKey, adsShown + 1);
    await prefs.setInt(
        _lastAdTimestampKey, DateTime.now().millisecondsSinceEpoch);
  }

  Future<void> showIfAllowed(BuildContext context,
      {VoidCallback? onAdClosed}) async {
    // Verifica si el usuario es Hobby antes de mostrar el anuncio
    final isHobby = await SubscriptionStatusManager().isHobbyPlan();
    if (!isHobby) {
      onAdClosed?.call();
      return;
    }

    if (await _canShowAd()) {
      if (_interstitialAd == null) {
        await _loadInterstitialAd();
        onAdClosed?.call();
        return;
      }
      _interstitialAd!.fullScreenContentCallback = FullScreenContentCallback(
        onAdDismissedFullScreenContent: (ad) async {
          ad.dispose();
          await _incrementAdsShown();
          await _loadInterstitialAd();
          onAdClosed?.call();
        },
        onAdFailedToShowFullScreenContent: (ad, error) async {
          ad.dispose();
          await _loadInterstitialAd();
          onAdClosed?.call();
        },
      );
      _interstitialAd!.show();
      _interstitialAd = null;
    } else {
      onAdClosed?.call();
    }
  }

  void preload() {
    _loadInterstitialAd();
  }

  Future<bool> showForQuotaBoost(BuildContext context,
      {VoidCallback? onAdWatched, VoidCallback? onAdFailed}) async {
    final isHobby = await SubscriptionStatusManager().isHobbyPlan();
    final planType = isHobby ? 'hobby' : 'premium';
    final analytics = sl<AnalyticsService>();

    if (!isHobby) {
      onAdFailed?.call();
      return false;
    }

    await analytics.logAdImpression('interstitial_quota_boost', planType);

    if (await _canShowAd()) {
      if (_interstitialAd == null) {
        await _loadInterstitialAd();
        if (_interstitialAd == null) {
          await analytics.logAdCompletion(
              'interstitial_quota_boost', planType, false);
          onAdFailed?.call();
          return false;
        }
      }

      _interstitialAd!.fullScreenContentCallback = FullScreenContentCallback(
        onAdDismissedFullScreenContent: (ad) async {
          ad.dispose();
          await _incrementAdsShown();
          await _loadInterstitialAd();
          await analytics.logAdCompletion(
              'interstitial_quota_boost', planType, true);
          onAdWatched?.call();
        },
        onAdFailedToShowFullScreenContent: (ad, error) async {
          ad.dispose();
          await _loadInterstitialAd();
          await analytics.logAdCompletion(
              'interstitial_quota_boost', planType, false);
          onAdFailed?.call();
        },
      );
      _interstitialAd!.show();
      _interstitialAd = null;
      return true;
    } else {
      await analytics.logAdCompletion(
          'interstitial_quota_boost', planType, false);
      onAdFailed?.call();
      return false;
    }
  }

  /// Shows interstitial ad for analysis without time restrictions
  /// This method ALWAYS tries to load and show an ad for free plan users
  /// Used specifically for intelligent analysis to cover OpenAI API costs
  /// Returns true if ad was shown successfully and user watched it
  Future<bool> showForAnalysis(BuildContext context,
      {VoidCallback? onAdClosed, VoidCallback? onAdFailed}) async {
    final completer = Completer<bool>();
    final isHobby = await SubscriptionStatusManager().isHobbyPlan();
    final planType = isHobby ? 'hobby' : 'premium';
    final analytics = sl<AnalyticsService>();

    // Premium users don't see ads
    if (!isHobby) {
      onAdClosed?.call();
      return true; // Return true because analysis can proceed
    }

    await analytics.logAdImpression('interstitial_analysis', planType);

    // Load ad if not already loaded
    if (_interstitialAd == null) {
      await _loadInterstitialAd();
      // Wait a bit for ad to load
      await Future.delayed(const Duration(seconds: 3));

      if (_interstitialAd == null) {
        await analytics.logAdCompletion(
            'interstitial_analysis', planType, false);
        onAdFailed?.call();
        return false;
      }
    }

    _interstitialAd!.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) async {
        ad.dispose();
        await _loadInterstitialAd(); // Preload next ad
        await analytics.logAdCompletion(
            'interstitial_analysis', planType, true);
        onAdClosed?.call();
        if (!completer.isCompleted) {
          completer.complete(true);
        }
      },
      onAdFailedToShowFullScreenContent: (ad, error) async {
        ad.dispose();
        await _loadInterstitialAd();
        await analytics.logAdCompletion(
            'interstitial_analysis', planType, false);
        onAdFailed?.call();
        if (!completer.isCompleted) {
          completer.complete(false);
        }
      },
    );

    _interstitialAd!.show();
    _interstitialAd = null;

    // Wait for the ad to be dismissed before returning
    return completer.future;
  }
}
